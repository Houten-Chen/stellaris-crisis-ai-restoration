# Stellaris Crisis AI Restoration

An unofficial investigation of the Prethoryn Scourge, the Contingency and all three extradimensional factions. Each report connects observed behavior to vanilla events and explains the proposed changes. This project is unaffiliated with Paradox Interactive.

**[Download the all-in-one BAT · 0.1.5](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/StellarisCrisisAIRestoration-0.1.5.bat)** · [Inspect the installer](StellarisCrisisAIRestoration-0.1.5.bat) · [Choose individual patches](#choose-individual-patches) · [Review the evidence](#review-the-evidence)

**Windows · Stellaris 4.6.2 (9281) · Experimental · Changes the checksum**

**Mod option:** [Two independent Workshop-ready packages](mod/README.md) separate **Bug Fixes** from **AI Changes**. Enable either or both through the launcher, without running an installer. Both packages are published on Steam Workshop: [Bug Fixes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856740852) and [AI Changes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856742129). AI Changes **0.1.5** and Bug Fixes **0.1.1** are prepared here; matching Workshop uploads are pending.

Choose one installation route: mods or BAT patches. Restore BAT changes before using the mods; do not stack them. The all-in-one BAT contains the seven patches below and runs offline. For a narrower change, download only the standalone BATs you want. Every standalone patch works directly on vanilla Stellaris. No other chapter is required.

## Latest update: Scourge AI recovery and crisis statistics

**AI Changes 0.1.5 · Bug Fixes 0.1.1 · integrated BAT 0.1.5.** Scourge fleets now clear hostile space targets before colony operations, approach without premature locks, and switch safely between waiting and bombardment. The three-jump transport radius and 200-strength cutoff remain. Transports follow field fleets, cancel unwanted merge orders and attempt native local invasions. The 140-army gate is removed; yearly frequency and 20-army waves are unchanged. No Contingency garrison-maintenance rule is added to the Scourge.

Bug Fixes now recomputes the Contingency's assimilated-colony count and the Scourge's current infested-colony count monthly. Scourge destruction history compares planet identities in consecutive monthly snapshots, avoiding false destruction reports during purge conversion. The first month establishes a baseline; prior prototype destruction counts are not imported. Infestations created and destroyed between two snapshots can be missed. [Census rules and independent patch](legacy-crises-common/CrisisColonyCensus.md).

The latest Scourge behavior and corrected monthly statistics were confirmed in live play. Script-model checks and installer tests supplement that observation; they do not guarantee every engine route or invasion outcome. Both Mod packages remain independent, and each BAT below fixes only its stated module.

## Choose individual patches

| Part | What you want to change | Standalone BAT | Report |
| --- | --- | --- | --- |
| I · All three crises | Restore automatic station construction after conquest and monthly recovery in eligible Scourge and Contingency colony systems. | [Legacy Crisis Starbases 0.1.2](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/legacy-crises-common/LegacyCrisisStarbases-0.1.2.bat) | [Starbase rules](legacy-crises-common/README.md) |
| II.1 · Prethoryn | Preserve infested colonies through the final purge and return them to the vanilla colony count used by reinforcements. | [Prethoryn Colonies 0.1.0](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/prethoryn-scourge/PrethorynColonies-0.1.0.bat) | [Colony conversion](prethoryn-scourge/README.md#module-1--colony-conversion-and-reinforcement-logic) |
| II.2 · Prethoryn | Coordinate bombardment with transports within three jumps. Without nearby transports, finish one colony at a time. | [Prethoryn Fleet Hold 0.1.3](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/prethoryn-scourge/PrethorynFleetHold-0.1.3.bat) | [Fleet decisions](prethoryn-scourge/README.md#module-2--ai-fixes-and-optimization) |
| III · Contingency | Prioritize space combat, protect garrison roles, coordinate transports and double army reinforcement frequency without the 140-army gate. | [Contingency Fleet Hold 0.1.3](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/contingency/ContingencyFleetHold-0.1.3.bat) | [Sieges and army supply](contingency/README.md) |
| IV.1 · Unbidden, Aberrant, Vehement | Restore protected portal lookup, faction-specific reinforcements, interrupted timers and replacement constructors. | [Extradimensional Supply 0.1.0](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/unbidden/ExtradimensionalSupply-0.1.0.bat) | [Portal and supply bugs](unbidden/README.md#module-1--bug-fixes) |
| IV.2 · Unbidden, Aberrant, Vehement | Keep fleets in orbit through bombardment and send idle constructors to eligible frontier systems. | [Extradimensional Fleet AI 0.1.2](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/unbidden/ExtradimensionalFleetAI-0.1.2.bat) | [Fleet and constructor AI](unbidden/README.md#module-2--ai-fixes-and-optimization) |
| Statistics · Scourge and Contingency | Recompute current colonies monthly and record Scourge destruction through consecutive snapshots. No AI or colony-conversion changes. | [Crisis Colony Census 0.1.0](legacy-crises-common/CrisisColonyCensus-0.1.0.bat) | [Counting rules](legacy-crises-common/CrisisColonyCensus.md) |

### Standalone patch policy

Every chapter BAT is independent, works on vanilla scripts, and changes only its stated module. The integrated BAT is an optional combination of all seven patches.

**For players who prefer vanilla fleet decisions**, Parts I, II.1, IV.1 and the census patch can be used without any fleet locks. Part III bundles its siege behavior and army scheduling change in a single patch.

## Install the all-in-one patch

1. Close Stellaris and keep a separate copy of any campaign you plan to continue. The installer changes game scripts and never edits or backs up saves.
2. Download [StellarisCrisisAIRestoration-0.1.5.bat](https://github.com/Houten-Chen/stellaris-crisis-ai-restoration/raw/refs/heads/main/StellarisCrisisAIRestoration-0.1.5.bat) and place it beside `stellaris.exe`. You only need this file.
3. Run the BAT. Choose **3** for an optional read-only check, or **1** to install everything. Keep the BAT and all `SCAR-010-*` backup and marker files together in the game folder.

| Choice | What it does |
| --- | --- |
| **1 — Install all** | Prepare all seven modules in memory, back up existing files and mark newly added files. Repeating installation keeps the first backups. |
| **3 — Check only** | Match the required script blocks and prepare the outputs without writing files. This cannot verify in-game AI behavior. |
| **4 — Release fleet locks** | Switch off the three fleet lock mechanisms. Other changes remain installed until restoration. |
| **2 — Restore files** | Restore pre-installation files and remove scripts added by this BAT. Use after releasing locks. |

The installer checks the script blocks it needs. It does not require a specific executable version or file hash. A missing required block stops installation before writing. If a file write fails, the installer attempts to roll back that run. A successful check on another game version does not establish compatibility.

### Remove the all-in-one patch

**Release fleet locks before restoring files.** Close the game and run **4**. Load each affected campaign you intend to continue, advance at least **35 game days**, save and exit. Then run **2**. Removing event scripts while a fleet remains locked can strand it. File restoration cannot undo ships spawned, colonies lost or other changes already recorded in a save.

### Combine standalone patches or switch installation routes

- Install Part I first when combining standalone patches. Install the census patch last; it shares vanilla event files with the colony and AI patches. Restore all standalone patches in reverse installation order, because backups contain entire files. Keep each installer and its backups.
- To remove standalone fleet patches, run **4** in each installed fleet BAT (II.2, III, IV.2), advance and save each campaign as described above, then use **2** in reverse installation order. Parts I, II.1, IV.1 and the census patch have no fleet locks.
- To switch between standalone and all-in-one installations, remove the current set first. Stacking the two routes can leave overlapping backups. Restoring an old backup also overwrites later edits to that file, including game updates.

## Review the evidence

For a script review or bug report, start with the linked chapter and compare the cited events against an unmodified installation. The BATs are readable batch and PowerShell source. The integrated installer labels each module with its standalone filename.

| Area | Vanilla entry points | What to check |
| --- | --- | --- |
| [Station handoff](legacy-crises-common/README.md) | `crisis.265/266`, `1320/1321`, `2610/2611` | Compare colony and station ownership at destruction and after the delayed callback. |
| [Prethoryn conversion](prethoryn-scourge/README.md) | `on_pop_purged`, `crisis.202`, `crisis.215` | Follow the last pop group, owner, colony status and recount through conversion. |
| [Contingency](contingency/README.md) | `crisis.2041/2044`, `2052/2053` | Separate occupation from conversion. Compare army scheduling at 140 and 141 assault armies. |
| [Extradimensional supply](unbidden/README.md) | `crisis.1260`, `1265–1267`, `1300/1301` | Compare portal identity with territorial control and trace the next scheduled wave for each faction. |

**Design choices.** Fleet locks, the Scourge's three-jump and 200-strength rules, and removal of the Contingency army delay are gameplay changes. Nearby transports may never land, and unused Contingency transports can accumulate. The individual reports distinguish observations, inferred intent and proposed behavior.

**Test status.** On a vanilla script copy and a modified fixture, the integrated BAT produced the same 31 script files byte for byte as the seven standalone installers. Tests covered read-only checks, repeat installation, release switches, restoration, missing code and a simulated write failure. Selected earlier behaviors were observed in play. The current gameplay revision was confirmed in a live campaign; the installer was separately checked on isolated script copies.

## Project notes

- [Change history](CHANGELOG.md)
- [Investigation roadmap](docs/roadmap.md)
- [Historical investigation notes](docs/analysis.md)
- [Earlier test observations](docs/testing.md)

Earlier fleet experiments drew on [Aggressive Crisis Engine](https://github.com/Stellaris-Unification-Project/Aggressive_Crisis_Engine/tree/ebf092e).
