# Eleven site vehicles

The [scorecard](../Modellbetyg.md) uses the weakest of six axes. These are provisional visual judgments of the assembled models against the class references linked below. The operator, job-specific poses, live lighting, sounds and motion are outside these studio views. All eleven corresponding job scenarios passed separately with Godot NG 26443087b. They exercise gameplay integration without proving animation quality. The image scale fits each vehicle individually.

To reproduce the views, set SITE_VIEW_OUT to an absolute directory and run the pinned engine at 900 × 720 with the Compatibility renderer and --script res://tools/site_model_views.gd. The tool uses the game builders with a lightweight material factory. The captures used software OpenGL on Linux. Each machine has a front and reverse oblique view.

## Rescue, forestry and rail conversion

![Amphibious rescue vehicle, harvester, hovercraft and road-rail truck](../verification/site-machines-1.jpg)

- [Amphibious rescue](amphibious-rescue-20261226.md). The eight wheels and stretcher agree with the Aurora layout. The tubular cage reads clearly, but the open rear and single-color windshield surround still look unfinished. See the [revised tire faces](amphibious-rescue-20261226.md#paddle-wheels).
- [Forestry harvester](forestry-harvester-20261226.md). Eight wheels, paired arches and the articulated boom follow the dimension drawing. The head now has serrated feed rollers. Hydraulic routing remains sparse and the lime hood loses contrast.
- [Rescue hovercraft](rescue-hovercraft-20261226.md). The duct and paired rudders suit the rescue class. The new skirt closes the hull gap. The open cockpit still needs formed seats and more convincing rubber.
- [Road-rail truck](road-rail-20261226.md). Baseline before the linked guide gear revision. The guide wheels distinguish the conversion, but the support arms and open bed lack the hydraulic and mounting details seen on Harsco attachments. Pale cab highlights flatten the roof and windscreen surround.

## Agricultural, winter and rail machines

![Baler, groomer, telescopic handler and tamper](../verification/site-machines-2.jpg)

- [Tractor and round baler](round-baler-20261226.md). The orange chamber, drawbar and pickup are legible against the tractor. The Bellima reference has more varied panel depth. The tractor now has connected axles and stepped hubs. The tyre profiles still look flat.
- [Snow groomer](snow-groomer-20261226.md). The five running axles, winged blade and wide tiller match the equipment layout. The square cab, uniformly bright cleats and limited blade plumbing remain conspicuous.
- [Telescopic handler](telehandler-20261224.md). The offset cab and fork carriage follow the drawing, but the retracted boom blends into the body and the rear housing reads as one slab. Review again under load.
- [Track tamper](track-tamper-20261226.md). Baseline before the linked lift revision. The open frame exposes the tamping bank. Sparse linkages, a nearly empty central deck and featureless yellow cabinets weaken the comparison with the Plasser reference.

## Truck attachments

![Tree spade, watering tanker and mobile chipper](../verification/site-machines-3.jpg)

- [Tree spade](tree-spade-20261226.md). Baseline before the linked blade revision. The ring and vertical cylinders suggest the Big John installation. Thin blades, bare supports and missing visible hose runs make the attachment look too light.
- [Watering tanker](watering-tanker-20261226.md). The top gun, bands, rear ladder and spray bar establish the Yutong class layout. [Fitted steel bands and shell welds](watering-tanker-20261226.md#shell-and-saddle-bands) improve material separation. The enamel cab now has framed windows and steps clear of the wheels. The headlamps remain flat.
- [Wood chipper](wood-chipper-20261226.md). The curved discharge pipe and intake follow the Ufkes equipment arrangement. [Feed supports, wear and the cooling panel](wood-chipper-20261226.md#infeed-and-rotor-enclosure) improve the assembly. Cab detailing and folding hardware remain incomplete.

## Hovercraft skirt correction

![Old disconnected skirt above and revised segmented skirt below](../verification/hovercraft-skirt.jpg)

The [Neoteric side photograph](https://www.rescuehovercraft.com/img/sideprofile.jpg) shows individual inflated fingers meeting the hull. The old tube stopped below the hull, leaving daylight visible through the boat. The replacement folds one closed mesh into 76 fingers. The assembled geometry test checks nondegenerate triangles, reverse edge pairing and vertical intersections with the imported hull above and below each of the 152 upper lip points.

The old 1,520-triangle tube plus 76 boxes became one indexed 2,432-triangle mesh. Both complete assemblies have 15,184 triangles. Mesh surfaces fell from 20 to 19. Forty alternating headless builds per version after warm-up gave median assembly times of 2.567 and 2.572 ms. No frame-rate change is inferred.

## Operator direction and control contact

The baler, forestry harvester, wood chipper, watering tanker, road rail vehicle, track tamper, amphibious rescue vehicle, hovercraft and snow groomer inherited a half turn from traffic occupants. At 4ec70f95 their eyelid centres sat 74–82 mm behind their head origins. The first four also reached across their torsos to the opposite grip. All twelve seated workplace rigs now use the equipment's forward direction and a common arm fit with a minimum elbow bend. The rail, tamper and hovercraft grip assignments follow the new shoulder sides.

[Front views](../verification/workplace-driver-front.jpg) and [side views](../verification/workplace-driver-side.jpg) show original left and revised right. Each operator boarded at the machine's boarding marker. Lighting and jacket colours can vary across launches. The [forestry cab](../verification/harvester-steering.jpg) shows steering at −0.38, zero and +0.38. The operator, view direction and listener now follow the front frame. The hands target the actual 185 mm wheel centreline radius instead of 160 mm.

Godot NG 26443087b on Linux with isolated XDG paths passed the twelve job scenarios, grader steering and workplace selection. The selection test checks face direction, uncrossed arms at rest and palm targets within 1 mm at neutral, left, right and return. The tamper has a fixed control. At both forestry steering limits the camera and listener coincided and the camera's local horizontal direction stayed within 0.00002 of centre. This is a geometric contact check. Sleeves still obscure some fingers and the forestry rim still lacks spokes. Material ratings and overall scores are unchanged. No frame-rate change was measured here.

## Dished steering wheels

The forestry harvester and telescopic handler had a visible gap between their steering columns and rims. The [DJS tractor wheel photograph](https://stores.djstractorparts.com/70242933-allis-chalmers-70256852-steering-wheel-170-175-180-185-190-190xt-200-210-220/) informed the three inclined spokes and central boss. This is a generic mechanical reference. The game retains the existing controls and grip radii.

Rebuild with Bob 1.3.1 using `bob eval --strict tools/workplace_spider.pipe --out vehicles/workplace_spider.glb`. Bob inspection reported one watertight mesh with 442 triangles and no non-manifold or boundary edges. Both machines reuse the same mesh. The harvester scales the spokes in the plane of the rim by 185/160 and keeps the original hub depth. The entire assembly rotates with the wheel.

[Harvester](../verification/harvester-wheel.jpg) and [handler](../verification/telehandler-wheel.jpg) at both steering limits and centre, original left and revised right. Godot NG 26443087b passed workplace selection, both models, both jobs and the driven handler route. Workplace selection now checks the column endpoint within 1 mm of the hub origin and vertices inside the rim in all three spoke sectors. Sleeve occlusion remains visible near the fingers. The overall ratings remain limited by materials.

Linux llvmpipe Compatibility, 960 × 760, paused city with 45 m far clip. Each comparison toggled only the hub and spokes after steering. The new part added two or three draw calls depending on view. The first ABBA check used 16 frames per state after three warmup frames per block. The largest timing difference was the handler's right turn, 80.43 → 98.41 ms. A second run reversed the initial order with BAAB ABBA and 48 measured frames per state per view.

| Repeat mean ms, without → with | Left | Centre | Right |
| --- | --- | --- | --- |
| Forestry harvester | 94.65 → 94.68 | 90.33 → 89.79 | 81.41 → 80.78 |
| Telescopic handler | 76.40 → 85.02 | 74.95 → 77.24 | 78.05 → 78.59 |

The large right-turn difference did not repeat, but all three handler views were slower on the repeat. This change addresses missing geometry. Timing varied across runs and does not establish a moving-game FPS improvement or native Windows performance.

## Hovercraft fan guard

[Original left and revision right](../verification/hovercraft-guard.jpg). The [Hoverguard reference](https://hovertechnics.com/Rescue%20Light%20Hovercraft/rescue-hoverguard-700.php) provides the craft context. The [wire guard example](https://hzcthardware.en.made-in-china.com/product/AERrUkeCRJYH/China-Axial-Fan-Cover-Fan-Guard-Fan-Mesh-Fan-Grill-Manufacturer-Wire-Mesh-Guards-Industrial-Fan-Cover.html) informs the concentric wire pattern. This is a visual approximation for the game.

The original twelve spokes crossed at a point and the perimeter hoop floated behind the duct. The revised outer hoop seats into the aft lip by 2 mm. Six inner hoops join the radial supports and a tapered center plate covers their ends. All use one cached steel mesh independent of the rotor and steering. The new guard has 4,096 triangles including the spokes, the same count formerly spent on the outer hoop alone. Assembled triangles fell from 10,864 to 10,096. Detail rises from 60 to 65. The rubber skirt and plain seat finishes still limit the overall estimate to 55.

The assembly check measured 48 mm minimum axial spacing to the rotating hub and blades. Both rudders, including their spindles, retained at least 9.7 mm across 101 sampled angles from −0.50 to +0.50 radians. The skirt remained closed with 152 lip points inside the hull. The rescue job completed pickup, return, reward, restore and reset.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers, directional shadows, 960 × 760. The four views submitted 27,964 → 25,660, 43,120 → 40,048, 37,380 → 34,308 and 53,592 → 49,752 primitives. Draw counts remained 48, 68, 57 and 88. The moving trial used a 5 m camera arc, turning rudders and spinning blades, six warm-up frames and 48 timed frames per block.

Mean frame time went from 21.26 to 21.84 ms in ABBA BAAB order and 25.05 to 24.07 ms with order reversed. No reliable FPS gain or Windows conclusion.

## Hovercraft wake

[Four paired views](../verification/hovercraft-wake.jpg) show the original on the left and revised wake on the right, moving forward, reversing, drifting diagonally and viewed from astern. The [Neoteric flood rescue photographs](https://neoterichovercraft.blogspot.com/2015/05/neoteric-hovercraft-rescues-texas-flood.html) informed the soft edges of the white spray.

Eight hard-edged boxes were attached to the stern even when the craft backed up. A single 64-triangle mesh now carries two widening foam crests with fading vertex alpha. One transform aligns them against velocity. Length depends on speed and available water. A conservative margin can hide the entire effect near the bank. This short trail follows instantaneous velocity and does not retain previous wave positions after a turn.

At three basin positions, the rescue scenario exercised 64 directions each, checking visible vertices against the water bounds and direction of travel. It required a visible wake at every heading in the center and none when stationary or on the apron. Both pickups, return, restore and reset passed.

On pinned Linux Godot NG 26443087b, baseline 22bdce49 and the revision used a single CPU affinity for headless wake updates. The previous inline update was extracted into a function for the comparison. Velocity cycled through 128 directions at 3 m/s while the craft remained at basin X 7. Four 16,000-call blocks per version in ABBA BAAB order averaged 2.146 → 0.495 µs per update. This excludes vehicle physics and rendering.

The 960 × 760 Linux Compatibility captures used llvmpipe with eight workers. The driver clothing color varied across launches. The same four camera poses recorded 32 fewer primitives each, with draw counts unchanged at 120, 120, 120 and 225. No city FPS or Windows claim.
