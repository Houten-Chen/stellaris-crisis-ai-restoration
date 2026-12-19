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
Write-Host 'Contingency Fleet Hold 0.1.1 | Experimental standalone patch for 4.6.2 | Changes checksum'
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

# Actual local orbit and bombardment, never just a queued action or a route flag.
ctgsiege_orbit = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   ctgsiege_colony = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
ctgsiege_bombing = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   ctgsiege_colony = yes
   has_orbital_bombardment = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
'@
 'events/ctgsiege.txt'=@'
namespace = ctgsiege

# Discovery only. The recurring timer belongs exclusively to ctgsiege.2.
fleet_event = {
 id = ctgsiege.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = ctgsiege_watch }
  NOT = { has_fleet_flag = ctgsiege_cleanup }
  OR = {
   has_fleet_flag = ctgsiege_active
   AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
  }
 }
 immediate = { fleet_event = { id = ctgsiege.2 } }
}

fleet_event = {
 id = ctgsiege.2
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  remove_fleet_flag = ctgsiege_watch
  # Undo legacy premature locks before testing is_disabled.
  fleet_event = { id = ctgsiege.6 }
  if = {
   limit = {
    OR = {
     has_fleet_flag = ctgsiege_active
     AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
    }
   }
   set_timed_fleet_flag = { flag = ctgsiege_watch days = 8 }
   fleet_event = { id = ctgsiege.2 days = 3 }
   if = {
    limit = { is_in_combat = yes }
    # Keep the assignment, but never clear orders during combat.
    remove_fleet_flag = ctgsiege_course
   }
   else_if = {
    limit = { NOT = { AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes } } }
    fleet_event = { id = ctgsiege.4 }
   }
   else_if = {
    limit = {
     NOT = { has_fleet_flag = ctgsiege_cleanup }
     OR = { is_disabled = no has_fleet_flag = ctgsiege_bombard_lock }
    }
    solar_system = {
     if = {
      limit = { any_system_planet = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } }
       save_event_target_as = ctgsiege_target
      }
     }
     else_if = {
      limit = { any_system_planet = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root }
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
  }
 }
}

# Guard callbacks before removing a route; never interfere with a live battle.
fleet_event = {
 id = ctgsiege.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no }
 immediate = {
  set_timed_fleet_flag = { flag = ctgsiege_cleanup days = 2 }
  if = { limit = { has_fleet_flag = ctgsiege_active } set_event_locked = no }
  remove_fleet_flag = ctgsiege_bombard_lock
  remove_fleet_flag = ctgsiege_passive
  remove_fleet_flag = ctgsiege_course
  remove_fleet_flag = ctgsiege_active
  remove_fleet_flag = ctgsiege_managed
  clear_orders = yes
  clear_fleet_actions = this
  remove_auto_move_target = yes
  if = {
   limit = { exists = solar_system }
   solar_system = {
    every_system_planet = {
     limit = { has_planet_flag = ctgsiege_pin@root }
     remove_planet_flag = ctgsiege_pin@root
    }
   }
  }
  if = { limit = { exists = owner owner = { is_country_type = ai_empire } } set_fleet_stance = aggressive }
 }
}

fleet_event = {
 id = ctgsiege.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = ctgsiege_active }
 immediate = { fleet_event = { id = ctgsiege.3 } }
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

# Migrate existing assignments and release an orbit lock when bombardment ends.
# No orders are cleared here, including during a combat interruption.
fleet_event = {
 id = ctgsiege.6
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = { has_fleet_flag = ctgsiege_active NOT = { has_fleet_flag = ctgsiege_managed } }
   set_event_locked = no
   set_fleet_flag = ctgsiege_managed
   remove_fleet_flag = ctgsiege_course
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = ctgsiege_bombard_lock
    OR = { ctgsiege_enabled = no ctgsiege_line = no ctgsiege_bombing = no is_in_combat = yes }
   }
   set_event_locked = no
   remove_fleet_flag = ctgsiege_bombard_lock
   remove_fleet_flag = ctgsiege_course
  }
  if = {
   limit = {
    has_fleet_flag = ctgsiege_passive
    OR = { ctgsiege_enabled = no ctgsiege_line = no ctgsiege_orbit = no is_in_combat = yes }
   }
   remove_fleet_flag = ctgsiege_passive
   set_fleet_stance = aggressive
  }
 }
}

fleet_event = {
 id = ctgsiege.7
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no }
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
    limit = { event_target:ctgsiege_target = { any_fleet_in_orbit = { is_same_value = root } } }
    # Retain a real orbit intact; changing stance does not clear its actions.
    set_fleet_flag = ctgsiege_active
    set_fleet_flag = ctgsiege_managed
    remove_fleet_flag = ctgsiege_course
    solar_system = {
     every_system_planet = {
      limit = { has_planet_flag = ctgsiege_pin@root NOT = { is_same_value = event_target:ctgsiege_target } }
      remove_planet_flag = ctgsiege_pin@root
     }
    }
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    fleet_event = { id = ctgsiege.8 }
   }
   else_if = {
    limit = {
     has_fleet_flag = ctgsiege_managed
     has_fleet_flag = ctgsiege_course
     event_target:ctgsiege_target = { has_planet_flag = ctgsiege_pin@root }
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A route flag alone is not proof that its movement order still exists.
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
   }
   else = {
    fleet_event = { id = ctgsiege.3 }
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
    set_fleet_flag = ctgsiege_active
    set_fleet_flag = ctgsiege_managed
    set_timed_fleet_flag = { flag = ctgsiege_course days = 30 }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:ctgsiege_target orbit_planet = event_target:ctgsiege_target }
   }
  }
  else = { fleet_event = { id = ctgsiege.4 } }
 }
}

# A queued orbit does not qualify. Apply the lock only to actual bombardment.
fleet_event = {
 id = ctgsiege.8
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  ctgsiege_enabled = yes
  ctgsiege_line = yes
  ctgsiege_orbit = yes
  is_in_combat = no
  OR = { is_disabled = no has_fleet_flag = ctgsiege_bombard_lock }
 }
 immediate = {
  if = {
   limit = { NOT = { has_fleet_flag = ctgsiege_passive } }
   set_fleet_stance = passive
   set_fleet_flag = ctgsiege_passive
  }
  if = {
   limit = { ctgsiege_bombing = yes NOT = { has_fleet_flag = ctgsiege_bombard_lock } }
   set_fleet_flag = ctgsiege_bombard_lock
   set_event_locked = yes
  }
 }
}

# Orbit hooks update state without starting another recurring timer.
fleet_event = {
 id = ctgsiege.9
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = ctgsiege_cleanup }
  OR = { has_fleet_flag = ctgsiege_active AND = { ctgsiege_enabled = yes ctgsiege_line = yes } }
 }
 immediate = {
  fleet_event = { id = ctgsiege.6 }
  fleet_event = { id = ctgsiege.1 }
  if = {
   limit = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_orbit = yes is_in_combat = no }
   solar_system = {
    random_system_planet = {
     limit = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } }
     save_event_target_as = ctgsiege_target
    }
   }
   fleet_event = { id = ctgsiege.7 }
  }
 }
}
'@
 'common/on_actions/ctgsiege.txt'=@'
on_entering_system_fleet = { events = { ctgsiege.1 } }
on_fleet_exit_battle = { events = { ctgsiege.1 } }
on_monthly_pulse = { events = { ctgsiege.5 } }
on_fleet_enter_orbit = { events = { ctgsiege.9 } }
on_fleet_leave_orbit = { events = { ctgsiege.9 } }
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
