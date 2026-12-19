# Crisis Colony Census 0.1.0

An independent statistics-only patch for Stellaris 4.6.2. Included in **Bug Fixes 0.1.1** and the **0.1.5 integrated BAT**. It adds no fleet locks and does not modify colony conversion, army supply or AI orders.

[Download the independent BAT](CrisisColonyCensus-0.1.0.bat)

## Current colony totals

Each global monthly pulse creates one shared snapshot and synchronizes countries with the relevant event chain. The API resets the displayed counter and adds the complete freshly computed total; no old event-chain value is carried forward.

| Counter | Included |
| --- | --- |
| Contingency assimilated worlds | Existing colonies owned and controlled by `ai_empire`, excluding `pc_ai` core worlds. |
| Prethoryn infested worlds | Existing `pc_infested` colonies owned and controlled by `swarm`. |

Uncolonized orbitals, empty infested planet objects and colonies only occupied by a crisis are excluded. Zero-population colonies still qualify if their colony record survives.

## Destroyed infested worlds

A persistent flag on each planet stores membership in the previous monthly infestation snapshot. A planet observed as an infested colony last month counts as destroyed if it has lost colony status or changed planet class this month. A change of owner or controller alone does not count. Planet identity is compared, so one new colony cannot conceal the destruction of a different colony simply by keeping the total unchanged.

Each planet retains its observed destruction count; the monthly census sums those records. Reinfestation observed at a later monthly boundary allows a subsequent destruction to count again. Conversion, colony-loss and planet-class callbacks do not increment this ledger. Their old custom event IDs remain inert for saved-event compatibility.

**Existing saves:** the first monthly pulse establishes the baseline. The earlier prototype callback ledger was contaminated by conversion-time colony teardown and is not imported. Destruction history therefore starts from the new baseline; old unrecorded destruction cannot be reconstructed. Current colony totals do not require a historical baseline.

**Resolution limits:** infestations created and destroyed entirely between snapshots can be missed, as can repeated destruction/reinfestation cycles with the same monthly end state. The method assumes destroyed worlds remain as planet objects, such as barren or shattered worlds. Entire object deletion by another mod is outside this guarantee.

## Installation and compatibility

Place the BAT beside `stellaris.exe`, close the game and choose **1**. **3** checks the required code blocks without writing; **2** restores backed-up files. Keep `CCC-010-*` backups. No version/hash gate or save-file modification is used.

The patch changes selected counter events in `crisis_events_1.txt` and `crisis_events_3.txt` and installs four census scripts. When combining standalone patches, install this one **last** and restore it **first**, because backups preserve whole files. It works alone on vanilla scripts. The two Mod packages remain independent; use Mods or BATs as separate installation routes.

## Validation

Live testing confirmed current colony totals and the corrected monthly destruction logic. Thirteen parsed-script cases cover conversion callbacks, corrupt counters, identity changes with unchanged totals, repeated pulses, reinfestation, occupation, removal of the last colony and the stated sampling limit. Installer tests cover isolated installation, repeat installation, combined equivalence, upgrades and restoration. Engine behavior beyond the tested scenarios is not implied.
