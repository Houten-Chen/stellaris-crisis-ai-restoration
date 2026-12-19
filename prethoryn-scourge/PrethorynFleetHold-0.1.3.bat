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

Write-Host 'Prethoryn Fleet Hold 0.1.3 | Windows 4.6.2'
Write-Host 'Close Stellaris. Keep a separate save. This changes the checksum.'
Write-Host '1 Install all   2 Restore files   3 Check only   4 Release fleet locks   Enter Quit'
Write-Host 'Before restore: run 4, load each affected campaign, advance 35 days, save and exit.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3','4'){return}
$enc=[Text.Encoding]::GetEncoding(28591)
$plan=[ordered]@{}
$targets=@(
'events/pshold.txt','common/on_actions/pshold.txt','common/scripted_triggers/pshold.txt','events/psarmy.txt','common/on_actions/psarmy.txt','common/scripted_triggers/psarmy.txt','events/crisis_events_1.txt'
)
function Get-ScarBackup($rel){Join-Path $root ('PSH-010-'+$rel.Replace('/','-')+'.bak')}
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
$files=[ordered]@{
 'events/pshold.txt'=@'
namespace = pshold

# Discovery only. The recurring timer belongs exclusively to pshold.2.
fleet_event = {
 id = pshold.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = pshold_watch }
  NOT = { has_fleet_flag = pshold_cleanup }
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
  remove_fleet_flag = pshold_watch
  # Undo legacy premature locks before testing is_disabled.
  fleet_event = { id = pshold.12 }
  if = {
   limit = {
    OR = {
     has_fleet_flag = pshold_active
     AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes }
    }
   }
   set_timed_fleet_flag = { flag = pshold_watch days = 8 }
   fleet_event = { id = pshold.2 days = 3 }
   if = {
    limit = { is_in_combat = yes }
    # Keep the assignment, but never clear orders during combat.
    remove_fleet_flag = pshold_course
   }
   else_if = {
    limit = { NOT = { AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes } } }
    fleet_event = { id = pshold.4 }
   }
   else_if = {
    limit = { pshold_space_targets = yes }
    # Hand space combat back to the engine before any colony approach.
    if = { limit = { has_fleet_flag = pshold_active } fleet_event = { id = pshold.3 } }
    set_fleet_stance = aggressive
   }
   else_if = {
    limit = {
     NOT = { has_fleet_flag = pshold_cleanup }
     OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
    }
    fleet_event = { id = pshold.13 }
   }
  }
 }
}

# Guard callbacks before removing a route; never interfere with a live battle.
fleet_event = {
 id = pshold.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no }
 immediate = {
  set_timed_fleet_flag = { flag = pshold_cleanup days = 2 }
  if = { limit = { has_fleet_flag = pshold_active } set_event_locked = no }
  remove_fleet_flag = pshold_wait_lock
  remove_fleet_flag = pshold_bombard_lock
  remove_fleet_flag = pshold_passive
  remove_fleet_flag = pshold_course
  remove_fleet_flag = pshold_active
  remove_fleet_flag = pshold_waiting
  remove_fleet_flag = pshold_sieging
  remove_fleet_flag = pshold_managed
  clear_orders = yes
  clear_fleet_actions = this
  remove_auto_move_target = yes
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
  if = { limit = { exists = owner owner = { is_country_type = swarm } } set_fleet_stance = aggressive }
 }
}

fleet_event = {
 id = pshold.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = pshold_active }
 immediate = { fleet_event = { id = pshold.3 } }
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

