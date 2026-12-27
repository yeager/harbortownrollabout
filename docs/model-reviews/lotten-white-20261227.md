# Lotten exterior and passenger view

The requested plain white finish supersedes the older waterline colour reference. The previous Painted aluminium label selected brushed detail at import, producing prominent vertical bands on the hull, saloon, doors and wheelhouse. Rebuilt the active ferry with neutral Marine white, removed the two oxide ribbons and used the same white on the shelter roof. Retained glazing, non-slip treads, lettering, fenders, flags and safety equipment. The separate moored passenger boat is unchanged.

Blender 5.3.1 and Bob 1.3.1 rebuilt the source and GLB. The horn uses the full Bob report to keep component and genus assertions. GLB mesh nodes fell from 661 to 659. The horn and window header have different vertex counts with bounds matching within one micrometre. The pinned Godot NG 26443087b import passed on AMD Linux. Reviewed 14 in-game views from tools/lotten_ingame_review.gd at 1280 × 720, including both landings, underway, saloon, upper deck and night. Bright sunlight washes out some white-on-white deck detail.

The saloon and wheelhouse camera now applies pitch before yaw. Previously a quarter turn cancelled vertical input. Eight side-view captures exposed the avatar head inside the camera frustum. Reserve layer 19 during cabin views and restore previous layer masks for exterior views. Compared eight replacement captures for Axel and Alma. The camera excludes the passenger while ferry navigation retains visible geometry.

Passed ferry_vessel_labels, ferry_walk_resume, ferry_walk_full_route, ferry_landing_access, ferry_walk_transfer and ferry_passenger after rebuilding. The camera change also passed ferry_idle_camera and ferry_walk_avatar_change. Both crossing directions retained at least 0.75 m overhead clearance. No FPS claim.
