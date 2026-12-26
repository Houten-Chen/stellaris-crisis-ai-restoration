# Behemoth finale: repeated victory prompt and duplicate projects

**Miscellaneous record 001 · investigated in Stellaris 4.6.2 (9281).**

The final Behemoth victory prompt, `biocrisis.190`, can recur after the player chooses to keep playing. Each repeated deferral enables another `BEHEMOTH_TRANSFERENCE_PROJECT` in the Situation Log. This fix makes the prompt occur once per country while preserving the deferred route to victory.

**Documentation only.** The correction was applied to the local game scripts. No installer or patch file is distributed here, and this change is excluded from the repository's all-in-one BAT and both Mod packages, including their Workshop releases.

## Cause

The inspected vanilla scripts establish the following sequence:

1. `common/situations/12_biogenesis_situations.txt`, `behemoth_finale_situation`: completing the situation sets `finished_behemoth_situation`.
2. `common/on_actions/00_on_actions.txt`, `on_yearly_pulse_country`: the annual country pulse attempts `biocrisis.190`. The inspected source schedules this check **yearly**, not monthly.
3. `events/biogenesis_crisis_events.txt`, `biocrisis.190`: its trigger checks the completed situation, absence of the remaining challenges and absence of `behemoth_victory`. It does not check whether this prompt has appeared before.
4. Choosing option `.190.b` enables `BEHEMOTH_TRANSFERENCE_PROJECT` unconditionally. This choice does not set `behemoth_victory`, so the trigger remains eligible at the next annual check.
5. `behemoth_victory` is only set in the `after` block of the actual victory event, `biocrisis.191`.

The repeat prompt and repeated project creation follow from this missing first-display guard. The `.190` after-effect also notifies other human countries through `.192`, so repeated prompts can repeat that notification too.

## Minimal fix

Add one condition to the existing `biocrisis.190` trigger, immediately after its finished-situation condition:

```diff
 has_country_flag = finished_behemoth_situation
+NOT = { has_country_flag = king_of_monsters_achievement }
 NOT = { has_country_flag = behemoth_victory }
```

Vanilla already sets `king_of_monsters_achievement` in this event's `immediate` block, before the player chooses an option. The inspected event and common scripts contain only this setter and the achievement's reader, with no removal of this flag. Despite its name, it is a regular persistent country flag; the setter is not conditional on achievements being enabled.

Reusing this existing flag avoids a new save-state marker and immediately recognizes countries that have already seen the prompt. It also keeps the restriction per country rather than once for the entire galaxy.

The annual on-action and all original completion conditions remain unchanged. The direct choice still schedules `.191` after 30 days. The deferred special project's `on_success` in `common/special_projects/05_projects_biogenesis.txt` still calls `.191` directly, so it does not need to pass the new `.190` guard.

## Local correction and compatibility

Only `events/biogenesis_crisis_events.txt` was edited, with a pre-edit backup retained. The change adds the condition shown above without changing the remainder of the file. File edits change the checksum, and game updates or Steam file verification can replace them. A mod overriding this event file can also supersede the change.

The [Behemoth invasion restriction](../behemoth-invasion-guard/README.md) edits a different event in the same file. Both corrections are present locally. Restoring a whole-file backup taken before either change can erase later corrections; compare the current file and preserve those edits before restoration.

## Existing saves and limitations

- A country that has already seen `.190` normally already has the native flag. The new guard prevents further annual prompts after the patched scripts are loaded.
- Existing duplicate projects are **not** deleted or consolidated. This patch never edits a save.
- An already-open or queued event window is not cleared by editing scripts on disk. Restart the game to load the change.
- The surviving deferred project still provides the normal route to `.191`; this patch does not force victory or set `behemoth_victory` early.
- Removing the file patch does not remove the native country flag. The unpatched trigger ignores it and can repeat again.

## Verification

The local event file was compared with its pre-edit backup: the correction added exactly one condition, preserving all other bytes. The deferred victory route and native flag setter were reviewed. Subsequent application of the invasion restriction preserved this finale guard.

No integrated installer, Mod source, Mod archive or Workshop release was changed. **Live in-game verification remains pending.**
