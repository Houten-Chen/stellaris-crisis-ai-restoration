# Monthly Contingency hub recovery

Included in **Bug Fixes 0.1.4**, **integrated BAT 0.1.8**, and the independent [ContingencyHubRecovery-0.1.1.bat](ContingencyHubRecovery-0.1.1.bat). AI Changes remains 0.1.6. This revision corrects an activation-stage regression in the project's earlier hub-recovery patch.

## Original problem

The four initial Sterilization Hubs have persistent planet flags `machine_world_1` through `machine_world_4`. Vanilla destruction event `crisis.2040` requires `pc_ai`. A direct conversion to `pc_shrouded`, such as the Reckoning's consumption effect, can bypass `destroy_machine_world`. The original monthly ownership sweep also selects only `pc_ai`.

Consequently, the active-world counter and the crisis country's `machine_worlds_destroyed` variable can miss the loss. The native effect advances Ghost Signal stages and calls `crisis.2035` when the fourth initial hub is destroyed; skipping that effect can prevent the Contingency Heart from appearing.

## Activation-stage regression and correction

Hub Recovery 0.1.0, included in Bug Fixes 0.1.2/0.1.3 and integrated BAT 0.1.6/0.1.7, assumed that `ai_invasion_ongoing` meant all four hubs had activated. That assumption was wrong. Vanilla `crisis.2024` activates the first hub and schedules the other three with delays of 50, 100 and 150 days plus random offsets. The dormant candidate planets can already carry their hub identity flags. The first activation sets `ai_invasion_ongoing`, so the old monthly scan could destroy the other candidates before they became hubs.

The corrected monthly dispatcher first requires all of the following:

- `ai_invasion_ongoing` is set and `ai_invasion_defeated` is not set.
- A Contingency country still exists.
- At least one country still has `ai_crisis_chain`.

Until recovery has been armed, it then requires an actual, operational colony for **each** of the four initial hub identity flags. Each must be `pc_ai`, owned and controlled by the Contingency. Dormant candidates, ordinary assimilated colonies and the Heart cannot substitute for a missing initial hub.

Once all four are observed on a monthly pulse, `cthub_monitoring_started` is set permanently. Subsequent core losses do not disable recovery. The check does not require four surviving hubs every month. However, the permanent flag does not bypass the active-crisis conditions: discovery, recovery and active-core recount stop when the chain ends, the invasion ends, the crisis is defeated, or its country no longer exists. Direct calls to the repair and recount events recheck those conditions too. The monthly on-action remains registered but its event fails the entry gate before any galaxy-planet scan.

## Two normal states after activation

Once armed, the monthly repair scan accepts either of these states for each initial hub:

1. **Operational:** `pc_ai`, with both owner and controller of country type `ai_empire`.
2. **Destroyed or sealed:** `pc_broken`, `pc_shattered`, `pc_shattered_2`, or `pc_shielded`. A `pc_toxic` remnant carrying `destroyed_by_colossus` also qualifies, matching vanilla toxic planet-killer handling.

Any other state is repaired by calling the existing `destroy_machine_world` effect in planet scope. An unowned shrouded former hub becomes a broken world and receives the native destruction bookkeeping, Ghost Signal transition and resource deposits. A stale colossus flag is cleared only on an abnormal hub; genuine colossus remnants are excluded before that step. The resulting broken world is skipped on later months. The actual repair event independently requires both the startup marker and an active crisis.

## Situation Log

While the crisis is active, the monthly pulse recomputes `active_machine_worlds` from operational initial hubs and the Heart, identified by `machine_lair`. It synchronizes the total for countries with the event chain. This harmless recount also runs during staged activation, so the log can show one, two or three active hubs before recovery is armed. It does not destroy dormant candidates. The Heart is counted but never passed through the initial-hub repair loop. No planet census or counter rewrite is performed by these hub events after the active-crisis gate closes.

## Compatibility and limits

- This correction prevents future premature repairs; it cannot reverse destruction or crisis progression already saved by the old patch. Use a save from before the mistaken destruction to replay staged activation.
- An older campaign without `cthub_monitoring_started` must still present all four operational initial colonies on a monthly pulse before automatic recovery can start. The patch does not infer that state from remnants or the Situation Log. If an initial core is lost before the first qualifying pulse, recovery remains unarmed. This is the deliberate four-core startup rule.
- Once armed, a core can be repaired without observing it operational again. Normal remnants are not processed again, and missing historical bookkeeping is not reconstructed.
- Recovery requires a surviving flagged planet object and Contingency country. It does not repair destruction of the Heart or arbitrary corruption of native counters.
- The independent BAT installs only three custom script files. It checks required native destruction code blocks, with no executable-version or hash gate. Choose **1** to install, **3** to check or **2** to restore. Keep the existing `CTH-010-*` backups during upgrades. Use the Mod or BAT route as alternatives.

## Validation

All 96 project tests pass, including 23 parsed-script hub tests. New cases cover staged appearance of one through four cores, dormant identity flags, false substitutes, ownership/control/colony requirements, persistence after losses, direct-call protection, late installation and stopping all scans after crisis/chain termination. Installer checks cover standalone clean install and upgrade, repeat installation, missing-block rejection, backup preservation, restoration, integrated upgrade, equivalence with all nine independent patches and mod/archive consistency.

Earlier live testing verified recovery of an abnormal late-game hub, but did not cover staged activation. The reported premature destruction exposed that missing case. This revision has script-level regression coverage; a new live activation test remains pending.
