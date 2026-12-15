@echo off
setlocal DisableDelayedExpansion
set "CTGS_FILE=%~f0"
set "CTGS_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:CTGS_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# CTGS'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# CTGS-BEGIN
$root=[IO.Path]::GetDirectoryName($env:CTGS_FILE)
$mode=$env:CTGS_MODE
Write-Host 'Contingency Fleet Hold 0.1.0 | Experimental standalone patch for 4.6.2 | Changes checksum'
Write-Host 'Close Stellaris before changing scripts. Keep a separate save.'
Write-Host '1 Install   4 Release fleet locks only   2 Restore files   Enter Quit'
Write-Host 'Before restore: run 4, load each affected save, advance 35 days, save and exit.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','4'){return}
$files=[ordered]@{
 'common/scripted_triggers/ctgsiege.txt'=@'
# All checks below are evaluated from a military fleet event.
ctgsiege_enabled = { always = yes }
ctgsiege_line = {
 exists = owner
 exists = controller
 owner = { is_country_type = ai_empire }
 controller = { is_same_value = root.owner }
 is_mobile = yes
 is_ship_class = shipclass_military
 exists = solar_system
}
ctgsiege_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = { is_hostile = root.owner }
 controller = { is_hostile = root.owner }
 NOT = { has_planet_flag = exile_planet }
}
ctgsiege_local = {
 solar_system = { any_system_planet = { ctgsiege_colony = yes } }
}
'@
 'events/ctgsiege.txt'=@'
namespace = ctgsiege

# Start one timer per military fleet. Reuse the monthly pulse only for discovery and recovery.
fleet_event = {
 id = ctgsiege.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = ctgsiege_watch }
  OR = {
   has_fleet_flag = ctgsiege_active
   AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
  }
 }
 immediate = { fleet_event = { id = ctgsiege.2 } }
}

# Only this event owns the recurring timer. Resolve the current target before changing orders.
fleet_event = {
 id = ctgsiege.2
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = { limit = { has_fleet_flag = ctgsiege_watch } remove_fleet_flag = ctgsiege_watch }
  if = {
   limit = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
   set_timed_fleet_flag = { flag = ctgsiege_watch days = 8 }
   fleet_event = { id = ctgsiege.2 days = 3 }
   if = {
    limit = { is_in_combat = no is_disabled = no }
    # Preserve the destination in transit and in orbit. Prefer an existing bombardment on discovery.
    solar_system = {
     if = {
      limit = { any_system_planet = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root }
       save_event_target_as = ctgsiege_target
      }
     }
     else_if = {
      limit = { any_system_planet = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } }
       save_event_target_as = ctgsiege_target
      }
     }
     else = {
      random_system_planet = {
       limit = { ctgsiege_colony = yes }
       save_event_target_as = ctgsiege_target
      }
     }
    }
    fleet_event = { id = ctgsiege.7 }
   }
   else = {
    # Require a fresh route after combat. Never issue movement orders during combat.
    if = { limit = { has_fleet_flag = ctgsiege_course } remove_fleet_flag = ctgsiege_course }
   }
  }
  else_if = {
   limit = { has_fleet_flag = ctgsiege_active }
   fleet_event = { id = ctgsiege.4 }
  }
 }
}

# Synchronous cleanup shared by retarget and final release. Never queue a timer here.
fleet_event = {
 id = ctgsiege.3
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = { limit = { has_fleet_flag = ctgsiege_active } set_event_locked = no }
  clear_fleet_actions = this
  remove_auto_move_target = yes
  if = { limit = { is_in_combat = no } clear_orders = yes }
  if = {
   limit = { exists = solar_system }
   solar_system = {
    every_system_planet = {
     limit = { has_planet_flag = ctgsiege_pin@root }
     remove_planet_flag = ctgsiege_pin@root
    }
   }
  }
  remove_fleet_flag = ctgsiege_course
  remove_fleet_flag = ctgsiege_active
 }
}

fleet_event = {
 id = ctgsiege.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = ctgsiege_active }
 immediate = {
  fleet_event = { id = ctgsiege.3 }
  if = { limit = { exists = owner owner = { is_country_type = ai_empire } } set_fleet_stance = aggressive }
 }
}

fleet_event = {
 id = ctgsiege.7
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = {
    exists = event_target:ctgsiege_target
    event_target:ctgsiege_target = {
     ctgsiege_colony = yes
     solar_system = { is_same_value = root.solar_system }
    }
   }
   if = {
    limit = {
     has_fleet_flag = ctgsiege_active
     event_target:ctgsiege_target = {
      has_planet_flag = ctgsiege_pin@root
      OR = {
       root = { has_fleet_flag = ctgsiege_course }
       AND = {
        has_orbital_bombardment = yes
        any_fleet_in_orbit = { is_same_value = root }
       }
      }
     }
    }
    # Renew only the pin. Never clear a working bombardment on a timer.
    event_target:ctgsiege_target = {
     remove_planet_flag = ctgsiege_pin@root
     set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 }
    }
   }
   else = {
    fleet_event = { id = ctgsiege.3 }
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:ctgsiege_target orbit_planet = event_target:ctgsiege_target }
    fleet_event = { id = ctgsiege.8 }
   }
  }
  else = { fleet_event = { id = ctgsiege.4 } }
 }
}

