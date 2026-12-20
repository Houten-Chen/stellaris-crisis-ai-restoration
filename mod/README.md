# Workshop mod packages

Two independent mods for **Stellaris 4.6.2 (9281)**. Use either one or both. Neither requires the other. These contain readable Stellaris scripts and launcher descriptors; no BAT, PowerShell or executable installer is required.

| Package | Scope | Download |
| --- | --- | --- |
| **Bug Fixes** | Shared crisis starbase construction and recovery; Prethoryn colony conversion; portal identification, reinforcement scheduling and replacement constructors for all three extradimensional factions. Monthly Scourge/Contingency colony statistics and Scourge destruction snapshots; abnormal Contingency hub recovery and active-core recount. No fleet order locks. | [scar_bugfixes-0.1.2.zip](scar_bugfixes-0.1.2.zip) |
| **AI Changes** | Prethoryn transport-aware siege decisions (three jumps, 200 garrison strength); Contingency space-combat priority, protected garrisons and transport coordination; Contingency and extradimensional bombardment locks; idle extradimensional constructor assistance; Scourge transport coordination and removal of its 140-army gate; removal of the Contingency army-count scheduling delay and twice-frequency Contingency army waves. | [scar_ai-0.1.5.zip](scar_ai-0.1.5.zip) |

The AI package includes automatic lock cleanup and recovery for supported existing-save states. It adds no release-lock edict, manual toggle or new control event. The two packages separate bug fixes from optional behavior changes; they are not dependencies or upgrade stages.

## Current versions

**AI Changes 0.1.5:** Scourge space-combat priority, unlocked approaches, actual-orbit waiting, safe bombardment/wait transitions and transport escorts. The three-jump/200-strength rule remains. The 140-army gate is removed; Scourge waves remain yearly with 20 armies. Contingency behavior is retained, with guarded missing escort targets. No stationary garrison maintenance is added to the Scourge.

**Bug Fixes 0.1.2:** monthly validation of the four initial Contingency hubs against operational and destroyed states, native destruction of abnormal hubs, and active-core recount including the Heart. Live testing confirmed repair and subsequent crisis progression. [Hub recovery rules](../contingency/HubRecovery.md). Also retains monthly current-colony totals for the Contingency and Scourge, plus Scourge destruction history from consecutive monthly snapshots. The first month establishes a destruction baseline; old prototype false counts are discarded. Monthly sampling can miss an infestation created and destroyed between two snapshots. [Exact census rules](../legacy-crises-common/CrisisColonyCensus.md).

The latest gameplay and census changes were confirmed in live testing. Update with the game closed and continue the same save; no manual save edit or temporary AI-mod removal is needed. Both packages are ready here. The Bug Fixes 0.1.2 Workshop upload is pending; AI Changes remains 0.1.5: [Bug Fixes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856740852), [AI Changes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856742129).

## Install locally

1. Close the game. Start with unmodified game scripts. If a project BAT is installed, use that installer's documented restoration procedure first; a mod overlay does not remove files added by an installer. Do not stack either mod with the BAT patches.
2. Download the desired ZIP and extract its contents into the Stellaris user-data `mod` directory, normally `Documents/Paradox Interactive/Stellaris/mod` on Windows. Use the actual Documents location if it is redirected to OneDrive. Each ZIP contains a `.mod` file and a matching directory; both go directly inside `mod`.
3. Add the desired mod(s) to a launcher playset, enable them and launch that playset. The two packages do not require a particular order relative to each other.

Alternatively, copy `scar_bugfixes.mod` with `scar_bugfixes/`, or `scar_ai.mod` with `scar_ai/`, from this repository. The internal `descriptor.mod` must remain inside its package directory.

For an existing campaign, keep a separate pre-mod save. The scripts include monthly discovery/recovery where applicable, but cannot reverse colonies already destroyed or other historical state changes. This is not a guarantee of compatibility with every old save. Keep the AI mod enabled for a campaign using its fleet locks: disabling its scripts while fleets are locked can leave those fleets without their normal completion cleanup. To return to a bug-fix-only campaign, use a save from before enabling the AI mod.

## Upload to Steam Workshop

Each directory is a separate upload source, with its own `descriptor.mod`:

- `scar_bugfixes/` — **Stellaris Crisis AI Restoration - Bug Fixes**
- `scar_ai/` — **Stellaris Crisis AI Restoration - AI Changes**

Install the local package first. In the Stellaris launcher's mod tools, select the corresponding local mod for upload and choose Steam Workshop. Upload each as its own item. The sibling `scar_bugfixes_workshop.txt` and `scar_ai_workshop.txt` provide description drafts. A Workshop preview image can be added separately.

The source descriptors intentionally have no `remote_file_id`: the publishing process assigns each item its own ID. Preserve those IDs for subsequent updates, and do not copy one item's ID into the other package. These files prepare the uploads; this repository does not itself publish Workshop items.

## Scope and compatibility

The [chapter reports](../README.md#review-the-evidence) remain the detailed explanation of each change. Bug Fixes corresponds to Parts I, II.1 and IV.1; AI Changes corresponds to Parts II.2, III and IV.2. The Contingency army threshold change is classified as optional behavior, not a proven engine defect.

The packages override selected vanilla event IDs instead of replacing the entire three crisis event files. Their `00_scar_*_overrides.txt` files sort before `crisis_events_*`, using the event loader's first-definition precedence. Their filenames, custom definitions and overridden event IDs are disjoint. Neither uses `replace_path`. [event-overrides.json](event-overrides.json) lists every vanilla event replaced by each package.

Other mods overriding those same event IDs or custom definitions can conflict. Duplicate vanilla event-ID messages may occur because selective overrides retain the original files; verify which definition loads rather than treating every duplicate as harmless. An earlier implementation of this loading approach is documented by [Primitive Conquest Enhancements](https://github.com/Stellaris-Unification-Project/Primitive_Conquest_Enhancements).

These mods change gameplay scripts and the checksum. They are version-targeted overlays, unlike the BATs' code-block matching: after a game update, review the overrides against the new vanilla events before continuing to use them.

## Validation status

The port was checked statically: balanced script blocks, complete custom event references, disjoint package paths and IDs, exact preservation of the installer-produced custom scripts and changed vanilla event bodies, and ZIP contents matching the published sources. Each package was checked alone and in combination. No unlock feature or extra behavior was added during conversion.

**Current limits.** The local AI package is enabled and its corrected Contingency scripts load without reported script errors. An isolated clean-install test of selective vanilla event overrides remains outstanding. The latest Scourge, Contingency and monthly-census revisions were confirmed in live scenarios; broader combinations of routes and mods remain outside that observation. Prior successful extradimensional recovery is documented separately; it does not validate every crisis behavior.
