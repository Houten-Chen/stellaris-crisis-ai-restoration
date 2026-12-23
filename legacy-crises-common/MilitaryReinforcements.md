# Military-only crisis reinforcement counts

**Independent patch: [CrisisMilitaryReinforcements-0.1.0.bat](CrisisMilitaryReinforcements-0.1.0.bat). Included in Bug Fixes 0.1.3 and integrated BAT 0.1.7.**

## Original code and failure mode

Prethoryn `crisis.206` uses `num_ships < 750` at difficulty 3 or below and `num_ships < 2000` above difficulty 3. Contingency `crisis.2050` postpones its next scheduling check by 300 days when `owner = { num_ships > 2000 }`. Neither condition explicitly filters ships by military class. These are combat-reinforcement gates, so unrelated hulls should not consume their allowance.

A campaign inspection found many surviving infested colonies and relatively few military ships alongside large numbers of transports and stations. The unfiltered script is clear; save object totals alone do not establish the engine's exact internal `num_ships` value. This fix makes the intended counting domain explicit instead of relying on that ambiguity.

## Correction

Each comparison is replaced in place by a country-scoped ship iterator. For example, the Contingency condition becomes:

```text
owner = {
    count_owned_ship = {
        limit = { is_ship_class = shipclass_military }
        count > 2000
    }
}
```

| Gate | Corrected comparison | Preserved scheduling |
| --- | --- | --- |
| Prethoryn, difficulty at most 3 | Military ships < 750 | Original two-year pulse and brood count |
| Prethoryn, difficulty above 3 | Military ships < 2000 | Original two-year pulse and brood count |
| Contingency | Military ships > 2000 postpones the check | 300-day retry; Ghost Signal delays and bombardment condition unchanged |

Military hulls in defensive fleets also count. Transports, constructors, colonizers and starbase-class objects do not. The strict comparison operators are retained: exactly 2000 military ships does not satisfy the Contingency postponement condition. This is a threshold for scheduling, not a hard cap on a wave's eventual size. No army frequency, fleet composition, civilian reinforcement or defeat check is changed.

## Installation and compatibility

Use the Bug Fixes mod, this standalone BAT, or the integrated BAT as alternative installation routes. For the standalone patch, place it next to `stellaris.exe` with the game closed. Choose 3 to check, 1 to install, or 2 to restore. Preserve its `CMR-010-*` backups. It requires neither AI changes nor another chapter. When combining standalone BATs, install this patch last and restore in reverse order because backups contain whole files.

Only the required event definitions and count blocks are checked; there is no executable-version or whole-file hash gate. Original and already corrected blocks are accepted. Missing or ambiguous blocks stop installation before writes. Existing saves need no editing: the corrected logic runs at the next native reinforcement check, without resetting queued timers or immediately spawning a wave.

## Validation

Static review confirms the mod overrides differ from the original events only in these three count predicates. Installer checks cover clean installation, repeat installation, restoration, malformed-block rejection and integration with the other modules. The packages are prepared for gameplay testing; successful static checks do not prove a reinforcement wave has already occurred in a running campaign.
