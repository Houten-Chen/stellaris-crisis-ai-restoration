# Part III — The Contingency

## Bug-fix addition: monthly hub recovery

The independent [Hub Recovery 0.1.1](ContingencyHubRecovery-0.1.1.bat) repairs abnormal initial hubs and recomputes the active-world counter. It is separate from fleet and army behavior, and is also included in the Bug Fixes 0.1.4 and integrated 0.1.8 releases. [Report and validation limits](HubRecovery.md). The latest correction waits for all four operational initial colonies before arming recovery, retains that readiness after later losses, and stops all hub scans after crisis/chain termination. Earlier live testing covered abnormal late-game hubs; staged activation testing of this correction is pending.

**Contingency Fleet Hold 0.1.4** · Standalone Windows patch for Stellaris 4.6.2 (9281) · Experimental · Changes the checksum

[Download the BAT](./ContingencyFleetHold-0.1.4.bat) · [Installation and removal](#installation-and-removal)

This chapter covers fleet priorities, transport coordination and army reinforcement scheduling for the Contingency. Military fleets stay until hostile colonies fall or come under friendly control. Surviving Sterilization Hubs keep scheduling transport reinforcements regardless of the number of robotic assault armies already in service. The patch works on its own.

## 1. How vanilla conquest works

The Contingency has two ways to clear a colony. In `common/scripted_effects/00_scripted_effects.txt`, `create_ai_fleet` assigns Armageddon bombardment. The stance in `common/bombardment_stances/00_bombardment_stances.txt` permits bombardment after the defenders die, during a ground battle and down to the last inhabitants.

A successful landing gives the Contingency another outcome. In `events/crisis_events_3.txt`, `crisis.2041` transfers control to the attacker. During the subsequent purge, `crisis.2044` checks for at most 100 remaining non-Custodian pops. It transfers ownership, creates three Custodian pop groups, removes the remaining non-Custodians and adds six robotic defense armies. It also increments the assimilated-worlds counter and checks for starbase construction.

These occupied worlds keep their original planet class. They serve as garrisoned territory. The four original Sterilization Hubs start the recurring reinforcement events. Ordinary conquered colonies never start those timers. The optional [shared starbase patch](../legacy-crises-common/README.md) adds monthly station recovery in eligible systems with fully converted colonies. This BAT leaves station rules alone.

## 2. Why fleets and armies can miss each other

Players have observed fleets passing through inhabited systems or returning repeatedly before bombardment finishes. When the fleet leaves, transports can lose the opportunity to land against weakened defenders. A count of armies across the galaxy says little about how many can reach that particular system.

The country definition in `common/country_types/00_country_types.txt` assigns the Contingency to `machine_military_minister_module`. The transport creation scripts set the owner, army type and spawn location. They provide no destination or landing order. The engine's exact target selection and landing criteria remain opaque.

The reinforcement script does expose a separate decision. Each hub starts with a transport fleet of 20 robotic assault armies. Before scheduling another wave, `crisis.2052` checks the country-wide count.

```text
count_owned_army = {
    limit = { army_type = robotic_army }
    count > 140
}
```

At 140 armies the check passes through to the next condition. At 141 it postpones scheduling for 300 days. Previously scheduled waves can still arrive, so the total can exceed 140. The six defense armies on a converted colony use a different army type and do not count.

Removing this delay is a balance choice. The vanilla threshold is explicit. There is no evidence that the developers intended it to compensate for interrupted bombardment.

## 3. What the patch changes

### Fleet orders

On system entry and after combat, a non-garrison mobile Contingency military fleet first checks for visible hostile space targets, then looks for colonies whose owner and controller are both hostile. Exile planets are excluded. A monthly sweep finds fleets already present in existing campaigns. Active fleets check conditions every three game days.

| Situation | Fleet behavior |
| --- | --- |
| Hostile space target present | Release a bombardment lock and resume aggressive space combat. Do not issue a new colony approach until those targets are gone. |
| Vanilla garrison fleet | Remain aggressive; never enter the siege lock or become a transport escort. |
| Eligible colony present and space clear | Keep the current target, prefer a colony already in orbit if available, otherwise choose a random eligible colony. |
| Approaching | Remain aggressive and unlocked so movement and space combat can proceed. Keep the pinned local target, with a bounded route lifetime and recovery when movement orders disappear. |
| In orbit / bombarding | Adopt passive stance in an actual eligible colony orbit. Apply the event lock only after bombardment is confirmed. Preserve the working orbit without clearing its orders. |
| Ground combat begins | Continue Armageddon bombardment. No transport-distance or garrison-strength check applies. |
| Space combat or temporary disablement | Defer movement orders. Reassess the route when able to move. |
| Colony destroyed or no longer hostile | Clear the old orders and select another eligible colony in the system. A successful Contingency landing ends targeting before the purge finishes. |
| No eligible colony remains | Remove the lock, clear the route and restore aggressive stance. |

The patch now supplements transport movement as described below; landing legality and favorable-odds assessment remain engine decisions. Bombardment can destroy a colony before an invasion succeeds. Several fleets may select the same world. A route flag alone no longer preserves a dropped movement order. The script checks for movement/orbit orders and expires its approach flag after 30 days, allowing the same local target to be approached again.

### Army reinforcement schedule

The installer removes the army-count branch from `crisis.2052` and promotes the existing bombardment check to the first condition. Each surviving eligible hub uses half the original army interval, including half the random delay. Each `crisis.2053` arrival still creates **two transport fleets of 20 robotic assault armies each**, immediately starts their transport coordination, and schedules the next cycle.

| Ghost Signal level | Delay per eligible hub in game days |
| --- | ---: |
| 5 | 350–450 |
| 4 | 500–600 |
| 3 | 650–750 |
| 2 | 800–900 |

A hub under bombardment at scheduling time checks again in 300 days. A wave already scheduled may still arrive during bombardment. Existing saves keep already scheduled arrival timers, including outstanding 300-day retries; subsequently scheduled waves use the halved interval. Installation does not issue a catch-up wave or restart missing timers.

**Trade-off.** If armies rarely land or suffer losses, transports can accumulate indefinitely and increase late-game simulation load. Fleet and constructor reinforcement schedules, damage, purge mechanics and all other crises remain unchanged.

### Transport coordination and garrisons (0.1.4)

Vanilla `create_ai_planet_defense` creates a defensive fleet with `settings = { garrison = yes }`. The documented `is_garrison` predicate identifies that role directly. The update excludes these fleets from both `ctgsiege_line` and `ctga_escort`; a dedicated maintenance event restores aggressive stance and removes any siege assignment inherited from an earlier version. The garrison's vanilla home-system assignment is retained.

The daily transport watch cancels remote merge orders and handles the first encounter with an eligible local enemy colony. At that first encounter it removes automatic following and clears other orders, while preserving an already queued landing order. It maintains aggressive stance outside active combat or disabled states. It no longer evaluates transport hazards or requests evasive/passive stance. This leaves landing legality and invasion odds to the engine; it does not issue forced landings.

Escort assignment runs monthly, only for idle transports. It prefers a local eligible field fleet, otherwise the nearest eligible system. Existing landing, follow, movement, orbit, return, repair, evasion, merge, bypass and jump orders block this monthly reassignment; a blank aggressive-stance order does not. If no escort exists, orders are left unchanged. Spawn, system-entry and after-battle callbacks start the daily watch without running a new escort search each day. Stationary core garrisons remain excluded.

The nearest-system search excludes bypasses and is bounded at 1,000 hyperlane steps. It chooses one eligible fleet when several share the nearest system. This is target selection, not a full safe-route planner: movement still uses engine pathfinding. The script does not force every invasion regardless of defender strength, teleport armies, or lock transport movement. Following is allowed beyond adjacent systems so army waves need not accumulate at cores waiting for a nearby field fleet.

Transport hazard assessment has been removed; the combat-fleet priority rule remains: field fleets clear all visible hostile fleet targets and starbases before starting or retaining a bombardment lock. A new hostile fleet can therefore interrupt a siege. This follows the requested space-combat-first behavior.

### Premature-lock correction (0.1.1)

The first version applied `set_event_locked = yes` in `ctgsiege.8` immediately after `queue_actions`, before confirming that the fleet had arrived. It also set a permanent `ctgsiege_course` flag. The retention branch accepted that flag as sufficient proof of an ongoing approach. These were errors in this project's AI patch, not evidence of a vanilla Contingency defect.

A save inspection found six affected military fleets with `ctgsiege_active`, `ctgsiege_course` and `event_locked=yes`. Their movement state was idle, their assigned colonies still existed, and none was actually in orbit around its assigned colony. Thus, a queued `orbit_planet` action did not establish that the approach was progressing.

The updated script separates assignment, movement and bombardment state:

- `ctgsiege.6` migrates old active assignments before the disabled-fleet check: it releases the premature lock, invalidates the old permanent route flag and restores aggressive stance. It also releases a current bombardment lock when bombardment ends or combat interrupts it.
- `ctgsiege.7` preserves an actual orbit, keeps a valid movement order for the same target, or clears the obsolete route and queues a fresh approach. New approaches have a timed 30-day course flag and remain unlocked.
- `ctgsiege.8` requires an actual local colony orbit. Its lock branch additionally requires confirmed bombardment of an eligible colony by the same fleet. Merely having an orbit action queued cannot pass this check.
- `ctgsiege.3` guards orbit callbacks before clearing an assignment. It cannot clear orders during a battle. The three-day watch continues through deferred cleanup, including when the last colony is lost during combat.
- Orbit entry and departure update state without adding a second recurring timer. Monthly discovery still enters a fleet event before evaluating predicates that use `ROOT`.

Existing event IDs remain available for saved timers. Already affected fleets recover through their next watch tick, normally within three game days; monthly discovery covers missing watch chains. No save-file edits, fleet IDs or planet IDs are embedded in the patch. Version 0.1.2 additionally halves only the army wave intervals and starts transport coordination on arrival. Direct BAT upgrades retain the original `CTGS-010-*` backup namespace.

## Installation and removal

1. Close Stellaris and keep a separate save. Use **Download raw file** on [ContingencyFleetHold-0.1.4.bat](./ContingencyFleetHold-0.1.4.bat). Put it beside `stellaris.exe` and choose **1**. Keep the BAT and all `CTGS-010-*` backup files.
2. To remove the patch, close the game and choose **4** first. This disables fleet holds only. Load each affected campaign you plan to continue, advance at least 35 game days, save and exit. Removing the scripts while fleets are locked can leave them stuck.
3. Choose **2** to restore the files. Armies already spawned remain in the save.

**Installer checks.** The BAT looks for one matching reinforcement block in `crisis.2052`, accepting the original count gate followed by the bombardment check or the already uncapped form. It tolerates whitespace and comments. A missing or ambiguous block stops installation before any writes. There is no game-version or file-hash gate. The BAT also checks the four supported army intervals and the army-creation/cycle block in `crisis.2053`. Original and already updated intervals are accepted, so reinstallation never halves them again. It installs dedicated `ctgsiege.txt` and `ctga.txt` files under `events`, `common/on_actions` and `common/scripted_triggers`. It does not edit save files.

**Optional combined use.** Legacy Crisis Starbases and this patch both back up the entire `events/crisis_events_3.txt` file. Install the shared patch first and this one last. Remove this patch first, then restore the shared patch. Restoring an older backup overwrites later edits to that file. Install the census patch last when combining it with this patch, and remove it first. The Prethoryn AI patch remains independent.

## Test coverage

Installer tests checked standalone and repeat installation, a missing target block, formatting changes, release mode, restoration of pre-existing files and a combined install with Legacy Crisis Starbases 0.1.2. Reverse-order removal restored the original files byte for byte. Script simulations covered 4,096 four-step target sequences plus a prolonged approach, orbit retention, combat interruption, target loss and release.

**Correction validation.** Fourteen regression checks execute the updated event blocks in a scope model. They cover entry without locking, arrival before bombardment, sustained bombardment even when a lock counts as disabled, migration of old stalled locks, long approaches, dropped orders, combat, target loss, preservation of other fleets' markers, orbit departure, disabled fleets, release mode and duplicate-timer prevention. The earlier tests treated a queued approach as a valid locked state and did not model the engine movement failure; their passing result did not rule out this bug.

The updated game files and enabled local AI mod were verified against the same candidate, and the subsequent game launch logged no `ctgsiege` errors. The latest combat-priority, garrison and transport revision was subsequently tested in a live campaign; the tester reported that it worked as intended. That observation covers the tested scenario, not every route, invasion or combination of mods. Script-model and installer checks do not reproduce engine pathfinding, actual landings or long-term army accumulation.

Additional parsed-event regression cases cover space targets blocking colony approaches, new hostile targets releasing a bombardment lock, and garrisons recovering aggressive stance while being excluded from siege locks. Packaging checks compare the standalone, integrated and Mod scripts and exercise upgrades, repeat installation, restoration and expected failure paths.


## Monthly assimilated-world census

The original `crisis.2044` completion event increments `assimilated_worlds`, while `crisis.2042` decrements it after a lost invasion. Repeated completion callbacks can inflate the count. [Crisis Colony Census 0.1.0](../legacy-crises-common/CrisisColonyCensus.md), included in **Bug Fixes 0.1.1**, replaces those deltas with a fresh monthly total of colonies owned and controlled by the Contingency, excluding its `pc_ai` core worlds. Merely occupied colonies do not qualify. The next monthly pulse corrects existing inflated values without editing the save.

This statistics patch is separate from Contingency Fleet Hold. It does not change population creation or decline. The census and current AI revision were confirmed in live play. Fleet Hold 0.1.4 additionally guards missing transport escort targets; the 0.1.2 combat, garrison and reinforcement behavior is retained.

## Military reinforcement count correction

The separate [military-only reinforcement patch](../legacy-crises-common/MilitaryReinforcements.md), included in Bug Fixes 0.1.3, filters `crisis.2050` by military class. The strictly-greater-than-2000 comparison, 300-day retry, bombardment pause and Ghost Signal delays are preserved. It does not accelerate combat-fleet waves. Fleet Hold 0.1.4 updates transport scheduling; its newest behavior has static regression coverage and awaits broader gameplay observation.
