# Changelog

## Bug Fixes 0.1.4 / Hub Recovery 0.1.1 / integrated 0.1.8

- Fix a project regression that treated dormant flagged hub candidates as destroyed cores during staged Contingency activation.
- Arm recovery only after all four initial hubs are actual operational colonies on a monthly pulse. Retain the startup marker after later core losses.
- Gate discovery, repair and active-core recount on an ongoing, undefeated invasion, a surviving crisis country and an active event chain. Direct calls cannot bypass startup or termination checks.
- Keep ordinary active-core counts during staged activation. Do not infer prior activation from remnants or undo saved premature destruction. Late installations must also satisfy the four-core startup condition.
- AI Changes remains 0.1.6. All 96 script tests pass, including 23 hub cases; staged live activation testing remains pending. Preserve installer backup namespaces.

## Bug Fixes 0.1.3 / AI Changes 0.1.6 / integrated 0.1.7

- Filter Scourge crisis.206 and Contingency crisis.2050 combat reinforcement counts by military ship class; retain thresholds and native schedules. Add independent Crisis Military Reinforcements 0.1.0.
- Maintain aggressive transport stance; retain daily merge interception and first-colony-entry handling, remove hazard-based stance decisions, and move escort assignment to the monthly dispatcher.
- Scourge monthly decisions release orders only with both a local military fleet and eligible colony; without a local military fleet, follow the nearest eligible escort. Contingency monthly assignment applies only to idle transports and excludes garrisons.
- Update both independent Fleet Hold BATs to 0.1.4, both mod archives and integrated BAT 0.1.7. Preserve existing event IDs and backup namespaces. 87 parsed-script tests and isolated installer checks pass; latest gameplay behavior still needs observation.

## Bug Fixes 0.1.2 / integrated 0.1.6

- Add independent Contingency Hub Recovery 0.1.0: monthly operational-or-destroyed state validation for the four initial hubs; invoke native destruction on abnormal conversions, including shrouded cores.
- Recompute active machine worlds monthly, including the Heart. Normal remnants are never replayed by the monthly repair.
- AI Changes remains 0.1.5. All 85 parsed-script tests pass, including fourteen new hub-recovery cases. Live testing confirmed abnormal-hub recovery and subsequent crisis progression.

## AI Changes / integrated installer 0.1.5; Bug Fixes 0.1.1

Port combat priority and approach recovery to the Scourge, retain the three-jump/200-strength policy, add transport coordination and remove its 140-army gate without changing yearly frequency or wave size. Guard missing escort targets for both crises. Add independent monthly colony census and Scourge destruction snapshots, retiring conversion-time destruction callbacks and contaminated prototype history. Live validation confirmed the final behavior. Publish Prethoryn Fleet Hold 0.1.3, Contingency Fleet Hold 0.1.3 and Crisis Colony Census 0.1.0; all chapter patches remain independent. Update both Mod packages, reports and installation guidance together.

## Contingency Fleet Hold 0.1.2 / AI Changes and integrated installer 0.1.4

Prioritize visible hostile space targets before bombardment; keep vanilla garrisons aggressive and exclude them from siege locks and escort selection. Add daily transport coordination, interception of recurring merge orders, nearest non-garrison escort selection, native invasion behavior and immediate discovery after army-wave creation. Halve only army reinforcement intervals and their random components; preserve pending arrivals, wave size and combat-fleet schedules. Live scenario validation was confirmed by the tester. Update reports, independent/combined installers, AI mod ZIP and the crisis.2053 override manifest together. Bug Fixes remains unchanged.

## Contingency Fleet Hold 0.1.1 / AI Changes and integrated installer 0.1.3

Fix premature Contingency locks on colony approach. Separate an aggressive unlocked approach from passive actual orbit and confirmed bombardment locking. Recover old active locks before disabled-state checks, reissue missing movement orders, and guard cleanup callbacks. Defer order clearing during combat while retaining the watch timer. Add fourteen parsed-script regression checks and document the observed failure and live-validation limit. Update standalone/integrated BATs and AI mod sources/ZIP together; preserve backup namespaces and saved event IDs. Bug Fixes and extradimensional scripts are unchanged.

## Extradimensional Fleet AI / AI Changes / integrated installer 0.1.2

Fix the global-to-fleet scope transition in monthly stale-action recovery. The global event calls fleet event `roxsiege.17` before evaluating predicates that use `ROOT.owner`; the existing five-day recheck and once-per-fleet cleanup remain unchanged. In-game testing confirmed recovery of three stuck fleets whose queued actions targeted deleted habitat planets. Update standalone and integrated BATs, AI mod sources and ZIP together. Diagnostic logging is excluded from releases. Bug Fixes remains 0.1.0.

