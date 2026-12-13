@echo off
setlocal DisableDelayedExpansion
set "ROX_FILE=%~f0"
set "ROX_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:ROX_FILE);$p=$s.Substring($s.IndexOf('# ROX'+'-PS-BEGIN')); & ([scriptblock]::Create($p))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "ROX_RC=%errorlevel%"
if "%~1"=="" pause
exit /b %ROX_RC%
# ROX-PS-BEGIN
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetDirectoryName($env:ROX_FILE)
$mode=$env:ROX_MODE
Write-Host 'Roxelana 0.3.2 | Stellaris 4.6.2 | Local installation' -ForegroundColor Cyan
Write-Host $root
if (!$mode) {
 Write-Host 'Close Stellaris first. Changes checksum. Back up your save before playing.'
 Write-Host 'Before restore: run 4, load each affected save, advance one month, save and exit.'
 Write-Host '4 = Disable locks and release fleets on next load'
 Write-Host '1 = Install    2 = Restore    3 = Check only    Enter = Exit'
 $mode=Read-Host 'Choice'
 if (!$mode) {return}
}
if ($mode -notin @('1','2','3','4')) {throw 'Use 1, 2, 3 or 4.'}
if ($mode -ne '3' -and (Get-Process -Name stellaris -ErrorAction SilentlyContinue)) {throw 'Close Stellaris first.'}
$data=@'
{
 "original": "72b2ddb44f3b4d7a232cb0d761cf690bd5c1b1c287bb64e0003a8612fe0e3fff",
 "final": {
  "events/crisis_events_2.txt": "e0c591c898840bb9fc7fad7f800297a6df2dfd12fa0d2b5d5432583d26e5a267",
  "common/on_actions/rox_siege.txt": "37af2f87070a6dbcf2a0e108ff7c4af49ddf23fada3fae7a01015bbf23f76e88",
  "common/scripted_triggers/rox_siege.txt": "e930ae5cc6b6b88e99015cd6bdb36d8881fbb9f53fddd38f8fd59fcf79667d7b",
  "events/rox_siege.txt": "73e1c442e940ac453baed96efa06531ce06d67b6bdb9f83af29588bdbf3236b6",
  "common/scripted_effects/rox_supply.txt": "7afc59d7e8b59866cbc46564df829b686e7201944904e5d0e6a9f0317d8824c1",
  "common/static_modifiers/rox_local_siege.txt": "34c1dea84e6afa994785132d601f17e8ac0ae8c671329ceb871a320f310a31c0"
 },
 "edits": [
  [
   4192,
   4194,
   "                    rox_vacant = yes\n                    any_fleet_in_system = { exists = owner owner = { is_same_value = root } }\n"
  ],
  [
   4173,
   4186,
   "            event_target:starbase_system = {\n                random_ship_in_system = {\n                    limit = { is_ship_size = starbase_exd_0 owner = { is_same_value = root } }\n                    ship_event = { id = crisis.1300 }\n                    ship_event = { id = crisis.1310 }\n                }\n            }\n"
  ],
  [
   4151,
   4153,
   "                    rox_vacant = yes\n                    any_fleet_in_system = { exists = owner owner = { is_same_value = root } }\n"
  ],
  [
   2876,
   2890,
   "            rox_locate_gate = { FACTION = root.owner }\n"
  ],
  [
   2847,
   2864,
   "            rox_gate_alive = { FACTION = root.owner }\n"
  ],
  [
   2819,
   2823,
   "                        if = {\n                            limit = { exists = event_target:rox_anchor }\n                            set_location = { target = event_target:rox_anchor distance = 5 angle = random }\n                        }\n                        else = {\n                            set_location = { target = event_target:dimensional_portal distance = 5 angle = random }\n                        }\n"
  ],
  [
   2796,
   2800,
   "                        if = {\n                            limit = { exists = event_target:rox_anchor }\n                            set_location = { target = event_target:rox_anchor distance = 5 angle = random }\n                        }\n                        else = {\n                            set_location = { target = event_target:dimensional_portal distance = 5 angle = random }\n                        }\n"
  ],
  [
   2773,
   2777,
   "                        if = {\n                            limit = { exists = event_target:rox_anchor }\n                            set_location = { target = event_target:rox_anchor distance = 5 angle = random }\n                        }\n                        else = {\n                            set_location = { target = event_target:dimensional_portal distance = 5 angle = random }\n                        }\n"
  ],
  [
   2747,
   2760,
   "        rox_locate_gate = { FACTION = root }\n        set_timed_country_flag = { flag = rox_builder_delay days = 180 }\n        if = {\n            limit = {\n                event_target:dimensional_portal = {\n                    solar_system = {\n                        OR = {\n                            NOT = { exists = space_owner }\n                            AND = { exists = space_owner space_owner = { NOT = { is_same_value = root } } }\n                            NOT = { rox_safe = { FACTION = root } }\n                        }\n                    }\n                }\n            }\n            random_controlled_ship = {\n                limit = {\n                    is_ship_size = starbase_exd\n                    solar_system = { rox_safe = { FACTION = root } }\n                }\n                save_event_target_as = rox_anchor\n            }\n        }\n        log = \"ROX constructor pair [Root.GetName]\"\n"
  ],
  [
   2720,
   2737,
   "        rox_invader = yes\n        rox_gate_alive = { FACTION = root }\n        NOT = { has_country_flag = rox_builder_delay }\n"
  ],
  [
   2659,
   2707,
   "        rox_locate_gate = { FACTION = root }\n        save_event_target_as = rox_cycle\n        owner_species = { save_event_target_as = extradimensional_species }\n        if = {\n            limit = { num_ships <= 2000 exists = event_target:dimensional_portal }\n            if = {\n                limit = { is_country_type = extradimensional }\n                save_event_target_as = extradimensionals\n                event_target:dimensional_portal = { fleet = { fleet_event = { id = roxsiege.8 } } }\n            }\n            else_if = {\n                limit = { is_country_type = extradimensional_2 }\n                save_event_target_as = extradimensionals2\n                create_aberrant_fleet = yes\n                if = { limit = { is_difficulty >= 5 } create_aberrant_fleet = yes }\n            }\n            else_if = {\n                limit = { is_country_type = extradimensional_3 }\n                save_event_target_as = extradimensionals3\n                create_vehement_fleet = yes\n                if = { limit = { is_difficulty >= 5 } create_vehement_fleet = yes }\n            }\n            log = \"ROX reinforcement [Root.GetName]\"\n        }\n        country_event = { id = crisis.1260 }\n"
  ],
  [
   2638,
   2655,
   "        rox_invader = yes\n        rox_gate_alive = { FACTION = root }\n        OR = {\n            NOT = { has_country_flag = rox_supply }\n            exists = event_target:rox_cycle\n        }\n"
  ],
  [
   2517,
   2518,
   "        remove_country_flag = rox_recover\n        save_event_target_as = rox_cycle\n        if = { limit = { has_country_flag = rox_supply } remove_country_flag = rox_supply }\n        set_timed_country_flag = { flag = rox_supply days = 1760 }\n        log = \"ROX schedule [Root.GetName]\"\n"
  ],
  [
   2497,
   2512,
   "        rox_invader = yes\n        rox_gate_alive = { FACTION = root }\n        OR = {\n            NOT = { has_country_flag = rox_supply }\n            exists = event_target:rox_cycle\n        }\n"
  ],
  [
   1946,
   1946,
   "\t\t\t\t\t\t\t\tevent_target:extradimensional_trespassers = { set_timed_country_flag = { flag = rox_opening days = 565 } set_timed_country_flag = { flag = rox_supply days = 610 } save_event_target_as = rox_cycle  country_event = {\tid = crisis.1260 days = 550 } } # Spawn Cycle starts\n"
  ],
  [
   1348,
   1348,
   "\t\t\t\t\t\t\tevent_target:extradimensional_hunters = { set_timed_country_flag = { flag = rox_opening days = 565 } set_timed_country_flag = { flag = rox_supply days = 610 } save_event_target_as = rox_cycle  country_event = { id = crisis.1260 days = 550 } } # Spawn Cycle starts\n"
  ],
  [
   219,
   219,
   "\t\t\t\t\t\t\tevent_target:extradimensionals = { set_timed_country_flag = { flag = rox_opening days = 365 } set_timed_country_flag = { flag = rox_supply days = 410 } save_event_target_as = rox_cycle  country_event = { id = crisis.1260 days = 350 } } # Spawn Cycle starts\n"
  ]
 ],
 "extras": {
  "common/on_actions/rox_siege.txt": "on_fleet_exit_battle = { events = { roxsiege.1 } }\non_monthly_pulse = { events = { roxsiege.2 } }\non_planet_bombarded = { events = { roxsiege.4 } }\n\non_entering_system_fleet = { events = { roxsiege.3 } }\non_fleet_leave_orbit = { events = { roxsiege.1 } }\n\non_fleet_enter_orbit = { events = { roxsiege.12 } }\non_colony_destroyed = { events = { roxsiege.13 } }\n",
  "common/scripted_triggers/rox_siege.txt": "rox_invader = {\n    OR = {\n        is_country_type = extradimensional\n        is_country_type = extradimensional_2\n        is_country_type = extradimensional_3\n    }\n}\n# Planet scope, ROOT is always the candidate fleet in roxsiege.3.\nrox_colony = {\n    is_colony = yes\n    exists = owner\n    exists = controller\n    owner = { is_hostile = root.owner }\n    controller = { is_hostile = root.owner }\n    NOT = { has_planet_flag = exile_planet }\n}\n\n# A protected portal retains its original faction flag through ownership changes.\nrox_gate_ship = {\n    is_ship_size = dimensional_portal_ed\n    OR = {\n        AND = { $FACTION$ = { is_country_type = extradimensional } has_ship_flag = unbidden_portal }\n        AND = { $FACTION$ = { is_country_type = extradimensional_2 } has_ship_flag = aberrant_portal }\n        AND = { $FACTION$ = { is_country_type = extradimensional_3 } has_ship_flag = vehement_portal }\n    }\n}\nrox_gate_alive = {\n    OR = {\n        any_controlled_ship = { is_ship_size = dimensional_portal_ed }\n        any_country = {\n            is_country_type = portal_holder\n            any_controlled_ship = { rox_gate_ship = { FACTION = $FACTION$ } }\n        }\n    }\n}\nrox_safe = {\n    NOT = {\n        any_fleet_in_system = {\n            exists = owner\n            is_cloaked = no\n            owner = { is_hostile = $FACTION$ }\n        }\n    }\n}\nrox_vacant = {\n    NOR = {\n        exists = starbase\n        exists = space_owner\n        any_system_planet = { is_colony = yes }\n        any_system_planet = { is_under_colonization = yes }\n        has_star_flag = nomad_settling_in_progress\n    }\n}\nrox_site = {\n    rox_vacant = yes\n    rox_safe = { FACTION = root.owner }\n    any_neighbor_system = {\n        exists = starbase\n        exists = space_owner\n        space_owner = { is_same_value = root.owner }\n    }\n}\n\nrox_line_fleet = {\n    exists = owner\n    exists = controller\n    owner = { rox_invader = yes }\n    controller = { is_same_value = root.owner }\n    is_ship_class = shipclass_military\n    is_mobile = yes\n    exists = solar_system\n}\nrox_occupied_system = {\n    solar_system = { any_system_planet = { rox_colony = yes } }\n}\n\nrox_lock_enabled = { always = yes }\nrox_bombing_here = {\n    exists = solar_system\n    solar_system = {\n        any_system_planet = {\n            rox_colony = yes\n            has_orbital_bombardment = yes\n            any_fleet_in_orbit = { is_same_value = root }\n        }\n    }\n}\n",
  "events/rox_siege.txt": "namespace = roxsiege\n\n# Let combat, starbase removal and ownership changes finish first.\nfleet_event = {\n    id = roxsiege.1\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_military\n        is_mobile = yes\n        exists = solar_system\n    }\n    immediate = {\n        if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n        if = {\n            limit = { has_fleet_flag = rox_order_lock }\n            fleet_event = { id = roxsiege.15 days = 1 }\n        }\n        fleet_event = { id = roxsiege.3 days = 1 }\n    }\n}\n\n# Old saves and recovery after interrupted timers.\nevent = {\n    id = roxsiege.2\n    hide_window = yes\n    is_triggered_only = yes\n    immediate = {\n        every_country = {\n            limit = { rox_invader = yes }\n            country_event = { id = roxsiege.5 }\n            every_owned_fleet = {\n                limit = { is_ship_class = shipclass_constructor }\n                fleet_event = { id = roxsiege.6 }\n            }\n            every_owned_fleet = {\n                limit = {\n                    is_ship_class = shipclass_military\n                    is_mobile = yes\n                }\n                if = {\n                    limit = {\n                        OR = { has_fleet_flag = rox_order_lock has_fleet_flag = rox_passive }\n                        OR = { NOT = { has_fleet_flag = rox_watch } rox_lock_enabled = no }\n                    }\n                    fleet_event = { id = roxsiege.12 }\n                }\n                fleet_event = { id = roxsiege.3 }\n            }\n        }\n    }\n}\n\n\n# Entry, post-battle, orbit departure and monthly repair. Only one live timer per fleet.\nfleet_event = {\n    id = roxsiege.3\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_line_fleet = yes\n        NOT = { has_fleet_flag = rox_watch }\n        rox_occupied_system = yes\n    }\n    immediate = {\n        solar_system = { log = \"ROX hold [Root.GetName] in [This.GetName]\" }\n        fleet_event = { id = roxsiege.10 }\n    }\n}\n\n# All state used for movement expires even if the chain is interrupted.\nfleet_event = {\n    id = roxsiege.10\n    hide_window = yes\n    is_triggered_only = yes\n    immediate = {\n        fleet_event = { id = roxsiege.12 }\n        if = { limit = { has_fleet_flag = rox_watch } remove_fleet_flag = rox_watch }\n        if = {\n            limit = { rox_line_fleet = yes rox_occupied_system = yes }\n            set_timed_fleet_flag = { flag = rox_watch days = 12 }\n            fleet_event = { id = roxsiege.10 days = 5 }\n            if = {\n                limit = { NOT = { has_fleet_flag = rox_brake } }\n                set_timed_fleet_flag = { flag = rox_brake days = 20 }\n                every_controlled_ship = {\n                    if = { limit = { has_modifier = rox_local_charge } remove_modifier = rox_local_charge }\n                    add_modifier = { modifier = rox_local_charge days = 30 }\n                }\n            }\n            if = {\n                limit = {\n                    is_in_combat = no\n                    is_disabled = no\n                    NOT = {\n                        solar_system = {\n                            any_system_planet = {\n                                rox_colony = yes\n                                has_orbital_bombardment = yes\n                                any_fleet_in_orbit = { is_same_value = root }\n                            }\n                        }\n                    }\n                }\n                if = {\n                    limit = {\n                        OR = {\n                            NOT = { has_fleet_flag = rox_course }\n                            NOT = {\n                                solar_system = {\n                                    any_system_planet = {\n                                        rox_colony = yes\n                                        OR = { has_planet_flag = rox_focus@root has_planet_flag = rox_pin@root }\n                                    }\n                                }\n                            }\n                        }\n                    }\n                    fleet_event = { id = roxsiege.11 }\n                }\n            }\n        }\n        else = {\n            every_controlled_ship = {\n                limit = { has_modifier = rox_local_charge }\n                remove_modifier = rox_local_charge\n            }\n            if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n            if = { limit = { has_fleet_flag = rox_brake } remove_fleet_flag = rox_brake }\n            log = \"ROX release [Root.GetName]\"\n        }\n    }\n}\n\n# Recheck fleet location at every decision. Never orbit a stale target in another system.\nfleet_event = {\n    id = roxsiege.11\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { rox_line_fleet = yes is_in_combat = no rox_occupied_system = yes }\n    immediate = {\n        solar_system = {\n            if = {\n                limit = { root = { has_fleet_flag = rox_passive } any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root } }\n                random_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else_if = {\n                limit = { any_system_planet = { rox_colony = yes has_planet_flag = rox_focus@root } }\n                random_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_focus@root }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else_if = {\n                limit = {\n                    any_system_planet = {\n                        rox_colony = yes\n                        has_orbital_bombardment = no\n                        NOT = { has_planet_flag = rox_pending }\n                    }\n                }\n                random_system_planet = {\n                    limit = {\n                        rox_colony = yes\n                        has_orbital_bombardment = no\n                        NOT = { has_planet_flag = rox_pending }\n                    }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else = {\n                random_system_planet = {\n                    limit = { rox_colony = yes }\n                    save_event_target_as = rox_goal\n                }\n            }\n        }\n        if = {\n            limit = {\n                exists = event_target:rox_goal\n                event_target:rox_goal = {\n                    rox_colony = yes\n                    solar_system = { is_same_value = root.solar_system }\n                }\n            }\n            if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n            set_timed_fleet_flag = { flag = rox_course days = 30 }\n            event_target:rox_goal = {\n                if = {\n                    limit = { NOT = { has_planet_flag = rox_focus@root } }\n                    set_timed_planet_flag = { flag = rox_focus@root days = 180 }\n                    log = \"ROX dispatch [Root.GetName] -> [This.GetName]\"\n                }\n                if = {\n                    limit = { NOT = { has_planet_flag = rox_pending } }\n                    set_timed_planet_flag = { flag = rox_pending days = 90 }\n                }\n            }\n            if = {\n                limit = { has_fleet_flag = rox_order_lock }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n            }\n            clear_orders = yes\n            clear_fleet_actions = this\n            remove_auto_move_target = yes\n            set_fleet_bombardment_stance = armageddon\n            queue_actions = {\n                move_to = event_target:rox_goal\n                orbit_planet = event_target:rox_goal\n            }\n        }\n    }\n}\n\n# Independent evidence of actual damage. Never apply damage by script.\ncarrier_event = {\n    id = roxsiege.4\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        has_planet_flag = rox_pending\n        from = { rox_invader = yes }\n    }\n    immediate = {\n        remove_planet_flag = rox_pending\n        every_fleet_in_orbit = {\n            limit = { is_ship_class = shipclass_military exists = owner owner = { rox_invader = yes } }\n            fleet_event = { id = roxsiege.12 }\n        }\n        log = \"ROX damage [Root.GetName] by [From.GetName]\"\n    }\n}\n\ncountry_event = {\n    id = roxsiege.5\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_invader = yes\n        rox_gate_alive = { FACTION = root }\n        NOT = { has_country_flag = rox_opening }\n    }\n    immediate = {\n        if = {\n            limit = {\n                NOT = { has_country_flag = rox_builder_delay }\n                count_controlled_ship = { limit = { is_ship_size = construction_ship_ed } count < 3 }\n            }\n            country_event = { id = crisis.1266 }\n        }\n        if = {\n            limit = {\n                NOR = { has_country_flag = rox_supply has_country_flag = rox_recover }\n                num_ships <= 2000\n            }\n            set_timed_country_flag = { flag = rox_recover days = 1760 }\n            log = \"ROX provisional timer [Root.GetName]\"\n            # Delay table inserted from installed vanilla code.\n            %%TABLE%%\n        }\n    }\n}\ncountry_event = {\n    id = roxsiege.9\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        has_country_flag = rox_recover\n        NOT = { has_country_flag = rox_supply }\n        rox_gate_alive = { FACTION = root }\n    }\n    immediate = {\n        remove_country_flag = rox_recover\n        country_event = { id = crisis.1265 }\n    }\n}\nfleet_event = {\n    id = roxsiege.8\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { exists = event_target:extradimensionals }\n    immediate = {\n        create_unbidden_fleet = yes\n        if = { limit = { is_difficulty >= 5 } create_unbidden_fleet = yes }\n    }\n}\n# Only supplement idle builders. A destination is reserved per fleet, never per save ID.\nfleet_event = {\n    id = roxsiege.6\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_constructor\n        exists = controller\n        controller = { is_same_value = root.owner }\n        any_controlled_ship = { is_ship_size = construction_ship_ed }\n        is_in_combat = no\n        exists = solar_system\n        NOT = { has_fleet_flag = rox_building }\n    }\n    immediate = {\n        if = {\n            limit = {\n                solar_system = {\n                    rox_site = yes\n                    OR = { has_star_flag = rox_claim@root NOT = { has_star_flag = rox_reserved } }\n                }\n                OR = { is_fleet_idle = yes solar_system = { has_star_flag = rox_claim@root } }\n            }\n            solar_system = {\n                save_event_target_as = rox_worksite\n                set_timed_star_flag = { flag = rox_reserved days = 120 }\n            }\n            set_timed_fleet_flag = { flag = rox_building days = 120 }\n            fleet_event = { id = roxsiege.7 days = 90 }\n        }\n        else_if = {\n            limit = { is_fleet_idle = yes NOT = { has_fleet_flag = rox_travel } }\n            solar_system = {\n                closest_system = {\n                    limit = {\n                        rox_site = yes\n                        NOT = { has_star_flag = rox_reserved }\n                    }\n                    use_bypasses = no\n                    min_steps = 1\n                    max_steps = 6\n                    set_timed_star_flag = { flag = rox_reserved days = 360 }\n                    set_timed_star_flag = { flag = rox_claim@root days = 360 }\n                    save_event_target_as = rox_destination\n                    root = {\n                        set_timed_fleet_flag = { flag = rox_travel days = 360 }\n                        queue_actions = { move_to = event_target:rox_destination }\n                        log = \"ROX builder dispatched [Root.GetName]\"\n                    }\n                }\n            }\n        }\n    }\n}\nfleet_event = {\n    id = roxsiege.7\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_constructor\n        exists = controller\n        controller = { is_same_value = root.owner }\n        any_controlled_ship = { is_ship_size = construction_ship_ed }\n        is_in_combat = no\n        exists = solar_system\n        exists = event_target:rox_worksite\n        solar_system = { is_same_value = event_target:rox_worksite rox_site = yes }\n    }\n    immediate = {\n        solar_system = {\n            create_starbase = { size = starbase_exd_0 owner = root.owner }\n            random_ship_in_system = {\n                limit = { is_ship_size = starbase_exd_0 owner = { is_same_value = root.owner } }\n                ship_event = { id = crisis.1300 }\n                ship_event = { id = crisis.1310 }\n            }\n            log = \"ROX builder finished [This.GetName]\"\n        }\n        remove_fleet_flag = rox_travel\n    }\n}\n\n# In orbit only. Retain the assignment during a short combat interruption.\nfleet_event = {\n    id = roxsiege.12\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        OR = { has_fleet_flag = rox_order_lock has_fleet_flag = rox_passive rox_line_fleet = yes }\n    }\n    immediate = {\n        if = {\n            limit = { rox_lock_enabled = no }\n            if = {\n                limit = { OR = { has_fleet_flag = rox_order_lock has_fleet_flag = rox_passive } }\n                fleet_event = { id = roxsiege.14 }\n            }\n        }\n        else_if = {\n            limit = {\n                rox_line_fleet = yes\n                solar_system = {\n                    any_system_planet = {\n                        rox_colony = yes\n                        any_fleet_in_orbit = { is_same_value = root }\n                    }\n                }\n            }\n            solar_system = {\n                every_system_planet = {\n                    limit = {\n                        has_planet_flag = rox_pin@root\n                        NOT = { any_fleet_in_orbit = { is_same_value = root } }\n                    }\n                    remove_planet_flag = rox_pin@root\n                }\n                random_system_planet = {\n                    limit = { rox_colony = yes any_fleet_in_orbit = { is_same_value = root } }\n                    if = { limit = { has_planet_flag = rox_pin@root } remove_planet_flag = rox_pin@root }\n                    set_timed_planet_flag = { flag = rox_pin@root days = 45 }\n                    if = {\n                        limit = { root = { NOT = { has_fleet_flag = rox_passive } } }\n                        log = \"ROX passive [Root.GetName] -> [This.GetName]\"\n                    }\n                }\n            }\n            if = {\n                limit = { NOT = { has_fleet_flag = rox_passive } }\n                set_fleet_flag = rox_passive\n                set_fleet_stance = passive\n            }\n            # Never clear a working orbit. Lock only after bombardment starts.\n            if = {\n                limit = {\n                    rox_bombing_here = yes\n                    is_in_combat = no\n                    is_disabled = no\n                    NOT = { has_fleet_flag = rox_order_lock }\n                }\n                set_fleet_flag = rox_order_lock\n                set_event_locked = yes\n                log = \"ROX lock [Root.GetName]\"\n            }\n            else_if = {\n                limit = { has_fleet_flag = rox_order_lock rox_bombing_here = no }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n                log = \"ROX pause [Root.GetName]\"\n            }\n        }\n        else_if = {\n            limit = {\n                has_fleet_flag = rox_passive\n                rox_line_fleet = yes\n                solar_system = { any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root } }\n            }\n            solar_system = {\n                every_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    remove_planet_flag = rox_pin@root\n                    set_timed_planet_flag = { flag = rox_pin@root days = 45 }\n                }\n            }\n            if = {\n                limit = { has_fleet_flag = rox_order_lock }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n                if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n                log = \"ROX displaced [Root.GetName]\"\n            }\n        }\n        else_if = {\n            limit = { OR = { has_fleet_flag = rox_passive has_fleet_flag = rox_order_lock } }\n            fleet_event = { id = roxsiege.14 }\n        }\n    }\n}\n\n# Runs before the planet loses its owner. Other colonies' fleets stay passive.\ncarrier_event = {\n    id = roxsiege.13\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { carrier_is_type = planet exists = solar_system }\n    immediate = {\n        solar_system = {\n            every_fleet_in_system = {\n                limit = {\n                    has_fleet_flag = rox_passive\n                    root = { has_planet_flag = rox_pin@prev }\n                }\n                fleet_event = { id = roxsiege.14 }\n            }\n        }\n    }\n}\n\nfleet_event = {\n    id = roxsiege.14\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { OR = { has_fleet_flag = rox_passive has_fleet_flag = rox_order_lock } }\n    immediate = {\n        if = {\n            limit = { has_fleet_flag = rox_order_lock }\n            set_event_locked = no\n            remove_fleet_flag = rox_order_lock\n            log = \"ROX unlock [Root.GetName]\"\n        }\n        if = { limit = { has_fleet_flag = rox_passive } remove_fleet_flag = rox_passive }\n        if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n        if = {\n            limit = { exists = solar_system }\n            solar_system = {\n                every_system_planet = {\n                    limit = { has_planet_flag = rox_pin@root }\n                    remove_planet_flag = rox_pin@root\n                }\n            }\n        }\n        if = {\n            limit = { exists = owner owner = { rox_invader = yes } is_ship_class = shipclass_military }\n            set_fleet_stance = aggressive\n            log = \"ROX aggressive [Root.GetName]\"\n        }\n    }\n}\n\n# Re-enter only the same pinned local orbit, without waiting for a monthly AI decision.\nfleet_event = {\n    id = roxsiege.15\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { has_fleet_flag = rox_order_lock }\n    immediate = {\n        fleet_event = { id = roxsiege.12 }\n        if = {\n            limit = {\n                rox_lock_enabled = yes\n                rox_line_fleet = yes\n                has_fleet_flag = rox_passive\n                is_in_combat = no\n                is_disabled = no\n                solar_system = {\n                    any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    NOT = { any_system_planet = { rox_colony = yes any_fleet_in_orbit = { is_same_value = root } } }\n                }\n            }\n            fleet_event = { id = roxsiege.11 }\n        }\n    }\n}\n",
  "common/scripted_effects/rox_supply.txt": "\nrox_locate_gate = {\n    if = {\n        limit = { any_controlled_ship = { is_ship_size = dimensional_portal_ed } }\n        random_controlled_ship = {\n            limit = { is_ship_size = dimensional_portal_ed }\n            save_event_target_as = dimensional_portal\n        }\n    }\n    else = {\n        random_country = {\n            limit = {\n                is_country_type = portal_holder\n                any_controlled_ship = { rox_gate_ship = { FACTION = $FACTION$ } }\n            }\n            random_controlled_ship = {\n                limit = { rox_gate_ship = { FACTION = $FACTION$ } }\n                save_event_target_as = dimensional_portal\n            }\n        }\n    }\n}\n",
  "common/static_modifiers/rox_local_siege.txt": "# Temporary charge delay, not a permanent fleet lock.\nrox_local_charge = { ship_windup_mult = 100 }\n"
 },
 "previous": {
  "events/crisis_events_2.txt": "e0c591c898840bb9fc7fad7f800297a6df2dfd12fa0d2b5d5432583d26e5a267",
  "common/on_actions/rox_siege.txt": "37af2f87070a6dbcf2a0e108ff7c4af49ddf23fada3fae7a01015bbf23f76e88",
  "common/scripted_triggers/rox_siege.txt": "d2eb28369b8d9d3947abf8a46d99eaaf17aac61c0172144ee357a08cf65f6256",
  "events/rox_siege.txt": "7ef1fb6d12592448421f6c6aec5b31e60f690c224601897b9b84b3b4e9d60809",
  "common/scripted_effects/rox_supply.txt": "7afc59d7e8b59866cbc46564df829b686e7201944904e5d0e6a9f0317d8824c1",
  "common/static_modifiers/rox_local_siege.txt": "34c1dea84e6afa994785132d601f17e8ac0ae8c671329ceb871a320f310a31c0"
 },
 "releaseHash": "6ada3a09435b1a6f877465b4d82f1bb38e2a956e7e6d3e41d59134a94ead7c03"
}
'@
$d=ConvertFrom-Json -InputObject $data
$unlockMode=($mode -eq '4')
$trKey='common/scripted_triggers/rox_siege.txt'
$normalTrigger=$d.final.$trKey
if ($unlockMode) {
 $mode='1'
 $d.extras.$trKey=$d.extras.$trKey.Replace('rox_lock_enabled = { always = yes }','rox_lock_enabled = { always = no }')
 $d.final.$trKey=$d.releaseHash
}
$utf=New-Object System.Text.UTF8Encoding($false)
function Digest([byte[]]$b) {
 $h=[Security.Cryptography.SHA256]::Create()
 try {return [BitConverter]::ToString($h.ComputeHash($b)).Replace('-','').ToLowerInvariant()} finally {$h.Dispose()}
}
function Fingerprint([string]$path) {
 if (![IO.File]::Exists($path)) {return 'absent'}
 return Digest ([IO.File]::ReadAllBytes($path))
}
$main='events/crisis_events_2.txt'
$orig=Join-Path $root $main
$bak=Join-Path $root 'Roxelana-4.6.2.original.bak'
$hash=Fingerprint $orig
$backupHash=Fingerprint $bak
if ($backupHash -notin @('absent',$d.original)) {throw 'Unexpected backup. No files changed.'}
if ($hash -notin @($d.original,$d.final.$main)) {throw 'Wrong directory or unsupported/modified crisis_events_2.txt. No files changed.'}
if ($hash -eq $d.final.$main -and $backupHash -ne $d.original) {throw 'Missing original backup.'}
$source=$orig
if ($hash -ne $d.original) {$source=$bak}
$body=[IO.File]::ReadAllText($source,$utf)
$lf=[string][char]10
$rows=$body.Split([char]10)
$table=($rows[2526..2624] -join $lf)+$lf
$table=([regex]'else_if').Replace($table,'if',1).Replace('crisis.1265','roxsiege.9')
$list=New-Object 'System.Collections.Generic.List[string]'
$list.AddRange([string[]]$rows)
foreach ($edit in $d.edits) {
 $a=[int]$edit[0];$b=[int]$edit[1]
 $list.RemoveRange(($a-1),($b-$a+1))
 $list.Insert(($a-1),([string]$edit[2]).TrimEnd([char]10))
}
$contents=@{}
$contents[$main]=$utf.GetBytes(($list -join $lf))
$keys=@($main)
foreach ($item in $d.extras.PSObject.Properties) {
 $keys+=$item.Name
 $contents[$item.Name]=$utf.GetBytes($item.Value.Replace('%%TABLE%%',$table))
}
$before=@{}
$originalBytes=@{}
foreach ($k in $keys) {
 $path=Join-Path $root $k
 if (![IO.Directory]::Exists([IO.Path]::GetDirectoryName($path))) {throw "Missing game folder: $k"}
 if ((Digest $contents[$k]) -ne $d.final.$k) {throw "Self-check failed: $k"}
 $state=Fingerprint $path
 if ($k -ne $main -and $state -notin @('absent',$d.final.$k,$d.previous.$k) -and !($k -eq $trKey -and $state -in @($normalTrigger,$d.releaseHash))) {throw "Conflict: $k. No files changed."}
 $before[$k]=$state
 if ($state -ne "absent") {$originalBytes[$k]=[IO.File]::ReadAllBytes($path)}
 Write-Host "$k : $state"
}
if ($mode -eq '2' -and $before[$trKey] -eq $normalTrigger) {throw 'First use 4, advance one month in each affected save and save before restoring.'}
if ($mode -eq '3') {Write-Host 'Check OK. Nothing written.';return}
if ($mode -eq '1' -and $backupHash -eq 'absent') {
 [IO.File]::Copy($orig,$bak,$false)
 if ((Fingerprint $bak) -ne $d.original) {throw 'Backup verification failed.'}
}
function Publish([string]$path,[byte[]]$bytes,[string]$previous) {
 $tmp=$path+'.rox-'+[guid]::NewGuid().ToString('N')+'.tmp'
 try {
  [IO.File]::WriteAllBytes($tmp,$bytes)
  if ((Fingerprint $tmp) -ne (Digest $bytes)) {throw "Staging failed: $path"}
  if ((Fingerprint $path) -ne $previous) {throw "File changed during operation: $path"}
  if ($previous -eq 'absent') {[IO.File]::Move($tmp,$path)}
  else {[IO.File]::Replace($tmp,$path,[NullString]::Value)}
 } finally {if ([IO.File]::Exists($tmp)) {[IO.File]::Delete($tmp)}}
}
$done=@()
try {
 foreach ($k in $keys) {
  $path=Join-Path $root $k
  if ($mode -eq '1') {
   $want=$d.final.$k
   if ($before[$k] -eq $want) {continue}
   Publish $path $contents[$k] $before[$k]
  } elseif ($k -eq $main) {
   $want=$d.original
   if ($before[$k] -eq $want) {continue}
   Publish $path ([IO.File]::ReadAllBytes($bak)) $before[$k]
  } else {
   $want='absent'
   if ($before[$k] -eq $want) {continue}
   if ((Fingerprint $path) -ne $before[$k]) {throw "Changed: $path"}
   [IO.File]::Delete($path)
  }
  $done+=$k
  if ((Fingerprint $path) -ne $want) {throw "Verification failed: $path"}
 }
} catch {
 $problem=$_.Exception.Message
 foreach ($k in $done) {
  $path=Join-Path $root $k
  $now=Fingerprint $path
  if ($before[$k] -eq 'absent') {
   if ($now -eq $d.final.$k) {[IO.File]::Delete($path)}
  } elseif ($before[$k] -eq $d.original) {Publish $path ([IO.File]::ReadAllBytes($bak)) $now}
  else {Publish $path $originalBytes[$k] $now}
 }
 throw "Operation failed. Rollback attempted. $problem"
}
if ($unlockMode) {Write-Host 'Release mode. Load affected saves, advance one month, save, exit, then run 2.'}
elseif ($mode -eq '1') {Write-Host 'Installed and verified. Keep the BAT and backup for restore.' -ForegroundColor Green}
else {Write-Host 'Restored. Original backup retained.' -ForegroundColor Green}
