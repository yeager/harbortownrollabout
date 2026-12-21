# Depot frame 10 `dfd411…` shader review

Source: exact game main `b26bf868`, pinned Godot NG build2 diagnostic copy. The active game repository was not edited.

The first-use GLES3 key `dfd41136975de07f913983863f24c47398e72d06` has eight diagnostic mesh RIDs. Scene-tree enumeration of both MeshInstance3D and MultiMeshInstance3D.mesh RIDs identifies seven as `scripts/shop_street.gd::_stamp_meshes` batches: Running bond brickwork, Fruit bonbons, Distant Fruit bonbons, Sour rings, Distant Sour rings, Gumdrops, and Distant Gumdrops. The eighth RID has no established owner. The mapped batches share vertex-color StandardMaterial3D configuration and `MultiMesh.use_colors=true`.

An isolated prototype sampled the live Fruit bonbons override through the existing `equipment_warmup.gd::sample_batch` yard and street collectors. It moved a large `dfd411…` link before the route, but the frame-10 `26477171` variant still incurred ~10.3 ms of link-status wait. Adding the existing view collector left ~9.1 ms at frame 10. Thus the relevant key variant did not move; neither prototype warrants a matched timing sweep or product patch. The two variants could differ in scene lighting or instancing state, and the unidentified eighth RID must not be assigned to these batches without evidence.

Evidence: `trace2/run.log` (RID mapping and original spans), `candidate-trace/run.log` (yard/street), and `view-trace/run.log` (yard/street/view), all under this review directory. No source change should be promoted from this experiment.
