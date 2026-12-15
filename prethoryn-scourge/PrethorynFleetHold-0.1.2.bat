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
Write-Host 'Prethoryn Fleet Hold 0.1.2 | Experimental standalone patch for 4.6.2 | Changes checksum'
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
pshold_strong = {
 pshold_colony = yes
 planet_garrison_strength > 200
}
pshold_near = {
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

# Only this event owns the recurring timer. Resolve the current target before changing orders.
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
     limit = { solar_system = { any_system_planet = { pshold_colony = yes has_ground_combat = yes } } }
     fleet_event = { id = pshold.6 }
    }
    else_if = {
     limit = { pshold_near = yes }
     if = {
      limit = { solar_system = { any_system_planet = { pshold_strong = yes } } }
      solar_system = {
       ordered_system_planet = {
        limit = { pshold_strong = yes }
        order_by = trigger:planet_garrison_strength
        inverse = yes
        position = 0
        save_event_target_as = pshold_target
       }
      }
      if = {
       limit = { has_fleet_flag = pshold_sieging NOT = { has_fleet_flag = pshold_waiting } }
       event_target:pshold_target = {
        set_variable = { which = pshold_low value = trigger:planet_garrison_strength }
        solar_system = {
         every_system_planet = {
          limit = { has_planet_flag = pshold_pin@root pshold_colony = yes }
          set_variable = { which = pshold_compare value = prevprev.pshold_low }
          if = {
           limit = { check_variable = { which = pshold_compare value = trigger:planet_garrison_strength } }
           save_event_target_as = pshold_target
          }
          clear_variable = pshold_compare
         }
        }
        clear_variable = pshold_low
       }
      }
      fleet_event = { id = pshold.7 }
     }
     else = { fleet_event = { id = pshold.6 } }
    }
    else = {
     # Unsupported siege. Retain the destination even during a slow approach.
     if = {
      limit = {
       has_fleet_flag = pshold_sieging
       solar_system = { any_system_planet = { pshold_colony = yes has_planet_flag = pshold_pin@root } }
      }
      solar_system = {
       every_system_planet = {
        limit = { pshold_colony = yes has_planet_flag = pshold_pin@root }
        save_event_target_as = pshold_target
       }
      }
     }
     else = {
      solar_system = {
       random_system_planet = {
        limit = { pshold_colony = yes }
        save_event_target_as = pshold_target
       }
      }
     }
     fleet_event = { id = pshold.7 }
    }
   }
   else = {
    # Require a fresh route after combat. Never issue movement orders during combat.
    if = { limit = { has_fleet_flag = pshold_course } remove_fleet_flag = pshold_course }
   }
  }
  else_if = {
   limit = { has_fleet_flag = pshold_active }
   fleet_event = { id = pshold.4 }
  }
 }
}

# Synchronous cleanup shared by wait, retarget and final release. Never queue a timer here.
fleet_event = {
 id = pshold.3
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = { limit = { has_fleet_flag = pshold_active } set_event_locked = no }
  clear_fleet_actions = this
  remove_auto_move_target = yes
  if = { limit = { is_in_combat = no } clear_orders = yes }
  if = {
   limit = { exists = solar_system }
   solar_system = {
    every_system_planet = {
     limit = { OR = { has_planet_flag = pshold_pin@root has_planet_flag = pshold_goal@root } }
     remove_planet_flag = pshold_pin@root
     remove_planet_flag = pshold_goal@root
    }
   }
  }
  remove_fleet_flag = pshold_waiting
  remove_fleet_flag = pshold_sieging
  remove_fleet_flag = pshold_course
  remove_fleet_flag = pshold_active
 }
}

fleet_event = {
 id = pshold.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = pshold_active }
 immediate = {
  fleet_event = { id = pshold.3 }
  if = { limit = { exists = owner owner = { is_country_type = swarm } } set_fleet_stance = aggressive }
 }
}

# One lock, one mode. The center is a star, never an inhabited colony.
fleet_event = {
 id = pshold.6
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = {
    OR = {
     NOT = { has_fleet_flag = pshold_active }
     NOT = { has_fleet_flag = pshold_waiting }
     has_fleet_flag = pshold_sieging
     NOT = { has_fleet_flag = pshold_course }
    }
   }
   fleet_event = { id = pshold.3 }
   set_fleet_flag = pshold_waiting
   solar_system = { star = { save_event_target_as = pshold_sun } }
   if = {
    limit = { exists = event_target:pshold_sun }
    queue_actions = { move_to = event_target:pshold_sun }
   }
   fleet_event = { id = pshold.8 }
  }
 }
}

# Compare the pinned world's strength with the freshly sorted minimum.
# PREVPREV inside every_system_planet is the selected planet.
fleet_event = {
 id = pshold.7
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = {
    exists = event_target:pshold_target
    event_target:pshold_target = {
     pshold_colony = yes
     solar_system = { is_same_value = root.solar_system }
    }
   }
   if = {
    limit = {
     has_fleet_flag = pshold_active
     has_fleet_flag = pshold_sieging
     NOT = { has_fleet_flag = pshold_waiting }
     event_target:pshold_target = {
      has_planet_flag = pshold_pin@root
      OR = {
       root = { has_fleet_flag = pshold_course }
       AND = {
        has_orbital_bombardment = yes
        any_fleet_in_orbit = { is_same_value = root }
       }
      }
     }
    }
    # Renew only the pin. Never clear a working bombardment on a timer.
    event_target:pshold_target = {
     remove_planet_flag = pshold_pin@root
     set_timed_planet_flag = { flag = pshold_pin@root days = 90 }
    }
   }
   else = {
    fleet_event = { id = pshold.3 }
    set_fleet_flag = pshold_sieging
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:pshold_target orbit_planet = event_target:pshold_target }
    fleet_event = { id = pshold.8 }
   }
  }
  else = { fleet_event = { id = pshold.4 } }
 }
}

fleet_event = {
 id = pshold.8
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  set_fleet_stance = passive
  set_fleet_flag = pshold_active
  if = {
   limit = { has_fleet_flag = pshold_sieging }
   set_fleet_flag = pshold_course
  }
  else = { set_timed_fleet_flag = { flag = pshold_course days = 45 } }
  set_event_locked = yes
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
 '1'{Write-Host 'Installed. Transport range: 0-3 jumps. Supported siege cutoff: 200. Keep this BAT and PSH-010 backups.'}
 '4'{Write-Host 'Locks disabled. Load each affected save, advance 35 days, save, exit, then run 2.'}
 '2'{Write-Host 'Restore complete.'}
}
