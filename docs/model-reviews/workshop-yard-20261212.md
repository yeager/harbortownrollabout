# Workshop yard circulation — 2026-12-12

Status: local clearance checks and three current-layout views pass. The complete recovery route still has a separate failure.

The unloading marker remains (-121,12). The wash lane moves from (-120.3,22)
to (-132,14.8). Its two solid spray columns, lane stripes, nozzles, spray emitters
and the active wash trigger all follow wash_center. The repaired-car bay is
(-125,26.2); its stripe, sign and tool cart follow that bay. This separates
washing, unloading and car storage instead of parking a repaired car inside
the former wash lane.

Independent reference: [ITDP depot design layout, Figure 26.3](https://brtguide.itdp.org/branch/master/guide/depots/design-layout)
and its [plan diagram](https://brtguide.itdp.org/assets/668edd1bc2a7b0e1401384ae1869cb0f37b91b76.png).
The diagram was opened and visually inspected. It inspired separate service,
parking and circulation areas; its bus-depot dimensions are not claimed as
measurements for this small fictional workshop.

The north driveway at x=-121 now meets Station Avenue through a matching
six-metre pavement opening. The south wash entrance at x=-132 is 4.5 m wide.
The forecourt meets the public paving at z=7.6 and z=27.4. Departure arrows
follow x=-121 before a six-metre curve into the eastbound avenue lane.

The actual repaired model bounds were measured in its local frame and then
transformed into the world: 3.9582 × 1.4615 × 1.74865 m. The revised 4.2 × 3 ×
1.8 m collision box covers them. Both actual/fixed car bounds and the wash
working rectangle were checked against buildings and fixed props. A dense
surface search rejected a position on the curved tram pavement; the final
wash position passes all nine pump_prices clearance samples, the wash-cleaning
check and prices in seven languages. bumper_contact also passes.

The complete recovery route now leaves the yard, but fails later at
(50.37999,4.213765), with no red/rail stop and infinite junction queue gap.
That remaining release failure is not waived. Three current-layout views were inspected, including the wash lane below the canopy. No new model quality score or release approval is assigned.


![Workshop overview](../verification/workshop-yard-overview-20261212.png)
![Repair bay](../verification/workshop-yard-repair-bay-20261212.png)
![Wash lane](../verification/workshop-yard-wash-lane-20261212.png)
