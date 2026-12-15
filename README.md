# Stellaris Crisis AI Restoration

This unofficial project investigates how the Prethoryn Scourge, the Contingency and the three extradimensional factions expand in Stellaris. It is unaffiliated with Paradox Interactive.

## Standalone patch policy

**Every BAT published in a chapter or module is a standalone patch.** Each applies directly to the supported vanilla game and fixes only the bugs described in its own section. No earlier chapter, installer or test build is required. Chapter numbers indicate reading order only. This policy also applies to future chapters.

| If you want to fix… | Install only | What stays unchanged |
| --- | --- | --- |
| Automatic starbase construction after conquest | [Legacy Crisis Starbases](legacy-crises-common/README.md) | Scourge colony conversion, reinforcement schedules and fleet orders |
| Scourge colony loss during purges | [Prethoryn Colonies](prethoryn-scourge/README.md) | Vanilla starbase eligibility rules, reinforcement schedules and fleet orders |
| Scourge military fleets leaving before a landing or bombarding while armies approach | [Prethoryn Fleet Hold](prethoryn-scourge/README.md#module-2--ai-fixes-and-optimization) | Transport orders, colony conversion, reinforcement schedules and starbase rules |
| Contingency fleets leaving hostile colonies and hubs delaying army waves above 140 armies | [Contingency Fleet Hold](contingency/README.md) | Transport orders, bombardment damage, starbase rules and fleet reinforcement timers |
| A surviving extradimensional portal stops supplying fleets or constructors | [Extradimensional Supply](unbidden/README.md#module-1--bug-fixes) | Fleet orders, constructor travel and automatic station placement |
| Extradimensional fleets abandon bombardment or constructors sit idle | [Extradimensional Fleet AI](unbidden/README.md#module-2--ai-fixes-and-optimization) | Portal lookup, reinforcement schedules and automatic placement after conquest |

**Optional combined use.** Prethoryn Fleet Hold uses separate files and can be installed independently in any order. Legacy Crisis Starbases and Prethoryn Colonies both edit `crisis.202`. If you want both fixes, install Legacy Crisis Starbases first and Prethoryn Colonies second. Restore in reverse order. Contingency Fleet Hold and Extradimensional Supply each share a different event file with Legacy Crisis Starbases. Install the shared patch first and restore it last when combining patches. See the [installation instructions](prethoryn-scourge/README.md#installation-and-removal).

Any future integrated installer will be published separately at the end of the project. No integrated installer is included here.

## Part I — Shared starbase construction

[Read the report](legacy-crises-common/README.md) · [Download Legacy Crisis Starbases 0.1.2](legacy-crises-common/LegacyCrisisStarbases-0.1.2.bat) · [Installer checks](legacy-crises-common/README.md#installer-checks)

The current experimental patch targets **Stellaris 4.6.2 (9281) on Windows**. It changes when a crisis can build a station after conquest. In systems with fully converted Scourge or Contingency colonies, the patch can replace **any tier of foreign main station** once hostile mobile fleets and other blockers clear. It checks at conversion and monthly thereafter. Fleet orders, bombardment stances and portal reinforcements remain under vanilla control.

Read the [installation and removal instructions](legacy-crises-common/README.md#installation-and-removal) before applying the patch. It edits game files and changes the checksum. Keep a separate save.

## Part II — The Prethoryn Scourge

[Read the investigation](prethoryn-scourge/README.md) · [Download Prethoryn Colonies 0.1.0](prethoryn-scourge/PrethorynColonies-0.1.0.bat) · [Installation order](prethoryn-scourge/README.md#installation-and-removal)

Module 1 repairs colony loss during purges, including the case where the final population group disappears before the purge callback. It preserves vanilla reinforcement schedules. Part I is optional.

[Download Prethoryn Fleet Hold 0.1.2](prethoryn-scourge/PrethorynFleetHold-0.1.2.bat) · [Module 2 report](prethoryn-scourge/README.md#module-2--ai-fixes-and-optimization) · [Release locks before removal](prethoryn-scourge/README.md#install-or-remove-fleet-hold)

Module 2 is a standalone, **experimental AI change without in-game validation**. With transports within three jumps, fleets prioritize the weakest garrison above 200 and wait when none exceed 200. Without nearby transports, they finish one colony at a time regardless of garrison strength. Ground combat takes priority and pauses bombardment.

## Part III — The Contingency

[Read the report](contingency/README.md) · [Download Contingency Fleet Hold 0.1.0](contingency/ContingencyFleetHold-0.1.0.bat) · [Release locks before removal](contingency/README.md#installation-and-removal)

This standalone experimental patch keeps military fleets on hostile colonies until destruction or takeover. Sterilization Hubs retain their normal army schedules above 140 robotic assault armies. Idle transports can accumulate. No in-game validation yet.

## Part IV — The Unbidden, Aberrant and Vehement

[Read the report](unbidden/README.md) · [Installation and removal](unbidden/README.md#installation-and-removal)

- [Module 1 — Extradimensional Supply 0.1.0](unbidden/ExtradimensionalSupply-0.1.0.bat) repairs protected portal lookup, faction-specific waves, interrupted timers and constructor replacement.
- [Module 2 — Extradimensional Fleet AI 0.1.0](unbidden/ExtradimensionalFleetAI-0.1.0.bat) keeps fleets on local bombardment targets and sends idle constructors to eligible frontier systems. Release fleet locks before removal.

Both experimental patches cover all three factions and work independently. When combining Module 1 with Part I, install Part I first and remove it last.

## Project notes

- [Roadmap](docs/roadmap.md)
- [Historical investigation notes](docs/analysis.md)
- [Earlier test observations](docs/testing.md)
- [Change history](CHANGELOG.md)

Earlier fleet experiments drew on [Aggressive Crisis Engine](https://github.com/Stellaris-Unification-Project/Aggressive_Crisis_Engine/tree/ebf092e). Their results do not establish how the current starbase patch performs in game.
