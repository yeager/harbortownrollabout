# Eleven site vehicles

The [scorecard](../Modellbetyg.md) uses the weakest of six axes. These are provisional visual judgments of the assembled models against the class references linked below. The operator, job-specific poses, live lighting, sounds and motion are outside these studio views. All eleven corresponding job scenarios passed separately with Godot NG 26443087b. They exercise gameplay integration without proving animation quality. The image scale fits each vehicle individually.

To reproduce the views, set SITE_VIEW_OUT to an absolute directory and run the pinned engine at 900 × 720 with the Compatibility renderer and --script res://tools/site_model_views.gd. The tool uses the game builders with a lightweight material factory. The captures used software OpenGL on Linux. Each machine has a front and reverse oblique view.

## Rescue, forestry and rail conversion

![Amphibious rescue vehicle, harvester, hovercraft and road-rail truck](../verification/site-machines-1.jpg)

- [Amphibious rescue](amphibious-rescue-20261226.md). The eight wheels and stretcher agree with the Aurora layout. The tubular cage reads clearly, but the open rear, simplified tire faces and single-color windshield surround look unfinished.
- [Forestry harvester](forestry-harvester-20261226.md). Eight wheels, paired arches and the articulated boom follow the dimension drawing. The hydraulic routing and cutting head are sparse and the lime hood loses contrast.
- [Rescue hovercraft](rescue-hovercraft-20261226.md). The duct and paired rudders suit the rescue class. The new skirt closes the hull gap. The open cockpit still needs formed seats, fan protection detail and more convincing rubber.
- [Road-rail truck](road-rail-20261226.md). Baseline before the linked guide gear revision. The guide wheels distinguish the conversion, but the support arms and open bed lack the hydraulic and mounting details seen on Harsco attachments. Pale cab highlights flatten the roof and windscreen surround.

## Agricultural, winter and rail machines

![Baler, groomer, telescopic handler and tamper](../verification/site-machines-2.jpg)

- [Tractor and round baler](round-baler-20261226.md). The orange chamber, drawbar and pickup are legible against the tractor. The Bellima reference has more varied panel depth. The front axle and wheel hubs look particularly bare.
- [Snow groomer](snow-groomer-20261226.md). The five running axles, winged blade and wide tiller match the equipment layout. The square cab, uniformly bright cleats and limited blade plumbing remain conspicuous.
- [Telescopic handler](telehandler-20261224.md). The offset cab and fork carriage follow the drawing, but the retracted boom blends into the body and the rear housing reads as one slab. Review again under load.
- [Track tamper](track-tamper-20261226.md). Baseline before the linked lift revision. The open frame exposes the tamping bank. Sparse linkages, a nearly empty central deck and featureless yellow cabinets weaken the comparison with the Plasser reference.

## Truck attachments

![Tree spade, watering tanker and mobile chipper](../verification/site-machines-3.jpg)

- [Tree spade](tree-spade-20261226.md). Baseline before the linked blade revision. The ring and vertical cylinders suggest the Big John installation. Thin blades, bare supports and missing visible hose runs make the attachment look too light.
- [Watering tanker](watering-tanker-20261226.md). The top gun, bands, rear ladder and spray bar establish the Yutong class layout. [Fitted steel bands and shell welds](watering-tanker-20261226.md#shell-and-saddle-bands) improve material separation. The white cab still has flat highlights.
- [Wood chipper](wood-chipper-20261226.md). The curved discharge pipe and intake follow the Ufkes equipment arrangement. [Feed supports, wear and the cooling panel](wood-chipper-20261226.md#infeed-and-rotor-enclosure) improve the assembly. Cab detailing and folding hardware remain incomplete.

## Hovercraft skirt correction

![Old disconnected skirt above and revised segmented skirt below](../verification/hovercraft-skirt.jpg)

The [Neoteric side photograph](https://www.rescuehovercraft.com/img/sideprofile.jpg) shows individual inflated fingers meeting the hull. The old tube stopped below the hull, leaving daylight visible through the boat. The replacement folds one closed mesh into 76 fingers. The assembled geometry test checks nondegenerate triangles, reverse edge pairing and vertical intersections with the imported hull above and below each of the 152 upper lip points.

The old 1,520-triangle tube plus 76 boxes became one indexed 2,432-triangle mesh. Both complete assemblies have 15,184 triangles. Mesh surfaces fell from 20 to 19. Forty alternating headless builds per version after warm-up gave median assembly times of 2.567 and 2.572 ms. No frame-rate change is inferred.
