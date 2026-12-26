# Behemoth bombardment: armies on planets that forbid invasion

**Miscellaneous record 002 · investigated in Stellaris 4.6.2 (9281).**

Behemoth bombardment can create ground armies on Prethoryn infested worlds and Contingency machine worlds, including the final Contingency Heart, even though these planet classes explicitly forbid ordinary invasion. This fix blocks that army-spawning event for all five planet classes with `can_be_invaded = no` in the inspected vanilla definitions.

**Documentation only.** The correction was applied directly to the local game scripts. No installer or patch file is distributed here, and this change is excluded from the repository's all-in-one BAT and both Mod packages, including their Workshop releases.

## Cause and consequences

1. `common/on_actions/00_on_actions.txt`, `on_planet_bombarded`, calls `biocrisis.80` when bombardment damage is applied. Its source comment describes daily damage application.
2. `events/biogenesis_crisis_events.txt`, `biocrisis.80`, checks that the target has an owner and a hostile orbiting fleet contains a ship flagged `behemoth_hatchling_ship`. It does not check whether the planet allows invasion.
3. Its `random_list` has weights 97 and 3. The 3% branch directly executes `create_army` with `type = "behemoth_army"` and `owner = from`. This bypasses the transport landing order and its normal eligibility checks. The same branch also grants one growth and a feeding flag to an eligible orbiting Behemoth.
4. The subsequent ground-victory event, `biocrisis.85`, removes armies, consumes population and adds Behemoth devastation blockers. This is a separate route from the crisis worlds' intended bombardment/destruction handling.

The repository's four-core Contingency recovery patch explicitly excludes `machine_lair`, the Heart's identity flag. The Heart requires its own completion path: `crisis.2043` normally calls `crisis.2046`, which sets `ai_invasion_defeated`, clears the ongoing invasion and ghost signal, ends the event chain, handles rewards and destroys the Contingency country. A ground-combat victory is not a substitute for that settlement. Other installed recovery scripts may handle some abnormal occupations, but this patch prevents the illegal army spawn at its source instead of relying on them.

## Minimal fix

Add this condition immediately after `exists = owner` in the `biocrisis.80` trigger:

```txt
NOR = {
    is_planet_class = pc_ai
    is_planet_class = pc_infested
    is_planet_class = pc_cybrex
    is_planet_class = pc_cosmogenesis_world
    is_planet_class = pc_gray_goo
}
```

| Planet class | Target covered |
| --- | --- |
| `pc_ai` | Contingency initial cores and the final Heart |
| `pc_infested` | Prethoryn infested worlds |
| `pc_cybrex` | Special Cybrex planet class |
| `pc_cosmogenesis_world` | Synaptic Lathe |
| `pc_gray_goo` | Gray-goo planet class |

These are the complete `can_be_invaded = no` entries in the inspected `common/planet_classes/00_planet_classes.txt` and `00_planet_classes_distant_stars.txt`. That setting is a planet-class property; this fix does not assume an event trigger with the same name exists. The guard explicitly lists the current classes rather than dynamically querying the property.

Bombardment damage, bombardment stances, the on-action and crisis destruction events are unchanged. The blocked spawn also no longer awards its one growth or feeding flag. Normal Machine Worlds (`pc_machine`), Hive Worlds (`pc_hive`) and Nanite Worlds (`pc_nanotech`) are not excluded by this guard. Eligible planets keep the existing 3% spawn chance and ground-victory behavior.

## Local correction and compatibility

Only `events/biogenesis_crisis_events.txt` was edited, with a pre-edit backup retained. The seven-line guard above was added to `biocrisis.80`; the rest of the file was preserved byte for byte.

This correction and [the Behemoth finale correction](../behemoth-finale-once/README.md) edit different events in the same file. Both are present locally. The backup taken before this invasion correction already contains the finale correction. Restoring an older whole-file backup can erase later changes; compare the current file and preserve those edits before restoration.

## Existing saves and limitations

- Restart Stellaris after editing the script so the new version is loaded. The guard needs no new save flags and can prevent new illegal spawns in existing saves.
- It does not remove already-created armies, cancel an existing ground battle, reverse an occupation or repair an already-broken crisis chain. It never edits a save.
- This is a planet-class restriction matching the inspected vanilla definitions, not a reimplementation of every native landing rule.
- New classes or mods changing `can_be_invaded` require review of the list. A mod overriding the event can supersede this change.
- The edit changes the checksum. Steam verification and game updates may replace it.

## Verification

The edit was checked on isolated copies before application. The excluded classes match all current vanilla `can_be_invaded = no` definitions. Comparison with the local pre-edit backup confirms exactly seven added lines, unchanged remaining bytes and preservation of the finale guard in `biocrisis.190`.

No integrated installer, Mod source, Mod archive or Workshop release was changed. **Live in-game verification remains pending.**
