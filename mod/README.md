# Workshop mod packages

Two independent mods for **Stellaris 4.6.2 (9281)**. Use either one or both. Neither requires the other. These contain readable Stellaris scripts and launcher descriptors; no BAT, PowerShell or executable installer is required.

| Package | Scope | Download |
| --- | --- | --- |
| **Bug Fixes** | Shared crisis starbase construction and recovery; Prethoryn colony conversion; portal identification, reinforcement scheduling and replacement constructors for all three extradimensional factions. No fleet order locks. | [scar_bugfixes-0.1.0.zip](scar_bugfixes-0.1.0.zip) |
| **AI Changes** | Prethoryn transport-aware siege decisions (three jumps, 200 garrison strength); Contingency and extradimensional bombardment locks; idle extradimensional constructor assistance; removal of the Contingency army-count scheduling delay. | [scar_ai-0.1.2.zip](scar_ai-0.1.2.zip) |

The AI package retains the existing lock transitions and normal completion cleanup. It adds no release-lock edict, manual toggle or new control event. The two packages separate bug fixes from optional behavior changes; they are not dependencies or upgrade stages.

## AI Changes 0.1.2

Corrects the monthly recovery scope: a dedicated fleet event binds ROOT before evaluating recovery conditions. Recovery was confirmed in-game on an existing save containing three stuck fleets with deleted habitat targets. Also includes complete extradimensional siege cleanup and a guarded, once-per-fleet recovery for eligible idle fleets carrying stale actions. Covers Unbidden, Aberrant and Vehement; no changes to the Bug Fixes package. [Repair details and evidence](../unbidden/README.md#4-stale-orbit-recovery-012).

Replace the AI package files with the game closed, then continue the same save. Do not disable the AI mod or release its locks just to upgrade. Monthly recovery requires the engine to report the fleet as idle and may take a monthly pulse plus five days; it is not a guarantee that every historical stuck state will recover.

Both mods have been published: [Bug Fixes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856740852) and [AI Changes](https://steamcommunity.com/sharedfiles/filedetails/?id=3856742129). The 0.1.2 Workshop upload is pending; this repository already contains the updated sources and ZIP.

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

**The mod packaging and selective event loading have not yet been validated in a running Stellaris campaign.** Prior installer tests and earlier gameplay observations are described in the reports; they do not substitute for testing this loading route. Treat both packages as experimental pending an in-game smoke test.
