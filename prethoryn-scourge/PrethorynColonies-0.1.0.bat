@echo off
setlocal DisableDelayedExpansion
set "PSC_FILE=%~f0"
set "PSC_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:PSC_FILE);$p=$s.Substring($s.IndexOf('# PSC'+'-PS-BEGIN')); & ([scriptblock]::Create($p))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "PSC_RC=%errorlevel%"
if "%~1"=="" pause
exit /b %PSC_RC%
# PSC-PS-BEGIN
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetDirectoryName($env:PSC_FILE)
$mode=$env:PSC_MODE
Write-Host 'Prethoryn Colonies 0.1.0 | Stellaris 4.6.2 | Experimental'
Write-Host 'Close the game first. This changes the checksum. Keep a separate save.'
if(!$mode){$mode=Read-Host '1 Install   2 Restore   Enter Quit'}
if($mode -notin '1','2'){return}
# Treat source bytes as single characters to preserve the original encoding.
$enc=[Text.Encoding]::GetEncoding(28591)
$lf=[string][char]10
$crlf=[string][char]13+$lf
$files=@('events/crisis_events_1.txt','events/psc_colonies.txt','common/on_actions/psc_colonies.txt')
function Get-PscBackup($rel){return Join-Path $root ('PSC-010-'+$rel.Replace('/','-')+'.bak')}
function Set-PscText($path,$text){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 [IO.File]::WriteAllBytes($tmp,$enc.GetBytes($text))
 if([IO.File]::Exists($path)){
  [IO.File]::Replace($tmp,$path,($tmp+'.old'))
  [IO.File]::Delete($tmp+'.old')
 }else{[IO.File]::Move($tmp,$path)}
}
if($mode -eq '2'){
 foreach($rel in $files){
  $path=Join-Path $root $rel
  $bak=Get-PscBackup $rel
  if([IO.File]::Exists($bak)){
   Set-PscText $path ($enc.GetString([IO.File]::ReadAllBytes($bak)))
   [IO.File]::Delete($bak)
  }elseif([IO.File]::Exists($bak+'.added')){
   [IO.File]::Delete($path)
   [IO.File]::Delete($bak+'.added')
  }
 }
 Write-Host 'Restore complete.'
 return
}
# Mask comments and quoted strings without changing character positions.
function Get-PscMask($s){
 return [regex]::Replace($s,'#[^\r\n]*|"(?:\\.|[^"\\])*"', [System.Text.RegularExpressions.MatchEvaluator]{param($m) ' '*$m.Length})
}
function Find-PscEnd($s,$open){
 $depth=0
 foreach($tok in [regex]::Matches($s.Substring($open),'[{}]')){
  if($tok.Value -eq '{'){$depth++}
  if($tok.Value -eq '}'){$depth--;if(!$depth){return ($open+$tok.Index)}}
 }
 throw "$rel crisis.$id - unclosed script block."
}
function Get-PscOne($s,$pattern,$label){
 $hits=[regex]::Matches($s,$pattern)
 if($label -eq 'event'){
  $hits=@(foreach($h in $hits){
   $pre=$s.Substring(0,$h.Index)
   if(([regex]::Matches($pre,'\{')).Count -eq ([regex]::Matches($pre,'\}')).Count){$h}
  })
 }
 if($hits.Count -ne 1){throw "$rel crisis.$id - expected one $label, found $($hits.Count). No files changed."}
 return $hits[0]
}
$rel=$files[0]
$id=202
$src=$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
$windows=$src.Contains($crlf)
$text=$src.Replace($crlf,$lf)
$masked=Get-PscMask $text
$hit=Get-PscOne $masked '(?m)^[ \t]*carrier_event\s*=\s*\{[^{}]*?\bid\s*=\s*crisis\.202(?![\w.])' 'event'
$end=Find-PscEnd $masked ($masked.IndexOf('{',$hit.Index))
$event=$masked.Substring($hit.Index,$end-$hit.Index+1)
$imm=Get-PscOne $event '\bimmediate\s*=\s*\{' 'immediate block'
$start=$hit.Index+$imm.Index+$imm.Length
$stop=Find-PscEnd $masked ($start-1)
$b=$masked.Substring($start,$stop-$start)
$body=$text.Substring($start,$stop-$start)
$done=$b -match '\bid\s*=\s*pscolony\.4\b'
$scope=if($done){'controller'}else{'from'}
$target=Get-PscOne $b ('(?i)\b'+$scope+'\s*=\s*\{\s*save_event_target_as\s*=\s*swarm\s*\}') 'invader target'
$pc=Get-PscOne $b '\bif\s*=\s*\{\s*limit\s*=\s*\{\s*is_artificial\s*=\s*no\s*\}\s*change_pc\s*=\s*pc_infested\b' 'natural world conversion'
$branchEnd=Find-PscEnd $b ($b.IndexOf('{',$pc.Index))
$tail=$b.Substring($pc.Index+$pc.Length,$branchEnd-$pc.Index-$pc.Length)
if($done){
 $null=Get-PscOne $tail '^\s*set_timed_planet_flag\s*=\s*\{\s*flag\s*=\s*psc_converting\s*days\s*=\s*6\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*pscolony\.4\s*days\s*=\s*3\s*\}\s*$' 'delayed assignment'
 $null=Get-PscOne $b 'limit\s*=\s*\{\s*NOT\s*=\s*\{\s*has_planet_flag\s*=\s*psc_converting\s*\}\s*\}' 'construction guard'
}else{
 $assign=Get-PscOne $tail 'set_owner\s*=\s*event_target:swarm\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.215\s*\}' 'ownership and recount'
}
# Reuse the installed construction path without shipping a copy of the game file.
$vanilla='\bsolar_system\s*=\s*\{\s*if\s*=\s*\{\s*limit\s*=\s*\{\s*NOR\s*=\s*\{\s*exists\s*=\s*starbase\b'
$common='\bif\s*=\s*\{\s*limit\s*=\s*\{\s*is_planet_class\s*=\s*pc_infested\s*is_colony\s*=\s*yes\s*exists\s*=\s*owner\s*owner\s*=\s*\{\s*is_country_type\s*=\s*swarm\s*\}'
$site=Get-PscOne $b ('(?:'+$vanilla+'|'+$common+')') 'construction block'
$last=Find-PscEnd $b ($b.IndexOf('{',$site.Index))
$len=$last-$site.Index+1
$block=$b.Substring($site.Index,$len)
if($site.Value -match $vanilla){
 $null=Get-PscOne $block '\bcreate_starbase\s*=\s*\{\s*size\s*=\s*starbase_swarm\s*owner\s*=\s*event_target:swarm\s*\}' 'Scourge starbase'
}else{
 $null=Get-PscOne $block '\bsave_event_target_as\s*=\s*starbase_system\b' 'system target'
 $null=Get-PscOne $block '\bcountry_event\s*=\s*\{\s*id\s*=\s*lcrbase\.(?:5|1\s+days\s*=\s*1)\s*\}' 'shared construction callback'
}
$station=$body.Substring($site.Index,$len)
if(!$done){
 $guard='if = { limit = { NOT = { has_planet_flag = psc_converting } }'+$lf+'            '+$station+$lf+'        }'
 $body=$body.Remove($site.Index,$len).Insert($site.Index,$guard)
 $pos=$pc.Index+$pc.Length+$assign.Index
 $delay='set_timed_planet_flag = { flag = psc_converting days = 6 }'+$lf+'            carrier_event = { id = pscolony.4 days = 3 }'
 $body=$body.Remove($pos,$assign.Length).Insert($pos,$delay)
 $body=$body.Remove($target.Index,$target.Length).Insert($target.Index,'controller = { save_event_target_as = swarm }')
 $text=$text.Substring(0,$start)+$body+$text.Substring($stop)
}
if($windows){$text=$text.Replace($lf,$crlf)}
$hooks='on_colony_destroyed = { events = { pscolony.1 } }'+$lf+'on_pop_purged = { events = { pscolony.2 } }'+$lf
$events=@'
namespace = pscolony

