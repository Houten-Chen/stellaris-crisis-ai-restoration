@echo off
setlocal DisableDelayedExpansion
set "PSH_FILE=%~f0"
set "PSH_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:PSH_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# PSH'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# PSH-BEGIN
$root=[IO.Path]::GetDirectoryName($env:PSH_FILE)
$mode=$env:PSH_MODE
Write-Host 'Prethoryn Fleet Hold 0.1.0 | Experimental standalone patch for 4.6.2 | Changes checksum'
Write-Host 'Close Stellaris before changing scripts. Keep a separate save.'
Write-Host '1 Install   4 Release fleet locks   2 Restore files   Enter Quit'
Write-Host 'Before restore: run 4, load each affected save, advance 35 days, save and exit.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','4'){return}
$files=[ordered]@{
 'common/scripted_triggers/pshold.txt'=@'
# All checks below are evaluated from a military fleet event.
pshold_enabled = { always = yes }
pshold_line = {
 exists = owner
 exists = controller
 owner = { is_country_type = swarm }
 controller = { is_same_value = root.owner }
 is_mobile = yes
 is_ship_class = shipclass_military
 exists = solar_system
}
pshold_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = {
  NOR = { is_same_value = root.owner is_country_type = primitive }
 }
 controller = { NOT = { is_same_value = root.owner } }
 NOT = { has_planet_flag = exile_planet }
}
pshold_local = {
 solar_system = { any_system_planet = { pshold_colony = yes } }
}
pshold_wait = {
 OR = {
  solar_system = { any_system_planet = { pshold_colony = yes has_ground_combat = yes } }
  owner = {
   any_controlled_fleet = {
    is_ship_class = shipclass_transport
    is_mobile = yes
    exists = solar_system
    solar_system = {
     OR = {
      is_same_value = event_target:pshold_here
      distance = {
       source = event_target:pshold_here
       use_bypasses = no
       min_jumps = 1
       max_jumps = 3
      }
     }
    }
   }
  }
 }
}
pshold_in_orbit = {
 solar_system = {
  any_system_planet = {
   pshold_colony = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
'@
 'events/pshold.txt'=@'
namespace = pshold

# Start one timer per military fleet. Reuse the monthly pulse only for discovery and recovery.
fleet_event = {
 id = pshold.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = pshold_watch }
  OR = {
   has_fleet_flag = pshold_active
   AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes }
  }
 }
 immediate = { fleet_event = { id = pshold.2 } }
}

fleet_event = {
 id = pshold.2
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = { limit = { has_fleet_flag = pshold_watch } remove_fleet_flag = pshold_watch }
  if = {
   limit = { pshold_enabled = yes pshold_line = yes pshold_local = yes }
   set_timed_fleet_flag = { flag = pshold_watch days = 8 }
   fleet_event = { id = pshold.2 days = 3 }
   if = {
    limit = { is_in_combat = no is_disabled = no }
    solar_system = { save_event_target_as = pshold_here }
    if = {
     limit = { NOT = { has_fleet_flag = pshold_active } }
     set_fleet_flag = pshold_active
     set_fleet_stance = passive
    }
    if = {
     limit = { pshold_wait = yes }
     if = {
      limit = {
       OR = {
        NOT = { has_fleet_flag = pshold_waiting }
        NOT = { has_fleet_flag = pshold_course }
        pshold_in_orbit = yes
       }
      }
      if = {
       limit = { NOT = { has_fleet_flag = pshold_waiting } }
       set_fleet_flag = pshold_waiting
      }
      solar_system = { star = { save_event_target_as = pshold_sun } }
      fleet_event = { id = pshold.3 }
      if = {
       limit = { exists = event_target:pshold_sun }
       queue_actions = { move_to = event_target:pshold_sun }
      }
      set_event_locked = yes
     }
    }
    else_if = {
     limit = {
      OR = {
       has_fleet_flag = pshold_waiting
       NOT = { has_fleet_flag = pshold_sieging }
       AND = {
        pshold_in_orbit = no
        OR = {
         NOT = { has_fleet_flag = pshold_course }
         NOT = {
          solar_system = { any_system_planet = { pshold_colony = yes has_planet_flag = pshold_goal@root } }
         }
        }
       }
      }
     }
     if = {
      limit = { has_fleet_flag = pshold_waiting }
      remove_fleet_flag = pshold_waiting
     }
     if = {
      limit = { NOT = { has_fleet_flag = pshold_sieging } }
      set_fleet_flag = pshold_sieging
     }
     solar_system = {
      if = {
       limit = { any_system_planet = { pshold_colony = yes any_fleet_in_orbit = { is_same_value = root } } }
       random_system_planet = {
        limit = { pshold_colony = yes any_fleet_in_orbit = { is_same_value = root } }
        save_event_target_as = pshold_target
       }
      }
      else_if = {
       limit = { any_system_planet = { pshold_colony = yes has_planet_flag = pshold_goal@root } }
       random_system_planet = {
        limit = { pshold_colony = yes has_planet_flag = pshold_goal@root }
        save_event_target_as = pshold_target
       }
      }
      else_if = {
       limit = { any_system_planet = { pshold_colony = yes has_orbital_bombardment = no } }
       random_system_planet = {
        limit = { pshold_colony = yes has_orbital_bombardment = no }
        save_event_target_as = pshold_target
       }
      }
      else = {
       random_system_planet = {
        limit = { pshold_colony = yes }
        save_event_target_as = pshold_target
       }
      }
     }
     if = {
      limit = {
       exists = event_target:pshold_target
       event_target:pshold_target = { pshold_colony = yes solar_system = { is_same_value = event_target:pshold_here } }
      }
      event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_goal@root days = 90 } }
      if = {
       limit = {
        NOT = {
         event_target:pshold_target = {
          has_orbital_bombardment = yes
          any_fleet_in_orbit = { is_same_value = root }
         }
        }
       }
       fleet_event = { id = pshold.3 }
       set_fleet_bombardment_stance = armageddon
       queue_actions = { move_to = event_target:pshold_target orbit_planet = event_target:pshold_target }
      }
      set_event_locked = yes
     }
    }
   }
   else = {
    if = { limit = { has_fleet_flag = pshold_course } remove_fleet_flag = pshold_course }
   }
  }
  else_if = {
   limit = { has_fleet_flag = pshold_active }
   fleet_event = { id = pshold.4 }
  }
 }
}

