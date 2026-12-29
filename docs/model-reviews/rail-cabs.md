# Rail maintenance cabs

[Eight assembled views](../verification/rail-cabs.jpg) show the road-rail truck on the left and the compact tamper on the right. These captures use the running game with the machines isolated above the city for inspection.

The [road-rail conversion photographs](https://www.mercedes-benz-trucks.com/hr/hr/trucks/applications/road-rail-operations.html) informed the truck's glazing surrounds and front lamp clusters. The grille and headlamp housings now intersect the lower cab. The truck has one roof beacon, window seals, separate indicators, mirror faces and grab rail mounts. The curved cab and roof share a projected enamel finish. See the [earlier guide gear review](road-rail-20261226.md).

The [compact tamper reference](https://www.remtechnology.eu/express/Plasser_Minima-2S_Used.htm) informed the contrasting window surrounds and equipment layout. The model now has paired mirrors, mounted grab rails, seat and console supports, an open exhaust and a shared yellow enamel finish. The [wheel and tamping checks](track-tamper-20261226.md) remain applicable.

Both provisional material and reference likeness estimates rise from 55 to 60. The truck still has simple lockers and a sparse dashboard. The tamper needs more hydraulic plumbing and cab controls. The mirror faces are static.

## Verification

Godot NG 26443087b passed the road-rail deployment and inspection job, tamper cycle and restore test and rail clearance test. The new truck check probes the merged geometry for a single beacon top, windscreen header and grille contact. It failed on the duplicate beacon at 5c0ef772 and passed on the revision.

Linux llvmpipe Compatibility draws in the four truck views changed from 104/86/76/86 to 102/86/74/87. Tamper draws stayed at 52/54/43/47. These counts do not measure frame rate.
