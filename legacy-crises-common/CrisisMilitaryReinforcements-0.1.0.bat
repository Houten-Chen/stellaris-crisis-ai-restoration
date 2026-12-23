@echo off
setlocal DisableDelayedExpansion
set "SCAR_FILE=%~f0"
set "SCAR_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:SCAR_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# SCAR'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# SCAR-BEGIN
$root=[IO.Path]::GetDirectoryName($env:SCAR_FILE)
$mode=$env:SCAR_MODE

Write-Host 'Crisis Military Reinforcements 0.1.0 | Windows 4.6.2'
Write-Host 'Close Stellaris. Keep a separate save. This changes the checksum.'
Write-Host '1 Install   2 Restore files   3 Check only   Enter Quit'
Write-Host 'Military ship counts only; this patch creates no fleet locks.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3'){return}
$enc=[Text.Encoding]::GetEncoding(28591)
$plan=[ordered]@{}
$targets=@(
'events/crisis_events_1.txt','events/crisis_events_3.txt'
)
function Get-ScarBackup($rel){Join-Path $root ('CMR-010-'+$rel.Replace('/','-')+'.bak')}
function Set-ScarFile($path,$content){
 if($null -eq $content){[IO.File]::Delete($path);return}
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 try{
  [IO.File]::WriteAllBytes($tmp,$enc.GetBytes([string]$content))
  if([IO.File]::Exists($path)){[IO.File]::Replace($tmp,$path,[NullString]::Value)}
  else{[IO.File]::Move($tmp,$path)}
 }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
if($mode -in '1','3'){

function Update-MilitaryCount($text,$id,$caps,$op){
 $mask=[regex]::Replace($text,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $hits=[regex]::Matches($mask,'(?m)^\s*(?:carrier_)?event\s*=\s*\{\s*id\s*=\s*'+[regex]::Escape($id)+'\b\s+hide_window\s*=')
 if($hits.Count -ne 1){throw "Expected one $id definition."}
 $a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
 while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
 if($depth){throw "Unbalanced $id definition."}
 $body=$text.Substring($a,$b-$a)
 foreach($cap in $caps){
  $bm=[regex]::Replace($body,'#[^\r\n]*',{param($m) ' '*$m.Length})
  $raw='\bnum_ships\s*'+$op+'\s*'+$cap+'\b'
  $fixed='\bcount_owned_ship\s*=\s*\{\s*limit\s*=\s*\{\s*is_ship_class\s*=\s*shipclass_military\s*\}\s*count\s*'+$op+'\s*'+$cap+'\s*\}'
  $old=[regex]::Matches($bm,$raw);$new=[regex]::Matches($bm,$fixed)
  if(($old.Count+$new.Count) -ne 1){throw "Missing or ambiguous ship count block in $id ($cap)."}
  if($old.Count -eq 1){
   $h=$old[0]
   $body=$body.Remove($h.Index,$h.Length).Insert($h.Index,"count_owned_ship = { limit = { is_ship_class = shipclass_military } count $op $cap }")
  }
 }
 return $text.Remove($a,$b-$a).Insert($a,$body)
}
foreach($entry in @(@('events/crisis_events_1.txt','crisis.206',@(750,2000),'<'),@('events/crisis_events_3.txt','crisis.2050',@(2000),'>'))){
 $rel=$entry[0]
 $source=if($plan.Contains($rel)){$plan[$rel]}else{$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))}
 $plan[$rel]=Update-MilitaryCount $source $entry[1] $entry[2] $entry[3]
}
 foreach($rel in $targets){
  if(!$plan.Contains($rel) -or !$plan[$rel]){throw "Missing output: $rel"}
 }
 if($mode -eq '3'){Write-Host 'Required blocks matched. No files written.';return}
}elseif($mode -eq '4'){
 $switches=@{}
 foreach($key in $switches.Keys){
  $rel="common/scripted_triggers/$key.txt"
  $bak=Get-ScarBackup $rel
  if(!([IO.File]::Exists($bak) -or [IO.File]::Exists($bak+'.added'))){continue}
  $src=$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
  $name=$switches[$key]
  $plan[$rel]=$src.Replace("$name = { always = yes }","$name = { always = no }")
  if(!$plan[$rel].Contains("$name = { always = no }")){throw "Missing release switch in $rel"}
 }
}else{
 foreach($rel in $targets){
  $bak=Get-ScarBackup $rel
  if([IO.File]::Exists($bak)){$plan[$rel]=$enc.GetString([IO.File]::ReadAllBytes($bak))}
  elseif([IO.File]::Exists($bak+'.added')){$plan[$rel]=$null}
 }
}
if(!$plan.Count){Write-Host 'No installation found.';return}
$prior=@{}
$created=@()
$written=@()
try{
 foreach($rel in $plan.Keys){
  $path=Join-Path $root $rel
  $bak=Get-ScarBackup $rel
  $prior[$rel]=$null
  if([IO.File]::Exists($path)){$prior[$rel]=$enc.GetString([IO.File]::ReadAllBytes($path))}
  if($mode -eq '1' -and ![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
   if($null -ne $prior[$rel]){[IO.File]::Copy($path,$bak)}
   else{$bak+='.added';[IO.File]::WriteAllText($bak,'Created by Stellaris Crisis AI Restoration')}
   $created+=$bak
  }
 }
 foreach($rel in $plan.Keys){
  if([string]::Equals($prior[$rel],$plan[$rel],[StringComparison]::Ordinal)){continue}
  Set-ScarFile (Join-Path $root $rel) $plan[$rel]
  $written+=$rel
 }
}catch{
 $failure=$_
 $rollbackFailed=$false
 foreach($rel in $written){
  try{Set-ScarFile (Join-Path $root $rel) $prior[$rel]}catch{$rollbackFailed=$true;Write-Warning "Could not restore $rel"}
 }
 if(!$rollbackFailed){foreach($file in $created){[IO.File]::Delete($file)}}
 throw $failure
}
if($mode -eq '2'){
 foreach($rel in $plan.Keys){
  $bak=Get-ScarBackup $rel
  [IO.File]::Delete($bak)
  [IO.File]::Delete($bak+'.added')
 }
 Write-Host 'Restored pre-installation files.'
}elseif($mode -eq '4'){
 Write-Host 'Locks disabled. Load each campaign, advance at least 35 days, save, exit, then run 2.'
}else{Write-Host 'Required blocks installed. Keep the BAT and CMR-010 backups.'}
