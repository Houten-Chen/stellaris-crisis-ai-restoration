# Part II — The Prethoryn Scourge

**Stellaris 4.6.2 (9281) · Two independent experimental patches · Windows**

[Module 2 — Fleet Hold](#module-2--ai-fixes-and-optimization) · [Download Fleet Hold](./PrethorynFleetHold-0.1.2.bat) · [Release locks before removal](#install-or-remove-fleet-hold)

[Download Prethoryn Colonies](./PrethorynColonies-0.1.0.bat) · [Colony patch installation](#installation-and-removal) · [Experimental evidence](#2-where-the-purge-path-fails)

**Module 1 scope.** Prethoryn Colonies installs directly on vanilla Stellaris and fixes only the purge conversion defects in Module 1. No other BAT is required. It runs the existing construction check after the colony is valid and keeps the installed construction rules. It includes neither Part I's starbase fixes nor any reinforcement or fleet AI changes. See the [project-wide patch policy](../README.md#standalone-patch-policy).

A Prethoryn army can win an invasion, purge the last inhabitants and leave behind a planet labelled *Infested World* that has no colony to open or bombard. The distinction matters for the rest of the invasion. The Scourge needs an owned planet to qualify for regular fleet reinforcements, even though the fleets themselves appear at starbases.

This part follows the invasion from the capture of a colony to the arrival of the next brood.

1. **Colony conversion and reinforcement logic.** Restore the colony after a purge and explain how the original reinforcement events use the resulting territory.
2. **AI fixes and optimization.** Hold military fleets in contested systems and choose between waiting and bombardment based on garrison strength and nearby transports.

[Part I](../legacy-crises-common/README.md) covers automatic starbase construction. Its monthly recovery check needs a surviving colony. It cannot recover a world that has already lost its colony record.

## Module 1 — Colony conversion and reinforcement logic

### 1. What the vanilla events appear to intend

Two routes lead to an Infested World. They begin with different ownership conditions, but both lead to `crisis.215` in `events/crisis_events_1.txt`.

| Route | Starting state | Vanilla sequence on an ordinary planet |
| --- | --- | --- |
| Colonization by an infestor | The Scourge already owns the new colony. | `on_colonized` calls `crisis.203`. It removes the population, changes the planet class to `pc_infested`, resets the planet and calls `crisis.215`. |
| Invasion and purge | The former empire still owns the colony. The Scourge controls it. | `crisis.201` assigns control. `crisis.300` starts the purge on occupation. `on_pop_purged` calls `crisis.202`, which changes the class, assigns ownership and calls `crisis.215`. |

The first route explicitly removes the population. This is strong evidence that an Infested World can function as a colony with zero pops. A successful conversion should leave a real colony owned and controlled by the Scourge. Its planet and colony records should refer to one another, and the country should list the colony among its possessions. Population size alone cannot establish whether conversion succeeded.

The colony interface and bombardment behavior provide two useful checks. In play, a world that lost its colony could still show the infested surface, but its colony controls disappeared. An unowned world could no longer be selected for orbital bombardment, and AI fleets did not stop to bombard it.

The reverse transition is intentional. At **100 devastation**, `crisis.200` sets `previously_infested`, destroys the colony, changes the planet to `pc_barren` or `pc_barren_cold`, and calls `crisis.216`. A repair must leave that transition intact. Ring worlds and habitats also retain their separate destruction branches.

### 2. Where the purge path fails

The investigation compared infestor colonization with an army takeover of a populated natural world. The latter was followed through occupation, purge, class change, assignment and subsequent save snapshots. Event traces recorded which country each scope referred to, whether a colony existed and whether the population was zero. Save inspection then checked the links among the planet, colony and country records.

The experiments below used instrumented scripts. They describe separate runs with different interventions. Counts from different runs should not be pooled as independent trials or read as a single campaign's progression.

#### 2.1 The event checks one country and saves another

The relevant lines in `crisis.202` are shown below, with unrelated branches omitted.

```text
trigger = {
    pop_amount <= 100
    exists = controller
    controller = { is_country_type = "swarm" }
}

immediate = {
    from = { save_event_target_as = swarm }
    if = {
        limit = { is_artificial = no }
        change_pc = pc_infested
        set_owner = event_target:swarm
        carrier_event = { id = crisis.215 }
    }
}
```

The trigger identifies the invader through `controller`. The effect saves `FROM` under the name `swarm`. In all seven ordinary purge completions in the reference run, `FROM` was the former owner while the controller was the Scourge. The name of a saved target does not change which country it identifies.

The Contingency provides a useful comparison. In `events/crisis_events_3.txt`, `crisis.2044` saves the controller and uses `set_owner = controller`. The Scourge needs to capture that identity **before** changing the planet class, because the transition can clear the controller.

#### 2.2 A restored banner can conceal a lost colony

**Experiment A — Change the global planet-class rule.** The initial hypothesis was that entering the infested class was enough to destroy a colony. The experiment altered the global class-change rule while retaining the original purge path. The colony controls still disappeared after the purge. The rule change alone did not resolve the problem.

**Experiment B — Save the controller and assign ownership immediately.** The banner returned, but some conquered worlds still differed from colonies founded by infestors. The trace below shows why an immediate check could give a misleading result.

| Point in the same conversion | Planet class | Colony | Owner | Controller |
| --- | --- | --- | --- | --- |
| Before the class change | Original | Present | Former empire | Scourge |
| After the class change and destruction callback | Infested | Absent | None | None |
| Immediately after assigning the saved controller | Infested | Present | Scourge | Scourge |

A later save from the immediate-assignment experiment contained **40 owned Infested Worlds but only 32 matching colony records**. Eight planets still held a colony reference that did not resolve to an entry in the colony database. All eight had changed owners. The Situation Log nevertheless displayed 40.

This discrepancy was possible because `crisis.225` calls `recount_prethoryn_infested_worlds` monthly. Its filter in `common/scripted_effects/prethoryn_fleet_effects.txt` checks only the following properties.

```text
is_planet_class = pc_infested
exists = owner
owner = { is_country_type = swarm }
```

The counter can therefore agree with the map while an owned colony is missing. The same evidence does not establish how the engine treats every stale reference in `num_owned_planets`.

**Experiment C — Separate the class change and ownership assignment.** The next builds saved the controller, changed the class and waited three game days before assigning the colony. Two end-of-run saves contained 35 and 46 Infested Worlds respectively. All 35 and all 46 had matching colony records. This corrected the missing links in the observed conversions. It still left a separate route by which a planet could fail to become infested at all.

The traces show the order of visible callbacks. They do not identify the internal engine operation that invalidated each missing record. The final run below used the original `should_colony_be_destroyed_on_pc_change` rule in `common/game_rules/00_rules.txt`.

#### 2.3 The last purge can bypass the conversion event

**Experiment D — Follow the final population removal.** A test of the delayed path exposed a blind spot. A world that never became infested would be absent from every audit restricted to `pc_infested`. Recording both colony destruction and purge callbacks on the same planet exposed the missing transition.

The threshold `pop_amount <= 100` includes zero. The other two conditions still require a surviving Scourge controller. In the direct-to-zero case, the callbacks arrived in this order.

| Callback | Colony | Owner | Controller |
| --- | --- | --- | --- |
| `on_colony_destroyed` | Already absent | Former empire | Scourge |
| `on_pop_purged` | Absent | None | None |

By the time `crisis.202` evaluates its trigger, the country it needs has disappeared from the planet scope. Raising the population threshold cannot recover that identity. The earlier callback still has it.

The vanilla comment above `on_colony_destroyed` in `common/on_actions/00_on_actions.txt` explicitly places it before the owner and controller are cleared. Capturing the invader there and requiring a purge confirmation recovered one direct-to-zero case in each of two instrumented runs. No change to the purge rate was necessary.

#### 2.4 Combined experiment with the original global rule

**Experiment E — Test both paths together.** The final run restored the original global rule and retained the controller correction, three-day delay and direct-to-zero fallback. Seven ordinary conversions and one direct-to-zero recovery reached the delayed assignment step. In the seven ordinary cases, the recorded remaining population was between 1 and 100 when `crisis.202` began.

| Days after the class change | Worlds checked | Colony present | Scourge owner |
| --- | ---: | ---: | ---: |
| 3 | 8 | 8 | 8 |
| 7 | 8 | 8 | 8 |
| 31 | 8 | 8 | 8 |
| 61 | 8 | 8 | 8 |
| 121 | 8 | 8 | 8 |

These are repeated observations of the same eight worlds. For the direct-to-zero case, the class change occurred one day after colony loss.

Six later save snapshots each contained 50 Infested Worlds. In every snapshot, all 50 planets pointed to a colony whose carrier pointed back to that planet. The Scourge owned and controlled the planets and listed their colonies in both `owned_planets` and `controlled_colonies`. The Situation Log also reported 50.

The last snapshot contained three previously infested worlds that had become barren or cold barren, with neither owner nor colony. This check matters because an indiscriminate recovery event could undo legitimate bombardment. The experiment establishes colony persistence and successful cleansing in the observed cases. It does not require identical population counts or designations across the two founding routes.

### 3. Repair implemented in the patch

#### 3.1 Ordinary purge completion

1. Save the verified Scourge controller before changing the planet class. Preserve the original handling of artificial worlds.
2. Change the ordinary planet to `pc_infested`. Defer ownership assignment for three game days so the old colony can finish clearing.
3. Confirm that the saved country still exists and is the Scourge, the world is still infested, no colonization is underway and no other country has taken ownership or control. Assign the saved owner only if the planet remains unowned.
4. Confirm a valid Scourge colony before calling `crisis.215` and the installed construction logic. With the shared patch installed first, this is the [Part I colony check](../legacy-crises-common/README.md#33-recovery-in-systems-with-crisis-colonies). If the colony is already valid, keep it. Do not create an additional colony or add a placeholder pop.

Three days is the interval used in the successful test. The script does not assume that the engine always requires exactly three days.

#### 3.2 Direct-to-zero recovery

At `on_colony_destroyed`, briefly save the invading country only when an ordinary, non-infested world reaches zero pops under Scourge control while a different empire still owns it. Record a separate confirmation if `on_pop_purged` follows for that same planet within the short window.

On the next day, require both records. The saved invader must still be the Scourge. The planet must remain colonizable, empty, unowned and uncontrolled, with no colony or colonization in progress. If any check fails, discard the pending recovery. Otherwise change the class and use the same three-day ownership step. In this path the delay runs from the class change, one day after the initial loss.

This confines recovery to a witnessed purge. Abandonment alone cannot authorize it. Bombardment of an existing Infested World cannot authorize it either. An old save containing an ownerless infested planet supplies too little evidence to reconstruct its former invader safely.

#### 3.3 Keep construction coupled to successful conversion

The installer reads the construction block already present in `crisis.202`. On an ordinary conversion it defers that block until the new colony is valid. The original artificial-world branches retain their existing construction handling. A standalone installation uses the vanilla construction conditions. With Part I installed first, the completion event instead calls the shared construction check. Part I also provides the monthly recovery pass.

| Patch event | Function |
| --- | --- |
| `pscolony.1` | Save the occupying country at colony loss and mark the candidate for three days. |
| `pscolony.2` | Confirm a zero-pop purge on the marked planet. |
| `pscolony.3` | Recheck the candidate the next day. Clear the temporary evidence whether conversion proceeds or is skipped. |
| `pscolony.4` | Finish either conversion three days after the class change. Run the recount and station logic only for a valid owned colony. |

### 4. How vanilla reinforcements work after recovery

Restoring the colony returns the world to the Scourge's pool of owned planets. Restoring the starbase supplies a possible assembly point. These two roles explain why a Scourge with several surviving stations can still stop receiving regular broods after losing its last colony.

#### 4.1 Military fleets

Every two years, `on_bi_yearly_pulse` calls `crisis.206`. The territorial requirements are explicit.

```text
is_country_type = swarm
num_owned_planets > 0
any_system_within_border = { exists = starbase }
```

One owned planet and one system with a starbase inside the borders satisfy this part of the test. They can be in different systems. The event also checks total ship count. It must be below 750 at difficulty 3 or lower, or below 2,000 above difficulty 3. These are entry thresholds for a reinforcement cycle.

When eligible, `crisis.207` selects a random qualifying starbase for each call to `swarm_brood`. The bonuses accumulate.

| Condition | Broods added per eligible cycle |
| --- | ---: |
| Base allocation | 2 |
| Difficulty at least 3 | +1 |
| Difficulty at least 5 | +1 |
| `galaxy_percentage > 0.20` | +1 |
| `galaxy_percentage > 0.40` | +1 |

An eligible cycle therefore produces **two to six broods**. Restoring the first colony can reopen the entire cycle. Each additional colony does not automatically add a brood. The Situation Log counter never enters this calculation.

#### 4.2 Armies, infestors and constructors

| Event | Timing and conditions | Result and location |
| --- | --- | --- |
| `crisis.240` | Yearly during the invasion, with fewer than 140 armies | Creates a fleet of 20 army transports at a random owned Infested World. Without such a world, the location selection has no candidate. |
| `crisis.204` | Yearly with fewer than four controlled infestors | Creates five infestors near a controlled ship in a system. No owned planet is required by the trigger. |
| `crisis.205` | Yearly with more than ten ships and fewer than four controlled constructors | Creates three constructors near a randomly selected controlled ship. The trigger has no colony requirement. |
| `crisis.207` | During an eligible two-year cycle, with fewer than three infestors or fewer than five constructors | Each shortage independently grants one ship of that type at a random owned planet free from orbital bombardment, if one is available. |

A Scourge without colonies can therefore still receive civilian ships through the annual events while losing both regular brood production and the landing-army assembly point. The annual defeat check in `crisis.208` separately requires fewer than 20 ships and no planet owned or controlled by the Scourge. Occupation can keep the crisis alive before it qualifies for regular fleet production.

Module 1 preserves the original timing, thresholds and force sizes. The relevant scripts are `common/on_actions/00_on_actions.txt`, `events/crisis_events_1.txt` and `common/scripted_effects/prethoryn_fleet_effects.txt`.

### Installation and removal

1. Close Stellaris and keep a separate save. This Windows BAT edits game scripts and changes the checksum. It does not edit save files.
2. For Module 1 alone, use only the BAT below. **Optional combined use.** If you also want Part I, install Legacy Crisis Starbases 0.1.2 before Prethoryn Colonies. Both installers edit `crisis.202` in `events/crisis_events_1.txt`.
3. Open [PrethorynColonies-0.1.0.bat](./PrethorynColonies-0.1.0.bat), choose **Download raw file**, place it beside `stellaris.exe` and select **1**. Keep the BAT and its `PSC-010-*.bak` and `.bak.added` files.
4. To uninstall, close the game and select **2**. Restore patches in reverse installation order. Before changing or removing Part I, restore this patch first. Restoring overwrites later edits to the same files.

The patch applies to future purges in existing saves. Let pending conversions finish before removing it. It does not scan old orphaned planets or change the global game rules. The installer edits `events/crisis_events_1.txt` and supplies `events/psc_colonies.txt` and `common/on_actions/psc_colonies.txt`. It does not add diagnostic logging.

#### Installer checks and test coverage

The BAT matches the top-level `crisis.202` carrier event, its immediate block, the saved invader, the natural-world class change, the assignment and recount, and the installed construction block. It also recognizes the patched sequence on repeat installation. A missing or ambiguous required match stops installation before backups or edits. No game-version, whole-file hash or process check is used.

Installation tests on script copies covered standalone use, integration with Part I, repeat installation, unrelated formatting changes and byte-for-byte restoration. Missing and duplicate event definitions, a missing assignment and an altered construction target stopped installation without writing files. Section 2 reports the instrumented gameplay experiments. The packaged BAT was tested at the installer and generated-script level.

## Module 2 — AI fixes and optimization

**Prethoryn Fleet Hold 0.1.2 · Experimental · No in-game validation**

[Download the standalone BAT](./PrethorynFleetHold-0.1.2.bat) · [Install or remove Fleet Hold](#install-or-remove-fleet-hold)

A Scourge fleet can clear the main station before the army arrives. Leaving immediately can expose the transports. Continuing Armageddon bombardment can kill the last inhabitants before a landing. Fleet Hold weakens strong garrisons before waiting for nearby armies. Without transport support, it continues the siege.

**Scope.** This BAT works independently of Part I and Module 1. It changes local orders for mobile Scourge military fleets only. It does not issue orders to transports, change reinforcements, repair colonies or build starbases.

### 1. What the vanilla scripts control

In `common/defines/00_defines.txt`, `SWARM_FULLY_CONQUER_SYSTEM = 1000` rewards finishing a partially conquered system. The vanilla comment specifically mentions systems with multiple colonies where the main station has fallen. A scoring bonus alone does not require a fleet to stay. The separate `SWARM_INVASION_PLANNING_DEPTH = 5` controls the invasion search horizon. Both values remain unchanged.

In `common/scripted_effects/prethoryn_fleet_effects.txt`, the vanguard and brood creation effects assign aggressive fleet stance and Armageddon bombardment. The vanilla stance in `common/bombardment_stances/00_bombardment_stances.txt` allows bombardment to continue after the defenders die and during ground combat. It permits the loss of the last pops. Fleet Hold changes when a fleet moves into orbit. It preserves the damage and population rules.

### 2. Target priority and the three-jump decision

A target must be a colony with an owner and controller. The patch skips pre-FTL owners of type `primitive`, exile planets and colonies already owned or controlled by the Scourge in question. Natural worlds, habitats and inhabited ring segments all qualify. Once an invading army takes control, the fleet can move on without waiting for the purge to finish.

| Local situation | Intended order |
| --- | --- |
| No eligible colony remains | Release the fleet, restore aggressive stance and return control to the AI. |
| Ground combat is underway on an eligible colony | Hold near the system star even if the transports have already landed. |
| No transport is within three jumps | Keep the current eligible target until it falls. Pick a random eligible colony only when a new target is needed. |
| A transport is within three jumps and any eligible garrison exceeds 200 | Bombard the weakest garrison strictly above 200. |
| A transport is within three jumps and all eligible garrisons are at or below 200 | Stop bombardment and wait near the star. |

Read the table from top to bottom. Ground combat takes precedence over target selection. The script reads `planet_garrison_strength`, which includes offensive and defensive armies on the colony owned by its current controller. The cutoff is a fixed policy. It does not measure the attacking army's strength.

With a transport in range, if the garrisons are **180, 240 and 600**, start at 240. Once it falls to 200, switch to 600. If the 600 garrison instead drops to 220 while the first target is still at 240, switch to 220. Equal minima keep the current eligible target. The fleet waits for nearby transports only after every eligible garrison is at or below 200.

Without nearby transports, the fleet ignores garrison strength during both travel and bombardment. For example, if support leaves while the fleet is approaching the 240 target, it stays on course even if that garrison falls to 180. This prevents repeated detours in slow systems such as those around neutron stars. Siege routes no longer expire after 45 days. A combat interruption or a disabled fleet can still force a fresh approach. When support returns, the next check resumes ranking. A ground battle counts as troops already on site even after the transports disappear.

The transport check asks whether **any** mobile `shipclass_transport` fleet controlled by the Scourge is within range. This answers the nearest-distance question without sorting fleets. The same system counts as zero. The remaining range uses the vanilla distance syntax illustrated by `events/an4_events.txt`.

```text
distance = {
    source = event_target:pshold_here
    use_bypasses = no
    min_jumps = 1
    max_jumps = 3
}
```

The three-jump radius is a coordination rule introduced by this patch. It excludes shortcuts such as wormholes and gateways. The waiting point is the system star, which may be offset from the geometric center in multiple-star systems.

### 3. Reassessment and limitations

Entry and post-battle events start a local check. A monthly pulse discovers existing fleets and recovers interrupted checks. Every three game days, active fleets reassess the system, including while approaching a planet or bombarding it. The cutoff can be crossed between checks, so a garrison may fall below 200 before the fleet reacts. Space combat and disabled fleets defer new movement orders.

Waiting and bombardment share **one fleet order lock**. When the destination or mode changes, the script releases its lock, clears the old route and target marker, assigns the new destination, then sets passive stance and locks again in the same event chain. A continuing bombardment keeps its orbit. When the last target disappears or release mode is enabled, the script clears both modes, releases the lock and restores aggressive stance for Scourge fleets.

**Limitations.** A nearby transport may be heading elsewhere or unable to reach the system. It can keep the fleet waiting indefinitely once garrisons are weak enough. Ground combat on one eligible world pauses bombardment across the system. If the engine silently drops a siege order without a combat or disabled state, the persistent route marker may delay recovery. Several fleets can converge on the same target.

**Test scope.** Script-level simulations covered 4,096 four-step sequences and additional checks for the exact cutoff, ties, loss of a target, unsupported travel, transport arrival and departure, orbit retention and release during combat. Installer tests covered standalone installation, upgrade, repeat installation, release mode and file restoration. The simulations model script conditions and actions. They cannot establish how the game engine executes the orders or evaluates the ranking in play.

### Install or remove Fleet Hold

To upgrade from 0.1.0 or 0.1.1, close the game and select **1** in the new BAT. Keep the original `PSH-010-*` backups. The new version uses the same files and can release existing holds.

1. Close Stellaris and keep a separate save. Download [PrethorynFleetHold-0.1.2.bat](./PrethorynFleetHold-0.1.2.bat) using **Download raw file**. Place it beside `stellaris.exe` and select **1**. Keep the BAT and its `PSH-010-*` backups.
2. **Before removing the patch**, close Stellaris and select **4** to disable the hold logic. Load each affected campaign you intend to continue, advance at least 35 game days, save and exit. This gives pending events and the monthly pulse time to release the locks.
3. Select **2** to restore the files. Loading a save with active locks after removing the event scripts can leave fleets locked. Keep an untouched save from before installation.

The BAT writes three dedicated files named `pshold.txt` under `events`, `common/on_actions` and `common/scripted_triggers`. It changes the checksum and does not edit save files or replace vanilla scripts. No installation order is required relative to the other two project patches.
