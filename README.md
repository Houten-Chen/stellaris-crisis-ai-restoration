# Roxelana | Stellaris Crisis AI Restoration

Roxelana investigates failures in endgame crisis expansion, reinforcement and fleet orders. The Windows patches target **Stellaris 4.6.2 (9281)**. Each changes the game checksum and edits files in the installation directory. It is an unofficial project, unaffiliated with Paradox Interactive.

## Shared starbase construction

[Read the English report and download Legacy Crisis Starbases 0.1.0](legacy-crises-common/README.md). This experimental standalone patch covers the Scourge, the Contingency and all three extradimensional factions. It runs independently of fleet orders. **Use a clean installation. Do not combine it with Roxelana 0.3.2.**

## Roxelana 0.3.2 — fleet and portal patch

| Crisis | Status |
| --- | --- |
| Unbidden | v0.3.2 tested in one ongoing campaign. The player reported sustained bombardment after the order lock change. |
| Aberrant and Vehement | Shared logic with separate portal flags and fleet effects. Independent playtests pending. |
| Prethoryn Scourge and Contingency | The fleet and portal patch does not modify either crisis. |

### Install Roxelana 0.3.2 or upgrade from v0.3.1

1. Close Stellaris. Back up your saves separately. The installer backs up only the original crisis event file.
2. Copy [RoxelanaFix-0.3.2.bat](RoxelanaFix-0.3.2.bat) beside `stellaris.exe`. Run it and select **3** to check compatibility.
3. Run it again and select **1**. Keep the installer and `Roxelana-4.6.2.original.bak` together in that folder.
4. Test on a copy of a campaign. Avoid combining this with other crisis AI overrides. A modified checksum can affect achievements and multiplayer compatibility.

**Before uninstalling**, run option **4**. Load each affected save in release mode, advance at least one game month, save and exit. Then run option **2** to restore the files. Removing files alone can leave fleets locked in a save. If in doubt, return to a pre-patch save.

Installer SHA-256: `cf7489834943b142574642d916c0baf1cdd41006e50112f89f24b0b68348a9d1`

## Project notes

- [Event analysis and design choices](docs/analysis.md)
- [Tests and observed results](docs/testing.md)
- [Roadmap](docs/roadmap.md)
- [Change history](CHANGELOG.md)

The BAT is self-contained. Its PowerShell section reads an embedded JSON payload, checks the source hash, applies edits and verifies the resulting files. No game assets or saves are required to inspect the patch.

For background, see [Aggressive Crisis Engine](https://github.com/Stellaris-Unification-Project/Aggressive_Crisis_Engine/tree/ebf092e). Its fleet event logic informed the investigation. Roxelana keeps the vanilla strategic AI enabled.