# Migrate existing assignments and release an orbit lock when bombardment ends.
# No orders are cleared here, including during a combat interruption.
fleet_event = {
 id = pshold.12
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = { has_fleet_flag = pshold_active NOT = { has_fleet_flag = pshold_managed } }
   set_event_locked = no
   set_fleet_flag = pshold_managed
   remove_fleet_flag = pshold_course
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = pshold_bombard_lock
    OR = { pshold_enabled = no pshold_line = no pshold_bombing = no pshold_space_targets = yes is_in_combat = yes }
   }
   set_event_locked = no
   remove_fleet_flag = pshold_bombard_lock
   remove_fleet_flag = pshold_course
  }
  if = {
   limit = {
    has_fleet_flag = pshold_passive
    OR = { pshold_enabled = no pshold_line = no AND = { pshold_orbit = no pshold_wait_here = no } pshold_space_targets = yes is_in_combat = yes }
   }
   remove_fleet_flag = pshold_passive
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = pshold_wait_lock
    OR = {
     pshold_enabled = no pshold_line = no pshold_wait_here = no
     pshold_wait_allowed = no pshold_space_targets = yes is_in_combat = yes
    }
   }
   set_event_locked = no
   remove_fleet_flag = pshold_wait_lock
   remove_fleet_flag = pshold_course
   remove_fleet_flag = pshold_passive
   set_fleet_stance = aggressive
  }

 }
}

fleet_event = {
 id = pshold.7
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no pshold_line = yes pshold_space_targets = no }
 immediate = {
  if = { limit = { has_fleet_flag = pshold_waiting } fleet_event = { id = pshold.3 } }
  if = {
   limit = {
    exists = event_target:pshold_target
    event_target:pshold_target = {
     pshold_colony = yes
     solar_system = { is_same_value = root.solar_system }
    }
   }
   if = {
    limit = { event_target:pshold_target = { any_fleet_in_orbit = { is_same_value = root } } }
    # Retain a real orbit intact; changing stance does not clear its actions.
    set_fleet_flag = pshold_sieging
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    remove_fleet_flag = pshold_course
    solar_system = {
     every_system_planet = {
      limit = { has_planet_flag = pshold_pin@root NOT = { is_same_value = event_target:pshold_target } }
      remove_planet_flag = pshold_pin@root
     }
    }
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    fleet_event = { id = pshold.8 }
   }
   else_if = {
    limit = {
     has_fleet_flag = pshold_managed
     has_fleet_flag = pshold_course
     event_target:pshold_target = { has_planet_flag = pshold_pin@root }
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A route flag alone is not proof that its movement order still exists.
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
   }
   else = {
    fleet_event = { id = pshold.3 }
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
    set_fleet_flag = pshold_sieging
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_timed_fleet_flag = { flag = pshold_course days = 30 }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:pshold_target orbit_planet = event_target:pshold_target }
   }
  }
  else = { fleet_event = { id = pshold.4 } }
 }
}

# A queued orbit does not qualify. Apply the lock only to actual bombardment.
fleet_event = {
 id = pshold.8
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pshold_enabled = yes
  pshold_line = yes
  pshold_space_targets = no
  pshold_orbit = yes
  is_in_combat = no
  OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
 }
 immediate = {
  if = {
   limit = { NOT = { has_fleet_flag = pshold_passive } }
   set_fleet_stance = passive
   set_fleet_flag = pshold_passive
  }
  if = {
   limit = { pshold_bombing = yes NOT = { has_fleet_flag = pshold_bombard_lock } }
   set_fleet_flag = pshold_bombard_lock
   set_event_locked = yes
  }
 }
}

# Orbit hooks update state without starting another recurring timer.
fleet_event = {
 id = pshold.9
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = pshold_cleanup }
  OR = { has_fleet_flag = pshold_active AND = { pshold_enabled = yes pshold_line = yes } }
 }
 immediate = {
  fleet_event = { id = pshold.12 }
  fleet_event = { id = pshold.1 }
  fleet_event = { id = pshold.13 }
 }
}





