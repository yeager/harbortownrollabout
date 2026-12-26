# Boule court measuring reel graduations

The existing decorative reel had a blank exposed strip, and its metal tip floated about 45 mm beyond the strip. This revision adds eight dark graduations to the Bob source and moves the tip into contact with the tape end. The reel remains decorative and unbranded.

## Reference

The [CEP pétanque umpiring guide, page 20](https://www.cep-petanque.com/umpiring/UmpiringGuide-Ver1-3.pdf#page=20) shows a manually wound reel used for careful boule measurements. [Toolway's open reel tape](https://www.toolway.com/open-reel-tape-measure-330ft-100m-x-12in-metricimperial) documents a 12 mm blade with metric graduation markings and a metal end hook. The game's sparse marks are an original simplified treatment; they are not a calibrated measurement tool.

## Build and verification

Bob 1.3.1 rebuilt eight closed graduation solids in `source_blender/boule_tape/tape.pipe`. Blender 5.3.1 joined them with the existing dark axle material, kept six material surfaces and six exported nodes, and updated the editable source and final GLB. The finishing script now finds the Principled shader by node type in this Blender build. The GLB grew from 572 to 668 triangles while its file size decreased slightly under the newer Bob export.

Pinned Godot NG `26443087b` reimported the GLB and passed `tests/boule_rounds.gd` through three rounds. An AMD Compatibility close-up shows the graduated tape and connected tip [here](../verification/boule-tape-graduations-20261226.png). The original bench placement, collision behavior and game rules are unchanged. Frame-time and native platform effects are unmeasured; no 99/100 rating is claimed.
