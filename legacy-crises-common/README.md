# Part I — Automatic starbase construction after conquest

**Stellaris 4.6.2 (9281) · Experimental patch 0.1.2 · Windows**

[Download the standalone BAT](./LegacyCrisisStarbases-0.1.2.bat) · [Installation and removal](#installation-and-removal) · [Test cases](#test-cases)

**Standalone scope.** Legacy Crisis Starbases installs directly on vanilla Stellaris. It fixes only the construction issues described in Part I. It does not repair Scourge colony conversion or change reinforcement schedules or fleet orders. No other BAT is required. See the [project-wide patch policy](../README.md#standalone-patch-policy).

A crisis fleet destroys the last starbase in an uncolonized system. Five days later, the replacement event asks whether the crisis already owns a planet there. In an ordinary empty system the answer is no, so the event never builds the replacement.

This report covers that shared failure in the Prethoryn Scourge, the Contingency, and all three extradimensional factions (Unbidden, Aberrant and Vehement). It also covers the second opportunity to build, when the last foreign colony falls. Fleet orders, engineering ships, reinforcements and crisis-specific colony conversion are outside this patch.

**Design principle.** The country that completes the conquest can build in the original system even if the attacking fleet has moved, received another order or been destroyed. The patch never locks a fleet, selects a bombardment stance or orders it to remain in orbit. A fleet that leaves before finishing a colony leaves that colony as an obstacle to construction.

## 1. What the vanilla events appear to intend

The following interpretation comes from shipped scripts and comments. It does not establish developer intent beyond the available evidence. Event IDs refer to the unmodified 4.6.2 files.

### 1.1 Systems without colonies

`common/on_actions/00_on_actions.txt` dispatches `on_starbase_destroyed` with the destroyed station as the event subject and the attacking fleet as `FROM`. The three handlers first select the attacking country and exclude populated systems.

| Crisis | Destruction event | Country event after five days | Replacement |
| --- | --- | --- | --- |
| Prethoryn | `crisis.265` | `crisis.266` | `starbase_swarm` |
| Contingency | `crisis.2610` | `crisis.2611` | `starbase_ai` |
| All three extradimensional countries | `crisis.1320` | `crisis.1321` | `starbase_exd_0` |

The Prethoryn example in `events/crisis_events_1.txt` illustrates the sequence. These excerpts omit surrounding code.

```text
NOT = {
    solar_system = {
        any_system_planet = { is_colony = yes } # For populated systems, they need to invade first
    }
}
```

```text
solar_system = { save_event_target_as = starbase_system }
from.owner = {
    country_event = { id = crisis.266 days = 5 } # Delay so that destroyed starbase is properly cleared out
}
```

The delay allows the engine to remove the previous station. All three follow-ups contain a direct `create_starbase` effect. No construction ship needs to travel to the system for this path.

### 1.2 Systems with colonies

Each crisis has a second construction block inside its colony-resolution event. The same comment appears in all three files.

```text
# Build starbase if no other colonies are left and no hostile fleet is in the system
```

The extradimensional example in `events/crisis_events_2.txt`, event `crisis.1011`, excludes these conditions.

```text
NOR = {
    exists = starbase
    any_system_planet = {
        has_owner = yes
        owner = { NOT = { is_same_value = from } }
    }
    any_fleet_in_system = {
        owner = { is_hostile = from }
    }
}
```

The ownership test permits colonies that already belong to the conquering country. It also permits a system with no owned planets. This distinction explains how the same construction policy can support three different outcomes.

| Crisis | Vanilla completion event | What must happen to the last foreign colony |
| --- | --- | --- |
| Prethoryn | `crisis.202` | On a natural world, the Scourge acquires a valid zero-population colony on an Infested World. Artificial habitats and ring sections follow their destruction branches. |
| Contingency | `crisis.2044` in `events/crisis_events_3.txt` | The purge and takeover reach `set_owner = controller`. Military occupation alone leaves the original owner in place. |
| Extradimensional factions | `crisis.1011` | Bombardment reaches 100 devastation and the event executes `destroy_colony = yes`. No extradimensional ownership of the planet is required. |

### 1.3 Why construction can be independent of fleet orders

Vanilla dispatches `crisis.1011` from `on_planet_bombarded`. Its trigger already checks devastation and the three eligible bombarding countries. The same event destroys the colony and checks the system for construction. This provides a completion point even if the strategic AI remains free to retask the fleet.

Vanilla also declares `on_colony_destroyed_by_bombardment` with an empty event list. Its comment places it after colony status is cleared. We have not verified that a scripted `destroy_colony` inside `crisis.1011` emits that callback. This patch uses the known completion event directly and does not register a second handler on the empty callback.

## 2. Where the vanilla logic fails

### 2.1 The five-day check reverses the ownership test

The first event excludes colonies. The follow-up then requires at least one positive ownership match. Here `root` is the attacking country.

| Event | Required match in the saved system |
| --- | --- |
| `crisis.266` | `any_system_planet_colony = { owner? = { is_same_value = root } }` |
| `crisis.2611` | `any_system_planet = { is_owned_by = root }` |
| `crisis.1321` | `any_system_planet = { owner = { is_same_value = root } }` |

An ordinary unclaimed system has no matching planet. This is particularly restrictive for extradimensional invaders, who destroy colonies without acquiring the planets. The replacement and its 30-day retry both depend on a positive match. Waiting longer cannot repair the failed eligibility test.

### 2.2 A passing fleet can consume the only opportunity

Vanilla deliberately checks for hostile fleets. The colony-completion blocks have no equivalent recurring retry. A passing transport can therefore prevent construction when the last colony falls. For empty systems and extradimensional bombardment, the patch removes the fleet test. For retained colonies it keeps a mobile fleet check and adds a monthly opportunity to build. Correcting the contradictory ownership test alone would leave this issue intact.

### 2.3 A Deep Space Citadel can survive the main station

An empty colony list says nothing about surviving fixed defenses. The original crisis blocks do not explicitly distinguish a system with a surviving Deep Space Citadel from one whose defenses are gone. Removing the broad fleet veto makes an explicit check important.

The game already supplies the necessary predicates.

| Shipped reference | Reusable behavior |
| --- | --- |
| `common/scripted_triggers/05_scripted_triggers_biogenesis.txt` | `is_space_citadel` tests a starbase and `is_space_citadel_ship_size` tests a ship. Both cover tiers 1, 2 and 3. |
| `common/ship_sizes/00_space_citadel.txt` | Defines `starbase_deep_space_citadel_1`, `_2` and `_3` as starbase-class ships. |
| `common/scripted_triggers/00_scripted_triggers.txt` | The storm technology checks demonstrate `any_starbase_in_system` in system scope. |
| `events/nomads_events_1.txt` | `nomads.55` identifies a captured citadel by ship size. `nomads.8045` illustrates the starbase destruction scope. Transfer and destruction are different events. |

### 2.4 Colony ownership and colony validity can diverge

A planet can display the Scourge banner while its colony record is missing. A planet may also be temporarily ownerless during infestation. Neither state establishes a completed takeover. The separate Prethoryn investigation covers the purge event's country scope, delayed colony creation and the last population group reaching zero. The shared patch does not implement those repairs or change `should_colony_be_destroyed_on_pc_change`.

### 2.5 The former owner can rebuild during a purge

In `common/on_actions/00_on_actions.txt`, the monthly pulse runs `action.90`. In `events/on_action_events_1.txt`, this event looks for eligible colonies without a station or ground combat. It checks the colony owner and uncloaked hostile fleets. A crisis army can win the battle and start purging through `crisis.300` while the original empire still owns the colony. Once the invading fleet leaves, the ordinary recovery path can call `action.91`, which creates a `starbase_outpost` for `root.owner`.

When the purge finally transfers ownership, the vanilla construction block rejects any existing station. The original empire can keep its outpost even though it has lost its last colony in the system. The monthly recovery list in `action.90` also excludes the Scourge and Contingency.

## 3. Proposed repair and implementation

### 3.1 Shared conditions and two construction paths

The installer adds a country event, `lcrbase.1`. The event reads the saved system and the country receiving the event. The three extradimensional countries are distinct owners.

The ordinary destruction path requires a valid target, an eligible crisis country, no existing main station, no surviving Deep Space Citadel, no competing system owner and no foreign-owned planet. The check also blocks colonization in progress, nomad settlement, ownerless colonies and unfinished Prethoryn infestation. A completed, friendly Infested World with zero pops is valid. Empty systems do not require a friendly fleet or the absence of hostile ships. A pending destruction callback in a system with a Scourge or Contingency colony also respects the mobile fleet rule below.

The core distinction can be expressed in system scope as follows.

```text
NOT = {
    any_system_planet = {
        exists = owner
        owner = { NOT = { is_same_value = root } }
    }
}
```

### 3.2 Check when the relevant state changes

| Event | Action |
| --- | --- |
| Main station destroyed | Save its system, allow five days for removal and recheck even if the system originally had colonies. Colony callbacks cannot bypass the clearance interval. |
| Deep Space Citadel destroyed | Queue a check five days later. The starbase handler uses `is_space_citadel`. A second route through `on_ship_destroyed_perp` checks the destroyed ship in `FROMFROMFROM`. A surviving tier of any citadel still blocks construction. |
| Scourge infestation | At the end of `crisis.202`, run the colony check immediately for a valid Scourge-owned Infested World. Save the site before the artificial-body branches can remove it. |
| Contingency takeover | At the end of `crisis.2044`, verify the colony and its new owner, then run the colony check immediately. |
| Extradimensional bombardment | At entry to the successful `crisis.1011` branch, save the system and schedule the bombarding country's check for the following day. This preserves the location before a habitat can disappear. The callback rechecks the outcome. |

The patch removes the 30-day retry loops. Each relevant event supplies its own check. A short system flag guards against duplicate placement when two destruction notifications arrive together. The main station and citadels may fall in either order. A disabled or transferred citadel still present in the system remains an obstacle.

| When the main station falls | No citadel left | At least one citadel left |
| --- | --- | --- |
| No unresolved colony | Build after clearance | Wait for the last citadel |
| Unresolved colonies | Wait for the last takeover or destruction | Wait for both the last citadel and the last unresolved colony, in either order |

These destruction callbacks leave an existing main station intact. Only the colony path below can replace it.

### 3.3 Recovery in systems with crisis colonies

A successful Scourge infestation or Contingency takeover calls `lcrbase.5` immediately. A separate global monthly event, `lcrbase.6`, visits colonies owned by those two crisis types and calls the same check for missing or foreign stations. This works in ongoing saves. It requires no historical flags and leaves `action.90` and `action.91` unchanged.

The crisis must own a real colony. Occupation alone does not qualify. Foreign planets, ownerless colonies, ongoing colonization, incomplete infestation, nomad settlement, a surviving Deep Space Citadel and the short clearance or placement flags still block the operation.

| Main station | Hostile mobile fleet present | No hostile mobile fleet |
| --- | --- | --- |
| None | Wait | Build the crisis station |
| Owned by another country, any tier | Wait | Destroy the station and create the crisis station immediately |
| Owned by the crisis | Keep | Keep |

**Any foreign main station can be lost**, including an upgraded station or one built by a third party. The colony path deliberately permits foreign system ownership. It makes no attempt to identify the original builder. Vanilla `crisis_events_2.txt` provides a precedent for destroying the station fleet and creating a replacement in the same effect.

The fleet test uses `any_fleet_in_system`, `is_mobile = yes` and hostility of the fleet owner toward the crisis. This excludes the station itself and includes hostile mobile civilian fleets. There is no explicit cloaking exemption. The monthly check resumes once blockers clear. It does not cover empty systems, destroyed colonies or extradimensional factions.

### 3.4 Preserve faction-specific outcomes

The patch retains the three station sizes, local system effects and orbital-station cleanup on the main replacement path. An extradimensional station starts as `starbase_exd_0`. One day later the script targets that country's station ship in the saved system and invokes `crisis.1300` and `crisis.1310`. Vanilla `crisis.1301` still handles an eligible upgrade to `starbase_exd`. The attacking fleet is never the location reference for the upgrade.

The patch adds no constructors, reinforcements, purge modifiers or bombardment orders. It does not change the criteria for a Dimensional Anchor.

## Installation and removal

For this fix alone, install only the BAT below. If you also want [Prethoryn Colonies](../prethoryn-scourge/README.md), install it **after** this patch and restore it **before** this patch. Both edit `crisis.202`.

This standalone patch targets Stellaris 4.6.2 (9281) on Windows. It changes the game checksum. Keep a separate save. Other patches that edit the same events can conflict. You can install 0.1.2 directly over 0.1.1. Keep the previous BAT and its backups. Restoring 0.1.2 returns you to 0.1.1 in that case. Restore 0.1.1 next to return to the original files. If upgrading from [0.1.0](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/blob/7cb365918397160adfe52c47e0d38eaccdca8e4c/legacy-crises-common/LegacyCrisisStarbases-0.1.0.bat), use that version's **2** option first.

1. Close Stellaris. Open [LegacyCrisisStarbases-0.1.2.bat](./LegacyCrisisStarbases-0.1.2.bat), choose **Download raw file** and place it beside `stellaris.exe`.
2. Run the BAT and choose **1** to install. Keep the BAT and the `LCR-012-*.bak` and `.bak.added` files together in the game directory.
3. To restore, close Stellaris and choose **2** before updating the game or applying other patches. This restores the files as they were at first install and removes files added by this patch. Changes made to those files after installation will be lost on restore. Saves are never edited.

### Installer checks

**The installer checks the event definitions and the code blocks it edits.** It uses event IDs and script structure. It does not compare whole-file hashes, rely on fixed line numbers, check the game version or scan running processes.

Each of the nine events below must have one matching top-level definition and one `immediate` block. For events already patched, the installer recognizes the replacement and skips that edit. Otherwise each required block must match exactly once.

| Event IDs | Required code blocks |
| --- | --- |
| `crisis.265`, `crisis.2610`, `crisis.1320` | The no-colonies condition and the five-day handoff that saves the system and schedules the corresponding replacement event. |
| `crisis.266`, `crisis.2611`, `crisis.1321` | The saved-system replacement branch with `create_starbase` and its following `else_if` branch with the 30-day retry. |
| `crisis.202`, `crisis.2044`, `crisis.1011` | The system-level construction block that checks for an existing starbase and calls `create_starbase` after colony resolution. |

For a direct 0.1.1 upgrade, the installer matches the previous completion block in each of `crisis.202` and `crisis.2044` and replaces its single delayed callback. The monthly hook is supplied in the patch's own file.

If a required match is missing or ambiguous, installation stops **before any files are written** and reports the file, event and failed match. Unrelated edits elsewhere in a file are allowed. Successful matching does not guarantee compatibility with other mods that change the same events.

The installer edits `events/crisis_events_1.txt`, `events/crisis_events_2.txt` and `events/crisis_events_3.txt`. It supplies `events/lcr_starbase.txt` and `common/on_actions/lcr_starbase.txt`. It leaves the global on-action and game-rule files intact.

## Test cases

**Installer results.** Installation, repeat installation and byte-for-byte restoration passed on vanilla files and on copies with unrelated comments, spacing changes and Windows line endings. Direct upgrade from 0.1.1 and restoration through both versions also passed. Missing and duplicate event definitions and a missing retry block produced no file changes.

**In-game status.** This standalone release still needs in-game validation. The following cases describe expected behavior.

| Scenario | Expected observation |
| --- | --- |
| Destroy a main station with no colonies, then jump away | One replacement in the original system after five days, even with a hostile transport present. |
| Destroy two citadels before or after the main station | No premature station. One replacement after the last obstacle clears. Check both destruction callbacks and all three tiers. |
| Bombard two colonies with each extradimensional faction | No station after the first loss. After the last loss, move or destroy the fleet before the check. Verify the station and any anchor remain in the original system. |
| Occupy a Contingency target | Occupation alone does not grant construction. A completed ownership transfer permits it. |
| Finish Prethoryn infestation | Require a real colony and the correct owner. Record a failed vanilla infestation separately from a failed construction check. |
| Another empire rebuilds in an empty system during the delay | Its new station survives. |
| Complete a takeover with a foreign outpost or upgraded main station | With no hostile mobile fleet or other blocker, replace it immediately. Repeat with a third-party station. |
| Leave a hostile transport in a converted system | Both replacement and new construction wait. Move it out and check the next monthly pulse. |
| Load a save with a completed crisis colony and no station | The next eligible monthly pulse builds once. Further pulses leave the friendly station intact. |

**Limits.** Monthly recovery requires a surviving crisis colony. Earlier conquests in empty systems still require a new qualifying event. A planet that already lost its colony record needs a separate repair. A failed vanilla purge can still prevent a valid completion event. If a later Scourge module delays rebuilding the colony, it must call the shared check after successful reconstruction.


## Separate statistics patch

[Crisis Colony Census 0.1.0](CrisisColonyCensus.md) is a separate, independent patch for Scourge and Contingency colony statistics. It is not included in Legacy Crisis Starbases and is not required for construction repairs.