fleet_event = {
 id = pshold.13
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pshold_enabled = yes pshold_line = yes pshold_local = yes
  pshold_space_targets = no is_in_combat = no
  NOT = { has_fleet_flag = pshold_cleanup }
  OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
 }
 immediate = {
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
}
fleet_event = {
 id = pshold.6
 hide_window = yes
 is_triggered_only = yes
 trigger = { pshold_line = yes pshold_space_targets = no is_in_combat = no }
 immediate = {
  if = { limit = { has_fleet_flag = pshold_sieging } fleet_event = { id = pshold.3 } }
  solar_system = { star = { save_event_target_as = pshold_sun } }
  if = {
   limit = { exists = event_target:pshold_sun }
   if = {
    limit = { pshold_wait_here = yes }
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_fleet_flag = pshold_waiting
    remove_fleet_flag = pshold_course
    set_fleet_flag = pshold_passive
    set_fleet_stance = passive
    set_fleet_flag = pshold_wait_lock
    set_event_locked = yes
   }
   else_if = {
    limit = {
     has_fleet_flag = pshold_waiting has_fleet_flag = pshold_managed has_fleet_flag = pshold_course
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A long flight keeps its working route; waiting never locks a moving fleet.
   }
   else = {
    fleet_event = { id = pshold.3 }
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_fleet_flag = pshold_waiting
    set_timed_fleet_flag = { flag = pshold_course days = 30 }
    queue_actions = { move_to = event_target:pshold_sun orbit_planet = event_target:pshold_sun }
   }
  }
  else = { fleet_event = { id = pshold.4 } }
 }
}
'@
 'common/on_actions/pshold.txt'=@'
on_entering_system_fleet = { events = { pshold.1 } }
on_fleet_exit_battle = { events = { pshold.1 } }
on_monthly_pulse = { events = { pshold.5 } }
on_fleet_enter_orbit = { events = { pshold.9 } }
on_fleet_leave_orbit = { events = { pshold.9 } }
'@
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

# Actual local orbit and bombardment, never just a queued action or a route flag.
pshold_orbit = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   pshold_colony = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
pshold_bombing = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   pshold_colony = yes
   has_orbital_bombardment = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}

# Fleet scope. Every visible hostile space fleet counts, including transports.
pshold_space_targets = {
 exists = solar_system
 solar_system = {
  OR = {
   any_fleet_in_system = { exists = owner is_cloaked = no owner = { is_hostile = root.owner } }
   any_starbase_in_system = { exists = owner owner = { is_hostile = root.owner } }
  }
 }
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
     is_same_value = root.solar_system
     distance = {
      source = root.solar_system
      use_bypasses = no
      min_jumps = 1
      max_jumps = 3
     }
    }
   }
  }
 }
}

pshold_wait_here = {
 exists = solar_system
 solar_system = { star = { any_fleet_in_orbit = { is_same_value = root } } }
}
pshold_wait_allowed = {
 pshold_local = yes
 OR = {
  solar_system = { any_system_planet = { pshold_colony = yes has_ground_combat = yes } }
  AND = { pshold_near = yes solar_system = { NOT = { any_system_planet = { pshold_strong = yes } } } }
 }
}
'@
 'events/psarmy.txt'=@'
namespace = psarmy