# The outgoing owner and occupying controller still exist at this point.
carrier_event = {
 id = pscolony.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pop_amount = 0
  exists = controller
  controller = { is_country_type = swarm }
  exists = owner
  owner = { NOT = { is_country_type = swarm } }
  is_artificial = no
  NOR = {
   is_planet_class = pc_infested
   has_planet_flag = psc_pending
   has_planet_flag = psc_converting
  }
 }
 immediate = {
  controller = { save_event_target_as = psc_invader }
  set_timed_planet_flag = { flag = psc_pending days = 3 }
  carrier_event = { id = pscolony.3 days = 1 }
 }
}

# A colony loss by itself never authorizes conversion.
carrier_event = {
 id = pscolony.2
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  has_planet_flag = psc_pending
  pop_amount = 0
 }
 immediate = {
  set_timed_planet_flag = { flag = psc_purged days = 3 }
 }
}

carrier_event = {
 id = pscolony.3
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = {
    has_planet_flag = psc_pending
    has_planet_flag = psc_purged
    exists = event_target:psc_invader
    event_target:psc_invader = { is_country_type = swarm }
    pop_amount = 0
    is_colony = no
    is_under_colonization = no
    is_artificial = no
    colonizable_planet = yes
    NOR = {
     exists = owner
     exists = controller
     is_planet_class = pc_infested
     has_planet_flag = psc_converting
    }
   }
   event_target:psc_invader = { save_event_target_as = swarm }
   change_pc = pc_infested
   set_timed_planet_flag = { flag = psc_converting days = 6 }
   carrier_event = { id = pscolony.4 days = 3 }
  }
  remove_planet_flag = psc_pending
  remove_planet_flag = psc_purged
 }
}

# Both paths finish here after the original colony has been cleared.
carrier_event = {
 id = pscolony.4
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  has_planet_flag = psc_converting
  is_planet_class = pc_infested
  is_under_colonization = no
  exists = event_target:swarm
  event_target:swarm = { is_country_type = swarm }
  OR = { NOT = { exists = owner } owner = { is_same_value = event_target:swarm } }
  OR = { NOT = { exists = controller } controller = { is_same_value = event_target:swarm } }
 }
 immediate = {
  remove_planet_flag = psc_converting
  if = {
   limit = { NOT = { exists = owner } }
   set_owner = event_target:swarm
  }
  if = {
   limit = {
    is_colony = yes
    exists = owner
    owner = { is_same_value = event_target:swarm }
   }
   carrier_event = { id = crisis.215 }
   @STATION@
  }
 }
}
'@
$events=$events.Replace($crlf,$lf).Replace('@STATION@',$station)+$lf
$out=@($text,$events,$hooks)
foreach($rel in $files){
 $path=Join-Path $root $rel
 $bak=Get-PscBackup $rel
 if(![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
  if([IO.File]::Exists($path)){[IO.File]::Copy($path,$bak)}
  else{[IO.File]::WriteAllText($bak+'.added','Added by Prethoryn Colonies')}
 }
}
for($i=0;$i -lt $files.Count;$i++){Set-PscText (Join-Path $root $files[$i]) $out[$i]}
Write-Host 'Installed. Keep this BAT and PSC-010 backups for restore.'
