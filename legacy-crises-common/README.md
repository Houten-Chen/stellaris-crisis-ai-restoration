# Part I — Automatic starbase construction after conquest

**Stellaris 4.6.2 (9281) · Experimental patch 0.1.0 · Windows**

[Download the standalone BAT](./LegacyCrisisStarbases-0.1.0.bat) · [Installation and removal](#installation-and-removal) · [Test cases](#test-cases)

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

Vanilla deliberately checks for hostile fleets. The colony-completion blocks have no equivalent recurring retry. A passing transport can therefore prevent construction when the last colony falls. Removing the fleet test is a proposed change to the original policy. Correcting the contradictory ownership test alone would leave this issue intact.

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

## 3. Proposed repair and implementation

### 3.1 One decision for every route

The installer adds a country event, `lcrbase.1`. The event reads the saved system and the country receiving the event. The three extradimensional countries are distinct owners.

Construction requires a valid target, an eligible crisis country, no existing main station, no surviving Deep Space Citadel, no competing system owner and no foreign-owned planet. The check also blocks colonization in progress, nomad settlement, ownerless colonies and unfinished Prethoryn infestation. A completed, friendly Infested World with zero pops is valid. The script does not count military or civilian fleets, require a friendly ship to remain, or poll the galaxy.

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
| Scourge infestation | At the end of `crisis.202`, queue a next-day check only for a valid Scourge-owned Infested World. Save the site before the artificial-body branches can remove it. |
| Contingency takeover | At the end of `crisis.2044`, verify the colony and its new owner, then queue a next-day check. |
| Extradimensional bombardment | At entry to the successful `crisis.1011` branch, save the system and schedule the bombarding country's check for the following day. This preserves the location before a habitat can disappear. The callback rechecks the outcome. |

The patch removes the 30-day retry loops. Each relevant event supplies its own check. A short system flag guards against duplicate placement when two destruction notifications arrive together. The main station and citadels may fall in either order. A disabled or transferred citadel still present in the system remains an obstacle.

| When the main station falls | No citadel left | At least one citadel left |
| --- | --- | --- |
| No unresolved colony | Build after clearance | Wait for the last citadel |
| Unresolved colonies | Wait for the last takeover or destruction | Wait for both the last citadel and the last unresolved colony, in either order |

All four cases require the final eligibility check to pass. A new station or a foreign claim that establishes system ownership prevents replacement.

### 3.3 Preserve faction-specific outcomes

The patch retains the three station sizes, local system effects and orbital-station cleanup on the main replacement path. An extradimensional station starts as `starbase_exd_0`. One day later the script targets that country's station ship in the saved system and invokes `crisis.1300` and `crisis.1310`. Vanilla `crisis.1301` still handles an eligible upgrade to `starbase_exd`. The attacking fleet is never the location reference for the upgrade.

The patch adds no constructors, reinforcements, purge modifiers or bombardment orders. It does not change the criteria for a Dimensional Anchor.

## Installation and removal

**Use a clean 4.6.2 installation.** This is a separate experiment from Roxelana 0.3.2. Both edit `crisis_events_2.txt`. Do not stack them. If an earlier patch locks fleets, follow its release and uninstall instructions before switching. Test on a separate non-Ironman save. The game checksum changes.

1. Close Stellaris. Download [LegacyCrisisStarbases-0.1.0.bat](./LegacyCrisisStarbases-0.1.0.bat) using **Download raw file**. Place it beside `stellaris.exe`.
2. Run the BAT and choose **3** to check files. It uses Windows PowerShell and local SHA-256 checks. It refuses unrecognized content in the files it manages. It cannot detect every launcher mod.
3. Choose **1** to install. Keep the BAT and the `LCR-010-*.bak` files in the installation folder. The installer never opens or backs up saves.
4. To restore, close the game and choose **2** before updating Stellaris. This restores the original files and removes matching additions. It cannot reverse changes already recorded in a campaign. Keep a pre-patch save.

The installer edits `events/crisis_events_1.txt`, `events/crisis_events_2.txt` and `events/crisis_events_3.txt`. It adds `events/lcr_starbase.txt` and `common/on_actions/lcr_starbase.txt`. It does not replace the global on-action or game-rule files. The payload contains only the edits and new event logic.

SHA-256 of the BAT

```text
b33fc524fd7ed07e34c059f7f0ac6abe19f807ff944af6667ca43c067bf67f24
```

## Test cases

**Verified offline.** On copies of the target files, the installer passed check-only, installation, repeat installation, byte-for-byte restoration and repeat restoration. It refused modified crisis scripts, a conflicting new file and an edited installation during removal.

**In-game status.** This exact standalone build has not been playtested. Earlier fleet and infestation experiments used different scripts. Their results do not establish that the new citadel callbacks or the shared event work in all campaigns.

| Scenario | Expected observation |
| --- | --- |
| Destroy a main station with no colonies, then jump away | One replacement in the original system after five days, even with a hostile transport present. |
| Destroy two citadels before or after the main station | No premature station. One replacement after the last obstacle clears. Check both destruction callbacks and all three tiers. |
| Bombard two colonies with each extradimensional faction | No station after the first loss. After the last loss, move or destroy the fleet before the check. Verify the station and any anchor remain in the original system. |
| Occupy a Contingency target | Occupation alone does not grant construction. A completed ownership transfer permits it. |
| Finish Prethoryn infestation | Require a real colony and the correct owner. Record a failed vanilla infestation separately from a failed construction check. |
| Another empire rebuilds during the delay | Its new station survives. No duplicate station or anchor appears. |

**Limits.** Existing saves can supply new events, but there is no map-wide repair of missed conquests. A planet that already lost its colony record needs a separate repair. A failed vanilla purge can still prevent a valid completion event. If a later Scourge module delays rebuilding the colony, it must call the shared check after successful reconstruction. The standalone patch makes no assumptions about unpublished test modules.