event = {
 id = psarmy.1
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = swarm }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_transport }
    fleet_event = { id = psarmy.2 }
   }
  }
 }
}
fleet_event = {
 id = psarmy.2
 hide_window = yes
 is_triggered_only = yes
 trigger = { psarmy_transport = yes NOT = { has_fleet_flag = psarmy_watch } }
 immediate = { fleet_event = { id = psarmy.3 } }
}
fleet_event = {
 id = psarmy.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { psarmy_transport = yes }
 immediate = {
  remove_fleet_flag = psarmy_watch
  set_timed_fleet_flag = { flag = psarmy_watch days = 3 }
  # Never clear a live battle or try to teleport transports out of it.
  if = {
   limit = { is_in_combat = no is_disabled = no }
   # The engine may issue a fresh interstellar merge after our previous tick.
   # Stance changes and removal of auto-movement do not cancel that order.
   if = {
    limit = { has_fleet_order = merge_fleet_order }
    clear_orders = yes
    clear_fleet_actions = this
    remove_auto_move_target = yes
    remove_fleet_flag = psarmy_following
    remove_fleet_flag = psarmy_landing
    remove_fleet_flag = psarmy_danger
   }
   if = {
    limit = { solar_system = { psarmy_clear_system = no } }
    if = {
     limit = { NOT = { has_fleet_flag = psarmy_danger } NOT = { has_fleet_order = evade_hostiles_order } }
     remove_auto_move_target = yes
     clear_orders = yes
     clear_fleet_actions = this
    }
    set_fleet_flag = psarmy_danger
    set_fleet_stance = evasive
    remove_fleet_flag = psarmy_following
    remove_fleet_flag = psarmy_landing
   }
   else_if = {
    limit = { solar_system = { any_system_planet = { psarmy_colony = yes } } }
    remove_fleet_flag = psarmy_danger
    # Native aggressive transport stance selects legal, favorable invasions.
    # Preserve an already issued landing order; do not restart it every day.
    if = {
     limit = { NOT = { has_fleet_flag = psarmy_landing } }
     remove_auto_move_target = yes
     if = {
      limit = { NOT = { has_fleet_order = land_armies_order } }
      clear_orders = yes
      clear_fleet_actions = this
     }
     set_fleet_flag = psarmy_landing
    }
    set_fleet_stance = aggressive
    remove_fleet_flag = psarmy_following
   }
   else = {
    remove_fleet_flag = psarmy_danger
    remove_fleet_flag = psarmy_landing
    # Keep the chosen field fleet until it disappears or ceases to qualify.
    if = {
     limit = {
      NOT = {
       exists = event_target:psarmy_guard
       event_target:psarmy_guard? = {
        psarmy_escort = yes
       }
      }
     }
    solar_system = {
     if = {
      limit = { any_fleet_in_system = { psarmy_escort = yes } }
      random_fleet_in_system = {
       limit = { psarmy_escort = yes }
       save_event_target_as = psarmy_guard
      }
     }
     else = {
      closest_system = {
       min_steps = 1
       max_steps = 1000
       use_bypasses = no
       limit = { any_fleet_in_system = { psarmy_escort = yes } }
       random_fleet_in_system = {
        limit = { psarmy_escort = yes }
        save_event_target_as = psarmy_guard
       }
      }
     }
    }
    }
    if = {
     limit = {
      exists = event_target:psarmy_guard
      event_target:psarmy_guard? = {
       psarmy_escort = yes
      }
     }
     set_fleet_stance = evasive
     if = {
      limit = { NOT = { has_fleet_flag = psarmy_following } }
      clear_orders = yes
      clear_fleet_actions = this
     }
     auto_follow_fleet = { target = event_target:psarmy_guard attack_fleet = no }
     set_fleet_flag = psarmy_following
    }
    else = {
     # No reachable field fleet exists: wait until a field fleet is available.
     remove_auto_move_target = yes
     clear_orders = yes
     clear_fleet_actions = this
     set_fleet_stance = passive
     remove_fleet_flag = psarmy_following
    }
   }
  }
  fleet_event = { id = psarmy.3 days = 1 }
 }
}
'@
 'common/on_actions/psarmy.txt'=@'
on_monthly_pulse = { events = { psarmy.1 } }
on_entering_system_fleet = { events = { psarmy.2 } }
on_fleet_exit_battle = { events = { psarmy.2 } }
'@
 'common/scripted_triggers/psarmy.txt'=@'
psarmy_transport = {
 exists = owner
 exists = controller
 owner = { is_country_type = swarm }
 controller = { is_same_value = root.owner }
 is_ship_class = shipclass_transport
 exists = solar_system
}
# ROOT remains the transport fleet. Do not send it through hostile stations.
psarmy_clear_system = {
 NOT = {
  any_fleet_in_system = {
   is_ship_class = shipclass_military
   exists = owner
   is_cloaked = no
   owner = { is_hostile = root.owner }
  }
 }
 NOT = { any_starbase_in_system = { exists = owner owner = { is_hostile = root.owner } } }
}
psarmy_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = { is_hostile = root.owner NOT = { is_country_type = primitive } }
 controller = { is_hostile = root.owner }
 NOT = { has_planet_flag = exile_planet }
}
psarmy_escort = {
 is_ship_class = shipclass_military
 is_mobile = yes
 exists = owner
 owner = { is_same_value = root.owner }
 exists = controller
 controller = { is_same_value = root.owner }
 exists = solar_system
}
'@
}
foreach($key in $files.Keys){$plan[$key]=$files[$key]+[Environment]::NewLine}

