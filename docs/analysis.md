# Event analysis

> Historical notes on the retired fleet experiment. For the current starbase patch, see the [shared report](../legacy-crises-common/README.md).

## Reinforcement failure

A protected portal can belong to the portal holder while its system belongs to another empire. In 4.6.2, the territorial checks in crisis.1260, 1265, 1266 and 1267 can reject a surviving portal. A failed callback can also prevent the next callback from being scheduled. A single save cannot establish when the chain stopped.

Roxelana matches protected portals by faction flag and preserves direct ownership checks. A monthly recovery check schedules a provisional callback using the installed game's anchor delay table. An earlier vanilla callback can cancel the provisional one. The patch does not reconstruct elapsed time from a missing timer. Constructor replacement runs separately, with a 180-day cooldown and a safe anchor preference when the portal is exposed.

## Empty systems

The pair crisis.1320 and crisis.1321 first checks for no colonies, then looks for an owned planet five days later. The second check can fail in the newly unclaimed system. The patch checks vacancy, local fleet presence and opposition. The resulting station still uses the normal anchor and visual-effect events.

## Fleet assignments

The observed failure was repeated departure and return to a colony. The save showed a return order, but did not identify who issued the earlier departure. Fleet stance and strategic orders are separate concerns.

Roxelana assigns local colonies, delays FTL windup, switches to passive in orbit and applies an event lock after bombardment starts. It checks the assignment every five days. Colony destruction and invalid targets trigger release. A force leaving orbit can be redirected to its pinned target.

Strict clearing, charge delay and the 90-day construction fallback are gameplay choices. Evaluate them separately from the portal and station defects. Potential downsides include slow response to threats elsewhere and prolonged concentration in habitat-heavy systems.
