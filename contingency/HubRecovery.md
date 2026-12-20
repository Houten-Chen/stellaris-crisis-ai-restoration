# Monthly Contingency hub recovery

Included in **Bug Fixes 0.1.2**, **integrated BAT 0.1.6**, and the independent [ContingencyHubRecovery-0.1.0.bat](ContingencyHubRecovery-0.1.0.bat). AI Changes remains 0.1.5. Live testing confirmed recovery of an abnormally converted hub and normal continuation of the subsequent crisis events.

## Problem

The four initial Sterilization Hubs have persistent planet flags `machine_world_1` through `machine_world_4`. Vanilla destruction event `crisis.2040` requires `pc_ai`. A direct conversion to `pc_shrouded`, such as the Reckoning's consumption effect, can bypass `destroy_machine_world`. The original monthly ownership sweep also selects only `pc_ai`.

Consequently, the active-world counter and the crisis country's `machine_worlds_destroyed` variable can miss the loss. The native effect advances Ghost Signal stages and calls `crisis.2035` when the fourth initial hub is destroyed; skipping that effect can prevent the Contingency Heart from appearing.

## Two normal states

After the invasion has started, the monthly pulse checks each existing planet carrying an initial-hub flag. It accepts either of these states:

1. **Operational:** `pc_ai`, with both owner and controller of country type `ai_empire`.
2. **Destroyed or sealed:** `pc_broken`, `pc_shattered`, `pc_shattered_2`, or `pc_shielded`. A `pc_toxic` remnant carrying `destroyed_by_colossus` also qualifies, matching vanilla toxic planet-killer handling.

Any other state is repaired by calling the existing `destroy_machine_world` effect in planet scope. In particular, an unowned shrouded former hub becomes a broken world and receives the native destruction bookkeeping, Ghost Signal transition and resource deposits. A stale colossus flag is cleared only on an abnormal hub, so it cannot prevent this conversion. Genuine colossus remnants are excluded before that step.

The resulting broken world is a normal terminal state on the next monthly pulse. No new per-planet destruction receipts, previous-month lists or replacement native destruction effect are required. The event checks the same conditions again immediately before repair.

## Situation Log

Recovery requires `ai_invasion_ongoing` and a surviving `ai_empire`. The counter update requires a country with `ai_crisis_chain`; without that chain it is skipped. When the chain remains but the invasion is no longer active, the counter is reset to zero without a planet scan.

After repairs, the monthly pulse recomputes `active_machine_worlds` from currently operational flagged hubs **and the Heart**, identified by `machine_lair`. It resets and synchronizes the displayed total for countries with the crisis event chain. The Heart is never passed through the initial-hub repair loop.

## Compatibility and limits

- Existing abnormal hubs can be recovered without first observing them in an operational state. Pre-invasion marked planets are left alone.
- Normal remnants are deliberately not processed again. This does not reconstruct missing historical destruction bookkeeping for a planet that already has a normal terminal class.
- The recovery requires the original hub identity flag and a surviving Contingency country. Entirely removed planet objects cannot be inspected, but their absence does not block recovery of other hubs.
- The native effect retains its existing progression rules. This patch does not generally rebuild an arbitrarily corrupted `machine_worlds_destroyed` variable or repair destruction of the Heart itself.
- The independent BAT installs only three new script files. It checks the required native destruction code blocks, with no executable-version or hash gate. Choose **1** to install, **3** to check, or **2** to restore, and retain `CTH-010-*` backups. It works without the colony census or AI modules. Use either the Mod or BAT installation route.
- File restoration cannot undo world destruction or crisis progress already recorded in a save.

## Validation

Fourteen parsed-script tests cover operational cores, vanilla terminal classes, shrouded conversion, stale colossus flags, foreign or missing ownership/control, pre-invasion flags, missing crisis countries, unrelated planets, repeated dispatch, multiple missing losses, removed planet objects, and the Heart's inclusion in the counter but exclusion from repairs. All 85 project tests pass. Installer checks cover installation, repeat installation, code-block rejection, restoration, integrated upgrades and equivalence with the eight independent patches. The observed live scenario confirms the repaired progression; it does not establish every possible engine or mod interaction.
