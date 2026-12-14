# Test record and regression plan

> Historical notes on the retired fleet experiment. For the current starbase patch, see the [shared report](../legacy-crises-common/README.md).

## Observed in one campaign

- Before patching, a protected portal remained in a foreign-controlled system. The Unbidden had three anchors, eight military fleets and zero constructors.
- A provisional timer was logged on 2619.11.01. Reinforcement and rescheduling were logged on 2622.06.12, 941 game days later. The three-anchor range is 900–1100 days. An event log alone does not establish the number of fleets created.
- The player observed automatic station construction after the change. The exact construction path was not isolated.
- Passive stance alone did not stop repeated approaches. After v0.3.2 the player reported the desired behavior. No controlled multi-campaign comparison has been completed.

## Installer checks

A disposable Windows directory passed clean installation, upgrade from v0.3.1, repeat installation, release-mode switching and restoration to the original event file hash. These checks do not exercise the game engine.

## Repeatable checks

Use separate copies of the same baseline save. Record game version, checksum, DLC, mod list, date, faction and system. Verify the baseline installation before attributing a defect to vanilla.

| Test | Expected observation |
| --- | --- |
| Lose control of a protected portal | The correct faction receives a wave at the correct location. Observe two cycles and check for duplicates. |
| Destroy the portal before the next wave | No subsequent portal wave or replacement constructors. |
| Destroy an outpost in an empty system | After five days, check for one new station and validate its owner. Repeat with a surviving hostile fleet. |
| Send a transport past a bombarded colony | Track orbit and planetary damage daily. Look for ROX lock, displaced, pause and unlock in game.log. |
| Destroy a colony while another survives | Only fleets assigned to the lost target should release that assignment. |
| Save mid-bombardment and reload | Verify continued damage, eventual release and normal movement. |
| Enable release mode | Advance a month, save and verify that patch-owned locks are gone before restoring. |

Record unexpected errors from error.log. Keep raw saves, logs and identifying details outside version control.