## Extradimensional Fleet AI / AI Changes / integrated installer 0.1.1

Clear stale movement and orbit actions when a siege assignment ends; preserve healthy bombardment and unrelated fleet targets. Defer cleanup during combat and guard teardown callbacks. Add a two-check, once-per-fleet idle recovery path for existing saves. Keep event IDs and installer backup namespaces for direct upgrades. Update the independent Fleet AI BAT, AI mod sources/ZIP, integrated BAT and reports together. Bug Fixes remains 0.1.0. Script-model and installer tests passed; live engine validation remains pending.

## Workshop mod packages 0.1.0

Add two independent [mod packages](mod/README.md): Bug Fixes (Parts I, II.1, IV.1) and AI Changes (Parts II.2, III, IV.2). Include launcher descriptors, separate ZIP downloads, upload description drafts and an event-override manifest. Preserve the established scripts without a new unlock edict or control switch. Selective vanilla event overrides and distinct filenames allow either package alone or both together. Static validation completed; in-game mod loading remains untested. Existing BAT releases are unchanged.

## Stellaris Crisis AI Restoration 0.1.0 — All-in-one installer

Add [one offline installer](StellarisCrisisAIRestoration-0.1.0.bat) for all six standalone patches. It prepares the changes together, maintains one set of backups and releases all three fleet locks in a single operation. The [project index](README.md) lists individual downloads, reports, installation order and removal steps. Standalone installers are unchanged.

## Extradimensional Supply and Extradimensional Fleet AI 0.1.0

Publish [Part IV](unbidden/README.md) in two independent modules for the Unbidden, Aberrant and Vehement. Supply repairs portal identification, recurring waves and constructor replacement. Fleet AI handles local sieges, bombardment locks and idle construction. Automatic station placement after conquest stays in Part I. Release Module 2 locks before removal.

## Contingency Fleet Hold 0.1.0

Add [Part III](contingency/README.md) as one standalone patch. Hold fleet orders through bombardment and remove the country-wide army-count delay in `crisis.2052`. Preserve Ghost Signal intervals, bombardment retries and engine-controlled landings. Experimental, without in-game validation.

## Prethoryn Fleet Hold 0.1.2

Apply the 200 cutoff and garrison ranking only with transport support within three jumps. Otherwise keep the same eligible colony through travel and bombardment until it falls. Preserve the pause for ongoing ground battles. Experimental, without in-game validation.

## Prethoryn Fleet Hold 0.1.1

Reassess every three days and prioritize the lowest garrison strength strictly above 200. Keep the current target on ties. When all targets reach 200 or less, wait for nearby transports or continue local bombardment if none are close. Waiting, retargeting and release now share one lock and cleanup routine. Upgrade directly from 0.1.0 using the existing backups. Experimental, without in-game validation.

## Prethoryn Fleet Hold 0.1.0

Add a standalone [Scourge fleet AI patch](prethoryn-scourge/README.md#module-2--ai-fixes-and-optimization). Check transport proximity every three days during a hold. Wait at zero to three jumps or during ground combat. Otherwise bombard eligible colonies locally. Release fleet locks with option **4** before restoring files. Experimental, with no in-game validation.

## Prethoryn Colonies 0.1.0

Save the invading controller before infestation and defer colony ownership until three days after the class change. Recover direct-to-zero losses only when colony destruction and a purge coincide on the same planet. Run the installed construction logic after a valid takeover. See [Part II](prethoryn-scourge/README.md) for experiments, limitations and installation order.

## Legacy Crisis Starbases 0.1.2

Check completed Prethoryn and Contingency colonies immediately and on the monthly pulse. If no hostile mobile fleet or other blocker remains, build a missing station or replace a foreign main station of any tier, including third-party stations. Keep friendly stations. Leave vanilla outpost recovery and extradimensional bombardment unchanged. Support direct upgrades from 0.1.1.

## Legacy Crisis Starbases 0.1.1

The shared construction patch is now the only installer distributed on the main branch. It locates the required event blocks before editing. See [Installer checks](legacy-crises-common/README.md#installer-checks).

## Earlier fleet AI experiments

The experimental fleet installer has been removed from the main branch. The following entries describe earlier work and use a separate version sequence.

### 0.3.2

Lock fleets during active bombardment. Add recovery after displacement and a release mode for safe removal.

### 0.3.1

Switch to passive stance in orbit, remember the assigned target and resume aggressive stance on release.

### 0.3.0

Check entering fleets and active sieges. Distribute targets across fleets and temporarily delay FTL while hostile colonies remain.

### 0.2.0

Restore portal-based reinforcement checks, recover interrupted cycles, replenish constructors and adjust empty-system takeover.

### 0.1.0

Add post-battle and monthly checks for fleets overlooking hostile colonies.
