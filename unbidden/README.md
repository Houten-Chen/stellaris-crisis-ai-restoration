# Part IV — The Unbidden, Aberrant and Vehement

**Two standalone patches for Stellaris 4.6.2 (9281) on Windows** · Experimental · Both change the checksum

| Symptom | Install | Scope |
| --- | --- | --- |
| A surviving portal stops supplying fleets or replacement constructors | [Extradimensional Supply 0.1.0](./ExtradimensionalSupply-0.1.0.bat) | Module 1 repairs the reinforcement chain for all three factions. |
| Fleets leave unfinished sieges or surviving constructors sit idle | [Extradimensional Fleet AI 0.1.2](./ExtradimensionalFleetAI-0.1.2.bat) | Module 2 changes military and construction orders for all three factions. |

Either module works alone. They can also be installed together in either order. [Part I](../legacy-crises-common/README.md) separately handles automatic starbase placement after conquest. Read [installation and removal](#installation-and-removal) before loading a campaign.

## Module 1 — Bug fixes

### 1. How the original supply cycle works

The three factions enter through separate portals. In `events/crisis_events_2.txt`, their arrival events flag each portal and schedule the first call to `crisis.1260`. That call starts a timer. It does not immediately create the first recurring wave.

| Faction | Country type | Portal flag | First scheduling call |
| --- | --- | --- | ---: |
| Unbidden | `extradimensional` | `unbidden_portal` | 350 days |
| Aberrant | `extradimensional_2` | `aberrant_portal` | 550 days |
| Vehement | `extradimensional_3` | `vehement_portal` | 550 days |

The vanilla timer counts Dimensional Anchors. An ordinary station starts as `starbase_exd_0`. Event `crisis.1300` checks the owner's station and anchor counts. When eligible, `crisis.1301` upgrades that station to `starbase_exd` and calls the separate anchor reinforcement event `crisis.1267`. Only the upgraded size counts toward the recurring wave timer.

| Anchors at scheduling | Days to next wave | Anchors at scheduling | Days to next wave |
| ---: | ---: | ---: | ---: |
| 0 | 1,500–1,700 | 6 | 400–600 |
| 1 | 1,300–1,500 | 7 | 300–400 |
| 2 | 1,100–1,300 | 8 | 250–300 |
| 3 | 900–1,100 | 9 | 200–250 |
| 4 | 600–800 | 10 or more | 150–200 |
| 5 | 400–600 | | |

Above 2,000 ships, the scheduler checks again in 600–800 days. A normal arrival runs `crisis.1265`, which starts the next cycle. The portal's survival, the number of anchors and the ship count therefore have distinct roles.

### 2. Where supply breaks

In an observed campaign, another empire took the portal system. The portal remained present, but new military waves and replacement constructors were absent for an extended period. After the remaining construction ships were lost, expansion by construction stopped.

**Protected portal lookup.** Vanilla can transfer a protected portal to a separate `portal_holder` country. The supply events look for the protected ship using a territorial condition such as `is_within_borders_of = root`. When the surrounding territory changes hands, the original faction can fail that test even though its portal survives. The same assumption affects scheduling, arrival, constructors and anchor reinforcements. A failed arrival can also lose the call that would schedule the next wave.

**Faction dispatch.** In the original `crisis.1265`, the first Unbidden creation call precedes the faction branches. The Aberrant and Vehement branches follow a difficulty check as `else_if` clauses. At high difficulty the extra-fleet branch can therefore bypass the intended faction branch. The three creation effects also expect different scopes in `common/scripted_effects/00_scripted_effects.txt`.

**Replacement constructors.** Vanilla requests construction ships from the wave scheduler and anchor events. Losing both routes leaves a faction without an independent way to request replacements. A surviving portal alone cannot move an absent construction ship.

### 3. Repair and existing saves

- The patch accepts a directly controlled portal or a protected portal carrying the requesting faction's flag. It uses the same lookup to choose the spawn location. A different faction's protected portal cannot substitute for a destroyed one.
- Each recurring arrival selects its faction before checking difficulty. The Unbidden creation effect runs from the portal fleet. Aberrant and Vehement use their own country effects. Difficulty 5 or higher adds a second fleet of the selected faction. The patch rechecks the 2,000-ship condition at arrival.
- A monthly check looks for a missing supply timer after the opening period. It schedules a provisional wave using the installed anchor table. A regular cycle that resumes first cancels the provisional recovery. Timed flags limit duplicate scheduling. Recovery does not grant an immediate catch-up wave or reconstruct the exact remaining time of a lost timer.
- Below three controlled constructors, the monthly check can request **two** replacements, with a 180-day cooldown. Two surviving ships can therefore become four. If the portal system is unsafe or outside faction control, the script prefers a safe controlled anchor. The portal remains the fallback. The military ship-count delay does not block this check.

This module does not direct constructor travel, modify siege orders, change anchor upgrade thresholds or recreate destroyed portals. An existing campaign with no timer markers may take up to a normal wave interval after discovery to show recovery. Unusually long modded intervals can outlast the recovery flags.

## Module 2 — AI fixes and optimization

### 1. Why local orders matter

Observed Unbidden fleets sometimes crossed an inhabited system without finishing its colonies. In another case, newly launched ships or transports drew an aggressive fleet out of orbit. The target could leave before interception, and the fleet kept turning between distant colonies. Passive stance alone also left the strategic AI free to reassign a fleet during bombardment.

Construction showed a separate problem. Replacing a destroyed ship restores capacity, but an idle constructor can still leave a viable frontier system empty. This module addresses both decisions without changing how many ships arrive.

### 2. Military fleets

Entry, battle, orbit and monthly events discover eligible mobile military fleets. A five-day check tracks local colonies whose owner and controller are hostile. Exile planets are excluded.

| Phase | Behavior |
| --- | --- |
| Approach | Temporarily increase jump windup while hostile colonies remain. Prefer an existing local assignment, then an unclaimed colony that is not being bombarded. |
| Orbit | Set passive stance and record the target for that fleet. Apply the order lock only after bombardment is detected and the fleet is out of combat. |
| Interruption | Release the order lock when bombardment stops. Retain a valid local assignment through a short interruption and reissue the approach when possible. |
| Colony lost | Release the affected fleet, clear its orders and queued actions, and restore aggressive stance. Preserve other fleets' target markers. Select another eligible colony if one remains. |
| System cleared | Remove the temporary jump delay and leave strategic movement to the original AI. |

The patch uses the game's Armageddon stance and applies no scripted damage. The approach uses a temporary delay, so an already committed jump may still complete. Very long approaches can outlast temporary target reservations.

### 3. Idle constructors

Each monthly check considers existing constructors under their faction's control. An idle ship can use its current system or search up to six steps away without bypasses. A destination must be unclaimed, free of colonies and colonization, clear of main stations and deep-space citadels, and adjacent to a system with a friendly station. Visible hostile fleets block the site.

A temporary reservation reduces competition between constructors. After the ship reaches a qualifying site, the script schedules construction for 90 days later. It checks the ship, its location and the site again before placing an ordinary station and invoking the vanilla anchor and visual events. A changed or unsafe site can cancel construction. This requires a constructor on site and is separate from automatic placement after a station kill.

### 4. Stale orbit recovery (0.1.2)

A save inspection found a mobile military fleet with an `orbit_planet` action referencing a planet that no longer existed. Its movement state was idle, its actual orbit was empty, and it no longer had the siege lock markers. The snapshot establishes a stale action; it does not establish which earlier event first left it behind. The previous cleanup routine (`roxsiege.14`) released locks and target markers without clearing queued actions.

The update makes assignment cleanup complete:

- `roxsiege.11/12` mark script-managed assignments, including the approach before a bombardment lock exists.
- `roxsiege.13` temporarily excludes the outgoing colony from selection while its destruction callback still exposes ownership. Only fleets assigned to that colony are released.
- `roxsiege.14` unlocks before clearing orders, queued actions and the automatic movement target; it removes this fleet's pin/focus markers and temporary jump delay. An active battle defers cleanup in five-day steps.
- A fleet-local cleanup guard prevents orbit callbacks from reacquiring an assignment during teardown. Discovery resumes after three days or through the existing five-day watch timer; it does not start another unconditional timer chain.
- The monthly global event first invokes fleet event `roxsiege.17`, which evaluates eligibility with the fleet as `ROOT` and schedules `roxsiege.16` for five days later. Evaluating the same ROOT-dependent predicate directly inside the global event's fleet iterator was incorrect: the iterator changes the current scope but does not rebind ROOT. Both checks require an idle, non-disabled, non-combat crisis military fleet, no eligible hostile colony in its system, no actual orbit around a local planet, and no active siege lock/passive marker. Recovery clears residual actions at most once per fleet. It does not change fleet stance or edit save files.

The old-save check is deliberately a heuristic: script predicates cannot inspect the deleted ID inside an arbitrary queued action. A healthy fleet idle under those same conditions can receive one harmless queue reset; a fleet the engine does not report as idle will not qualify. Existing damaged saves are therefore not guaranteed to recover automatically. Allow up to one monthly pulse plus five days to observe a qualifying fleet.

Regression checks execute the actual parsed event blocks in a small Python scope model: healthy bombardment and valid approaches remain intact; target loss clears orders; cleanup callbacks cannot reacquire a lock; combat defers cleanup; other fleets' markers survive; and legacy recovery rechecks eligibility and runs once. Installer and packaging checks verify repeat installation, restoration, upgrade backups and matching standalone/integrated/mod scripts. The initial 0.1.1 script-model tests did not cover the global-to-fleet scope transition and missed that defect. In-game tracing subsequently showed three idle fleets with deleted habitat-planet targets qualifying in fleet scope but never entering monthly recovery. After the 0.1.2 scope correction, the tester confirmed that the stuck-fleet recovery succeeded in the same existing save. This validates that case, not every possible historical stuck state.

## Installation and removal

Close Stellaris, keep a separate save and download the desired BAT using **Download raw file**. Place it beside `stellaris.exe` and choose **1**. Keep the BAT and its backups. Neither installer edits save files.

**Module 1** edits `events/crisis_events_2.txt` and adds dedicated supply scripts. It checks the target code blocks and anchor schedule without requiring a particular file hash, game version or line number. Missing or ambiguous required blocks stop installation before writes. Choose **2** to restore the backed-up files. Keep the `EDSUP-010-*` backups. If using Part I, install Part I first and remove Module 1 first. Both back up the entire event file, so restoring an older backup can overwrite later changes.

**Module 2 0.1.2** can be installed directly over 0.1.0, preserving the original `EDAI-010-*` backup namespace. Updating the mod likewise preserves existing event IDs and flags; do not disable it or release locks merely to update. **Module 2** writes only its own event, trigger, on-action and modifier files. It uses `EDAI-010-*` backups and requires no vanilla event edits. **Before removing it, choose 4** with the game closed. Load each affected campaign, advance at least 35 game days, save and exit. Then choose **2**. Removing the event scripts before releasing their locks can strand fleets. Keep an untouched save for rollback.

## Evidence and limits

A player observed sustained Unbidden bombardment after the order lock was introduced in an earlier implementation. This observation covers that siege behavior only. It does not establish recovery timing or independent results for the Aberrant and Vehement.

Installer tests covered each standalone BAT, repeat installation, restoration, lock-release mode, a missing code block, formatting changes and combined use with Part I. The generated recovery schedule matched all eleven vanilla anchor bands. Reverse-order removal restored the original files byte for byte. The two published modules have not been tested in a live campaign since separation.