fleet_event = {
 id = ctgsiege.8
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  set_fleet_stance = passive
  set_fleet_flag = ctgsiege_active
  set_fleet_flag = ctgsiege_course
  set_event_locked = yes
 }
}

event = {
 id = ctgsiege.5
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = ai_empire }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_military is_mobile = yes }
    fleet_event = { id = ctgsiege.1 }
   }
  }
 }
}
'@
 'common/on_actions/ctgsiege.txt'=@'
on_entering_system_fleet = { events = { ctgsiege.1 } }
on_fleet_exit_battle = { events = { ctgsiege.1 } }
on_monthly_pulse = { events = { ctgsiege.5 } }
'@
}
$tr='common/scripted_triggers/ctgsiege.txt'
if($mode -eq '4'){
 $files[$tr]=$files[$tr].Replace('ctgsiege_enabled = { always = yes }','ctgsiege_enabled = { always = no }')
}
function Write-HoldFile($path,[byte[]]$bytes){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 [IO.File]::WriteAllBytes($tmp,$bytes)
 if([IO.File]::Exists($path)){
  [IO.File]::Replace($tmp,$path,($tmp+'.old'))
  [IO.File]::Delete($tmp+'.old')
 }else{[IO.File]::Move($tmp,$path)}
}
# Preserve all original bytes outside the army branch, including a possible BOM.
$armyRel='events/crisis_events_3.txt'
$armyPath=Join-Path $root $armyRel
$armyBackup=Join-Path $root 'CTGS-010-events-crisis_events_3.txt.bak'
if($mode -eq '1'){
 $bytes=[Text.Encoding]::GetEncoding(28591)
 $source=$bytes.GetString([IO.File]::ReadAllBytes($armyPath))
 $mask=[regex]::Replace($source,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $header='(?m)^\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\b(?:(?!^\s*(?:carrier_event|country_event|planet_event)\s*=\s*\{)[\s\S])*?\bimmediate\s*=\s*\{\s*'
 $gate='if\s*=\s*\{\s*limit\s*=\s*\{\s*owner\s*=\s*\{\s*count_owned_army\s*=\s*\{\s*limit\s*=\s*\{\s*army_type\s*=\s*"?robotic_army"?\s*\}\s*count\s*>\s*140\s*\}\s*\}\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\s*days\s*=\s*300\s*\}\s*\}\s*else_'
 $bomb='if\s*=\s*\{\s*limit\s*=\s*\{\s*has_orbital_bombardment\s*=\s*yes\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\s*days\s*=\s*300\s*\}\s*\}'
 $matchesArmy=[regex]::Matches($mask,$header+'(?<cap>'+$gate+')?'+$bomb)
 if($matchesArmy.Count -ne 1){throw 'Expected one matching army reinforcement block in crisis.2052. No files changed.'}
 $cap=$matchesArmy[0].Groups['cap']
 if($cap.Success){
  $start=$mask.LastIndexOf('{',$cap.Index)+1
  $newline=if($source.Substring($start,$cap.Index-$start).Contains("`r`n")){"`r`n"}else{"`n"}
  $source=$source.Remove($start,$cap.Index+$cap.Length-$start).Insert($start,$newline+"`t`t# CTGS: defer only during orbital bombardment."+$newline+"`t`t")
  if(![IO.File]::Exists($armyBackup)){[IO.File]::Copy($armyPath,$armyBackup)}
  Write-HoldFile $armyPath ($bytes.GetBytes($source))
 }
}elseif($mode -eq '2' -and [IO.File]::Exists($armyBackup)){
 Write-HoldFile $armyPath ([IO.File]::ReadAllBytes($armyBackup))
 [IO.File]::Delete($armyBackup)
}
foreach($rel in $files.Keys){
 $path=Join-Path $root $rel
 $bak=Join-Path $root ('CTGS-010-'+$rel.Replace('/','-')+'.bak')
 if($mode -eq '2'){
  if([IO.File]::Exists($bak)){
   Write-HoldFile $path ([IO.File]::ReadAllBytes($bak))
   [IO.File]::Delete($bak)
  }elseif([IO.File]::Exists($bak+'.added')){
   [IO.File]::Delete($path)
   [IO.File]::Delete($bak+'.added')
  }
 }else{
  if(![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
   if($mode -eq '4'){continue}
   if([IO.File]::Exists($path)){[IO.File]::Copy($path,$bak)}
   else{[IO.File]::WriteAllText($bak+'.added','Added by Contingency Fleet Hold')}
  }
  Write-HoldFile $path ([Text.Encoding]::ASCII.GetBytes($files[$rel]+[Environment]::NewLine))
 }
}
switch($mode){
 '1'{Write-Host 'Installed. Army count gate removed. Keep this BAT and CTGS-010 backups.'}
 '4'{Write-Host 'Locks disabled. Load each affected save, advance 35 days, save, exit, then run 2.'}
 '2'{Write-Host 'Restore complete.'}
}
