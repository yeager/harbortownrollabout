# Lotten exterior and passenger view

The requested plain white finish supersedes the older waterline colour reference. The previous Painted aluminium label selected brushed detail at import, producing prominent vertical bands on the hull, saloon, doors and wheelhouse. Rebuilt the active ferry with neutral Marine white, removed the two oxide ribbons and used the same white on the shelter roof. Retained glazing, non-slip treads, lettering, fenders, flags and safety equipment. The separate moored passenger boat is unchanged.

Blender 5.3.1 and Bob 1.3.1 rebuilt the source and GLB. The horn uses the full Bob report to keep component and genus assertions. GLB mesh nodes fell from 661 to 659. The horn and window header have different vertex counts with bounds matching within one micrometre. The pinned Godot NG 26443087b import passed on AMD Linux. Reviewed 14 in-game views from tools/lotten_ingame_review.gd at 1280 × 720, including both landings, underway, saloon, upper deck and night. Bright sunlight washes out some white-on-white deck detail.

The saloon and wheelhouse camera now applies pitch before yaw. Previously a quarter turn cancelled vertical input. Eight side-view captures exposed the avatar head inside the camera frustum. Reserve layer 19 during cabin views and restore previous layer masks for exterior views. Compared eight replacement captures for Axel and Alma. The camera excludes the passenger while ferry navigation retains visible geometry.

Passed ferry_vessel_labels, ferry_walk_resume, ferry_walk_full_route, ferry_landing_access, ferry_walk_transfer and ferry_passenger after rebuilding. The camera change also passed ferry_idle_camera and ferry_walk_avatar_change. Both crossing directions retained at least 0.75 m overhead clearance. No FPS claim.

## Fixed rail trial

Marine white removes the brushed detail that affected the previous painted fittings test. At 8d687cde the existing experimental rail grouping combined 114 surfaces in six cells. With city simulation paused, wave time 10 and the camera at ferry offset (10,9,-16) looking at (-1,1.8,0), draws fell from 26,304 to 26,088. Only 125 of 576,000 pixels differed in the first comparison. Inspected both crops and found the rail silhouette intact.

Two fresh AMD Linux Compatibility runs at 960 × 600 passed the CPU and memory guard on cores 6-7,22-23. Each used two warm-up blocks then four blocks of 90 focused frames after 20 settling frames each. In ABBA order mean frame time fell from 18.152 to 17.742 ms and p99 from 21.151 to 20.677 ms. In BAAB order mean fell from 19.883 to 19.842 ms but p99 rose from 26.432 to 28.675 ms. Leave grouping off given the small reverse-order gain and worse tail. This held view does not establish gameplay or Windows performance.