# Drop previous routes only on a mode change, new target or interrupted approach.
fleet_event = {
 id = pshold.3
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  set_event_locked = no
  clear_orders = yes
  clear_fleet_actions = this
  remove_auto_move_target = yes
  set_fleet_stance = passive
  if = { limit = { has_fleet_flag = pshold_course } remove_fleet_flag = pshold_course }
  set_timed_fleet_flag = { flag = pshold_course days = 45 }
 }
}

fleet_event = {
 id = pshold.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = pshold_active }
 immediate = {
  set_event_locked = no
  clear_fleet_actions = this
  if = { limit = { is_in_combat = no } clear_orders = yes remove_auto_move_target = yes }
  if = { limit = { exists = owner owner = { is_country_type = swarm } } set_fleet_stance = aggressive }
  remove_fleet_flag = pshold_active
  remove_fleet_flag = pshold_waiting
  remove_fleet_flag = pshold_sieging
  remove_fleet_flag = pshold_course
 }
}

event = {
 id = pshold.5
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = swarm }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_military is_mobile = yes }
    fleet_event = { id = pshold.1 }
   }
  }
 }
}
'@
 'common/on_actions/pshold.txt'=@'
on_entering_system_fleet = { events = { pshold.1 } }
on_fleet_exit_battle = { events = { pshold.1 } }
on_monthly_pulse = { events = { pshold.5 } }
'@
}
$tr='common/scripted_triggers/pshold.txt'
if($mode -eq '4'){
 $files[$tr]=$files[$tr].Replace('pshold_enabled = { always = yes }','pshold_enabled = { always = no }')
}
function Write-HoldFile($path,[byte[]]$bytes){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 [IO.File]::WriteAllBytes($tmp,$bytes)
 if([IO.File]::Exists($path)){
  [IO.File]::Replace($tmp,$path,($tmp+'.old'))
  [IO.File]::Delete($tmp+'.old')
 }else{[IO.File]::Move($tmp,$path)}
}
foreach($rel in $files.Keys){
 $path=Join-Path $root $rel
 $bak=Join-Path $root ('PSH-010-'+$rel.Replace('/','-')+'.bak')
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
   else{[IO.File]::WriteAllText($bak+'.added','Added by Prethoryn Fleet Hold')}
  }
  Write-HoldFile $path ([Text.Encoding]::ASCII.GetBytes($files[$rel]+[Environment]::NewLine))
 }
}
switch($mode){
 '1'{Write-Host 'Installed. Transport range: 0-3 hyperlane jumps. Keep this BAT and PSH-010 backups.'}
 '4'{Write-Host 'Locks disabled. Load each affected save, advance 35 days, save, exit, then run 2.'}
 '2'{Write-Host 'Restore complete.'}
}
