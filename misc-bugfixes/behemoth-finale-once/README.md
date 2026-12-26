# Behemoth finale: repeated victory prompt and duplicate projects

**Miscellaneous fix 001 · standalone BAT 0.1.0 · investigated in Stellaris 4.6.2 (9281).**

The final Behemoth victory prompt, `biocrisis.190`, can recur after the player chooses to keep playing. Each repeated deferral enables another `BEHEMOTH_TRANSFERENCE_PROJECT` in the Situation Log. This fix makes the prompt occur once per country while preserving the deferred route to victory.

**This fix is excluded from the repository's all-in-one BAT and both Mod packages, including their Workshop releases.** It is an optional, separately downloaded patch for visitors reviewing this investigation.

[Download BehemothFinaleOnce-0.1.0.bat](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/misc-bugfixes/behemoth-finale-once/BehemothFinaleOnce-0.1.0.bat) · [Inspect the installer](BehemothFinaleOnce-0.1.0.bat) · [Exact one-line diff](behemoth-finale-once.patch)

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

## Install or restore

1. Close Stellaris.
2. Download the BAT above and place it beside `stellaris.exe`. It is self-contained and runs offline.
3. Run it and select an action:

| Choice | Action |
| --- | --- |
| **1 — Install** | Back up the original event file, then add the one guard line. Repeated installation is a no-op. |
| **2 — Restore file** | Restore the exact original bytes if the current file still matches this installer's expected result. Refuse to overwrite later edits. Keep the backup. |
| **3 — Check only** | Validate the required event and conditions without writing files or creating a backup. |

The backup is `MISC-BFO-010-events-biogenesis_crisis_events.txt.bak` beside the BAT. Keep it for restoration. Installation also refuses to replace a conflicting pre-existing backup. An already-patched file is left alone; the installer does not invent a backup for an earlier manual installation.

Only `events/biogenesis_crisis_events.txt` is edited. The installer matches the required code blocks rather than enforcing an executable version or file hash. A successful check on another version does not establish gameplay compatibility. File edits change the checksum, and game updates or Steam file verification can replace them. A mod overriding this event file can also supersede the change.

## Existing saves and limitations

- A country that has already seen `.190` normally already has the native flag. The new guard prevents further annual prompts after the patched scripts are loaded.
- Existing duplicate projects are **not** deleted or consolidated. This patch never edits a save.
- An already-open or queued event window is not cleared by editing scripts on disk. Restart the game to load the change.
- The surviving deferred project still provides the normal route to `.191`; this patch does not force victory or set `behemoth_victory` early.
- Removing the file patch does not remove the native country flag. The unpatched trigger ignores it and can repeat again.

## Verification

The standalone BAT was exercised against isolated copies of the installed 4.6.2 event file. Checks covered the exact one-line change, a path containing spaces, read-only checking, repeated installation, preservation of the original backup, exact-byte restoration, repeated restoration, UTF-8 BOM and CRLF preservation, rejection of missing native code, rejection of a conflicting backup, and refusal to overwrite later edits during restoration.

The same one-line change was applied to the local game installation and verified against its backup. No integrated installer, Mod source, Mod archive or Workshop release was changed. **Live in-game verification remains pending.**
