# AX40 rear lamps — isolated model review

An independent [rear A40G photograph](https://almarwan.com/p/AD-0416/2020-volvo-a40g-articulated-dump-truck-ad-416.html) informed the paired red rear lamp placement on the fictional Volva AX40. The modeled positions and dimensions are estimates, not factory measurements. The lamps are decorative and are not wired into the brake-light game logic.

Two fixed rear-chassis outriggers, two graphite lamp cases and two red lenses were added in `tools/build_articulated_dumper.py`. Blender 5.3.1 rebuilt the editable `.blend` and GLB; source asset QA passed. The model now exports 86 mesh objects, 15 materials and six wheel pivots. Bob was already used for other AX40 parts; these simple boxes were built with the existing Blender generator. Astra 6.3 was unavailable.

Pinned Godot NG build 2 imported the GLB and rebuilt 259 compound collision proxies. Fresh-profile rig, collision model, compound collision, vehicle, tip and gravel scenarios all exited zero. [Stowed rear view](../verification/ax40-rear-lamps-stowed-20261221.png) shows both red lenses below the body; [69° tip view](../verification/ax40-rear-lamps-tipped-20261221.png) shows them still visible. The two endpoints were inspected for visible body intrusion. Full model quality, lamp behavior, FPS and Windows performance remain open.
