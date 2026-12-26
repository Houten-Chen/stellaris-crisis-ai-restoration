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

Write-Host 'Contingency Hub Recovery 0.1.1 | Windows 4.6.2'
Write-Host 'Close Stellaris. Keep a separate save. This changes the checksum.'
Write-Host '1 Install   2 Restore files   3 Check only   Enter Quit'
Write-Host 'This patch creates no fleet locks; recorded gameplay changes survive file restoration.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3'){return}
$enc=[Text.Encoding]::GetEncoding(28591)
$plan=[ordered]@{}
$targets=@(
'events/cthub.txt','common/on_actions/cthub.txt','common/scripted_triggers/cthub.txt'
)
function Get-ScarBackup($rel){Join-Path $root ('CTH-010-'+$rel.Replace('/','-')+'.bak')}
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

# Validate the native effect we invoke. Only required code blocks are checked.
$nativePath=Join-Path $root 'common/scripted_effects/00_scripted_effects.txt'
$native=$enc.GetString([IO.File]::ReadAllBytes($nativePath))
$mask=[regex]::Replace($native,'#[^\r\n]*',{param($m) ' '*$m.Length})
$hits=[regex]::Matches($mask,'(?m)^destroy_machine_world\s*=\s*\{')
if($hits.Count -ne 1){throw 'Expected one native destroy_machine_world block.'}
$a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
if($depth){throw 'Unbalanced native destroy_machine_world block.'}
$body=$mask.Substring($a,$b-$a)
foreach($anchor in @('change_pc\s*=\s*pc_broken','which\s*=\s*"?machine_worlds_destroyed"?','id\s*=\s*crisis\.2035')){
 if($body -notmatch $anchor){throw 'Missing required native core-destruction code block.'}
}
$files=[ordered]@{
 'events/cthub.txt'=@'
namespace = cthub

# Native hubs activate in stages. Once all four are observed operational, keep
# recovery armed through later losses, but only while the crisis is active.
event = {
 id = cthub.1
 hide_window = yes
 is_triggered_only = yes
 trigger = { cthub_crisis_active = yes }
 immediate = {
  if = {
   limit = { NOT = { has_global_flag = cthub_monitoring_started } }
   if = {
    limit = { cthub_four_cores_ready = yes }
    set_global_flag = cthub_monitoring_started
   }
  }
  if = {
   limit = { has_global_flag = cthub_monitoring_started }
   every_galaxy_planet = {
    limit = { cthub_initial_core = yes cthub_normal = no }
    carrier_event = { id = cthub.2 }
   }
  }
  # Count after repair so a Heart revealed by the last repair is included.
  random_country = {
   limit = { has_event_chain = ai_crisis_chain }
   country_event = { id = cthub.3 }
  }
 }
}

carrier_event = {
 id = cthub.2
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  cthub_crisis_active = yes
  has_global_flag = cthub_monitoring_started
  cthub_initial_core = yes
  cthub_normal = no
 }
 immediate = {
  random_country = {
   limit = { is_country_type = ai_empire }
   save_event_target_as = AI_crisis
  }
  # A stale colossus flag must not suppress the vanilla conversion to pc_broken.
  # Genuine colossus remnants were already excluded by cthub_destroyed.
  remove_carrier_flag = destroyed_by_colossus
  destroy_machine_world = yes
 }
}

country_event = {
 id = cthub.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { cthub_crisis_active = yes has_event_chain = ai_crisis_chain }
 immediate = {
  set_variable = { which = cthub_active value = 0 }
  if = {
   limit = { has_global_flag = ai_invasion_ongoing }
   every_galaxy_planet = {
    limit = {
     OR = { cthub_initial_core = yes has_planet_flag = machine_lair }
     cthub_operational = yes
    }
    root = { change_variable = { which = cthub_active value = 1 } }
   }
  }
  every_country = {
   limit = { has_event_chain = ai_crisis_chain }
   reset_event_chain_counter = { event_chain = ai_crisis_chain counter = active_machine_worlds }
   add_event_chain_counter = {
    event_chain = ai_crisis_chain
    counter = active_machine_worlds
    amount = root.cthub_active
   }
  }
 }
}
'@
 'common/on_actions/cthub.txt'=@'
on_monthly_pulse = { events = { cthub.1 } }
'@
 'common/scripted_triggers/cthub.txt'=@'
# Discovery, recovery and census stop when the invasion or its event chain ends.
cthub_crisis_active = {
 has_global_flag = ai_invasion_ongoing
 NOT = { has_global_flag = ai_invasion_defeated }
 any_country = { is_country_type = ai_empire }
 any_country = { has_event_chain = ai_crisis_chain }
}

# Identity flags also exist on dormant candidates. Arm recovery only after all
# four distinct initial hubs are actual, operational Contingency colonies.
cthub_four_cores_ready = {
 any_galaxy_planet = { has_planet_flag = machine_world_1 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_2 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_3 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_4 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
}

# Planet identity survives changes of class. The Heart is not an initial core.
cthub_initial_core = {
 OR = {
  has_planet_flag = machine_world_1
  has_planet_flag = machine_world_2
  has_planet_flag = machine_world_3
  has_planet_flag = machine_world_4
 }
 NOT = { has_planet_flag = machine_lair }
}

cthub_operational = {
 is_planet_class = pc_ai
 exists = owner
 owner = { is_country_type = ai_empire }
 exists = controller
 controller = { is_country_type = ai_empire }
}

# Normal terminal results from vanilla destruction / planet-killer scripts.
cthub_destroyed = {
 OR = {
  is_planet_class = pc_broken
  is_planet_class = pc_shattered
  is_planet_class = pc_shattered_2
  is_planet_class = pc_shielded
  AND = {
   is_planet_class = pc_toxic
   has_carrier_flag = destroyed_by_colossus
  }
 }
}

cthub_normal = {
 OR = { cthub_operational = yes cthub_destroyed = yes }
}
'@
}
foreach($key in $files.Keys){$plan[$key]=$files[$key]+[Environment]::NewLine}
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
}else{Write-Host 'Required blocks installed. Keep the BAT and CTH-010 backups.'}
