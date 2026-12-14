# Stellaris Crisis AI Restoration

This unofficial project investigates how the Prethoryn Scourge, the Contingency and the three extradimensional factions expand in Stellaris. It is unaffiliated with Paradox Interactive.

## Part I — Shared starbase construction

[Read the report](legacy-crises-common/README.md) · [Download Legacy Crisis Starbases 0.1.2](legacy-crises-common/LegacyCrisisStarbases-0.1.2.bat) · [Installer checks](legacy-crises-common/README.md#installer-checks)

The current experimental patch targets **Stellaris 4.6.2 (9281) on Windows**. It changes when a crisis can build a station after conquest. In systems with fully converted Scourge or Contingency colonies, the patch can replace **any tier of foreign main station** once hostile mobile fleets and other blockers clear. It checks at conversion and monthly thereafter. Fleet orders, bombardment stances and portal reinforcements remain under vanilla control. Fleet AI changes are planned for a separate part of the project.

Read the [installation and removal instructions](legacy-crises-common/README.md#installation-and-removal) before applying the patch. It edits game files and changes the checksum. Keep a separate save.

## Part II — The Prethoryn Scourge

[Read the investigation](prethoryn-scourge/README.md) · [Download Prethoryn Colonies 0.1.0](prethoryn-scourge/PrethorynColonies-0.1.0.bat) · [Installation order](prethoryn-scourge/README.md#installation-and-removal)

Module 1 repairs colony loss during purges, including the case where the final population group disappears before the purge callback. It preserves vanilla reinforcement schedules. Use it alone or install Part I first. Restore in reverse order.

## Project notes

- [Roadmap](docs/roadmap.md)
- [Historical investigation notes](docs/analysis.md)
- [Earlier test observations](docs/testing.md)
- [Change history](CHANGELOG.md)

Earlier fleet experiments drew on [Aggressive Crisis Engine](https://github.com/Stellaris-Unification-Project/Aggressive_Crisis_Engine/tree/ebf092e). Their results do not establish how the current starbase patch performs in game.