function Edit-ReleaseBlock($text,$id,$replacement,$removeCounter,$amount,$anchor){
 $nl=if($text.Contains("`r`n")){"`r`n"}else{"`n"}
 $mask=[regex]::Replace($text,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $pat='(?m)^\s*(?:country_|carrier_|system_)?event\s*=\s*\{\s*id\s*=\s*'+[regex]::Escape($id)+'\b\s+(?:hide_window|title)\s*='
 $hits=[regex]::Matches($mask,$pat)
 if($hits.Count -ne 1){throw "Expected one $id definition."}
 $a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
 while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
 if($depth){throw "Unbalanced $id definition."}
 $event=$text.Substring($a,$b-$a);$em=$mask.Substring($a,$b-$a)
 if($anchor -and $em -notmatch $anchor){throw "Missing required code block in $id."}
 if($removeCounter){
  $p='\s*every_country\s*=\s*\{\s*limit\s*=\s*\{\s*has_event_chain\s*=\s*"?ai_crisis_chain"?\s*\}\s*add_event_chain_counter\s*=\s*\{\s*event_chain\s*=\s*"?ai_crisis_chain"?\s*counter\s*=\s*"?assimilated_worlds"?\s*amount\s*=\s*'+$amount+'\s*\}\s*\}'
  $matches=[regex]::Matches($em,$p)
  if($matches.Count -eq 0){if($em -match 'assimilated_worlds'){throw "Unrecognized counter block in $id."};return $text}
  if($matches.Count -ne 1){throw "Ambiguous counter block in $id."}
  $h=$matches[0];$replacement=$event.Remove($h.Index,$h.Length).Insert($h.Index,"`n`t`t# Assimilated worlds are recomputed by the monthly ctcensus event.`n")
 }
 $replacement=[regex]::Replace([string]$replacement,"\r?\n",$nl)
 return $text.Remove($a,$b-$a).Insert($a,[string]$replacement)
}
function Read-ReleaseSource($rel){
 if($plan.Contains($rel)){return $plan[$rel]}
 return $enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
}

$psReplacement=@'
event = {
	id = crisis.240
	hide_window = yes

	is_triggered_only = yes

	trigger = {
		any_country = {
			has_global_flag = ongoing_prethoryn_invasion
			is_country_type = swarm
		}
	}

	immediate = {
		random_country = {
			limit = { is_country_type = swarm }
			save_event_target_as = prethoryn
			owner_species = { save_event_target_as = prethoryn_species }
			random_owned_planet = {
				limit = { is_planet_class = pc_infested }
				create_fleet = {
					name = "NAME_Prethoryn_Armies"
					effect = {
						set_owner = event_target:prethoryn
						while = {
							count = 20
							create_army_transport = {
								ship_name = "NAME_Prethoryn_Transport"
								graphical_culture = "swarm_01"
								army_name = "NAME_Prethoryn_Invaders"
								army_type = "swarm_army"
								species = event_target:prethoryn_species
							}
						}
						set_location = {
							target = PREV
							distance = 10
							angle = random
						}
						fleet_event = { id = psarmy.2 }
					}
				}
			}
		}
	}
}
'@

$rel='events/crisis_events_1.txt'
$source=Read-ReleaseSource $rel
$plan[$rel]=Edit-ReleaseBlock $source 'crisis.240' $psReplacement $false 0 'create_army_transport\s*=\s*\{'
 foreach($rel in $targets){
  if(!$plan.Contains($rel) -or !$plan[$rel]){throw "Missing output: $rel"}
 }
 if($mode -eq '3'){Write-Host 'Required blocks matched. No files written.';return}
}elseif($mode -eq '4'){
 $switches=@{'pshold'='pshold_enabled'}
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
}else{Write-Host 'Required blocks installed. Keep the BAT and PSH-010 backups.'}
