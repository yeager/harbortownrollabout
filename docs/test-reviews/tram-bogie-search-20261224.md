# Tram bogie search

The long tram previously sampled the track 15 times per outer bogie to find its fixed hinge distance. The new search interpolates within the same 15-bit interval and falls back to bisection. The final offset retains the original interval midpoint.

On pinned Godot NG build 2 on AMD Linux, an isolated A/B/B/A search benchmark over 5,338 cases took 29.346 and 29.330 ms for the original search and 10.829 and 10.830 ms for the new search. This measures search CPU time only. City FPS and Windows performance remain unmeasured.

The regression compares both directions on both tracks across 7,214 offsets. Full-length start, street tram, meetings and road-yield scenarios passed. Matched AMD OpenGL views at two positions differed in one and four pixels respectively, outside the tram. Captures remain in the local cache.
