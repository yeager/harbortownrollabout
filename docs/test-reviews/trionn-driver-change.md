# Trionn driver changes while seated

On c05ea7a1, board at the ladder as Axel with Separate profiles off. Pause, select Alma, resume, then pause and select Axel again. The combine still responds to throttle and the operator stays visible in the scene tree, but Axel’s head disappears behind the cab roof. The appearance refresh applied standing scale to the seated figure.

The fix reapplies the existing combine seat fit when appearance changes during driving. This keeps the driver on the cushion and refits the boots and grips without boarding again. Separate profiles still restore their own harvest progress.

![Axel after switching back from Alma, before on the left and fixed on the right](../verification/trionn-driver-change.jpg)

The AMD X11/OpenGL probe activated the visible pause-menu buttons and advanced the combine between changes. Before the fix, Axel’s local eye height rose from 3.255 m to 3.756 m. After the fix it returns to 3.255 m, and both drivers’ hips remain at 2.548 m.

The new shared-profile assertions in `tests/harvest_delivery.gd` failed the hip-height check for both drivers before the fix. On pinned Godot NG 26443087b with fresh profiles, the updated scenario checks both seated poses, hand and boot positions, camera switching, harvest and delivery. The separate `--resume-harvest`, `--harvest-profiles` and `tests/profile_resume.gd` runs cover saved progress. This reproduces a specific way the driver can appear missing. It does not establish that every reported occurrence follows this sequence.
