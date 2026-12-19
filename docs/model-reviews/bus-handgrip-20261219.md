# Bus 74 overhead handgrips · 19 December 2026

[Faigle’s hanging strap](https://www.faigle.com/en/company/news-and-dates-old/flexibility-meets-cost-effectiveness) and its [product photograph](https://www.faigle.com/uploads/media/690x390/05/3585-IGOSTRAP%20air%201920x1080.jpg?v=2-0) informed the tapered yellow collar, pin and rounded triangular opening. [S&S, Handgrips and Rails, page 14](https://www.sus-mhl.de/gangway_and_interior_doors.html?cid=10492&file=files%2FSchlie%C3%9F+und+Sicherungssysteme%2FProdukte%2FSchiene%2FKatalog_PDF%2Fkatalog_2016.pdf#page=14) shows a contrasting dark grip and a yellow rail system. The game uses a dark rubber sleeve and a square through-hole to fit the existing 37 mm rails. The six mounts retain their original spacing in the playable bus. They remain static.

## Reproduction

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the four solids in [bus_handgrip.pipe](../../tools/bus_handgrip.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/handgrip.glb tools/bus_handgrip.pipe
bob render --size 390x430 --spp 18 --out /tmp/handgrip.png tools/bus_handgrip.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_bus_handgrip.py
~~~

The four closed solids have positive volume and form one connected assembly by surface contact. The collar and loop each have one hole. The pivot initially projected only 1 mm on each side, triggering two near-coplanar face findings. A 2.5 mm projection cleared both. Six Blender views in random colour and wireframe show the open loop, tapered clamp and joined sleeve.

Blender 5.3.1 game QA passed on the source and GLB reimport with 744 triangles, two material surfaces and zero measured UV overlap. The origin lies on the rail, so the lowest point is intentionally 208.6 mm below zero. The reimport also reports 266 duplicate vertices at split seams and no loose vertices.

Godot NG a1e61e917 imported the isolated project. The bus route test checks six unique mount positions, two surfaces per grip and the drop below each rail. Graphical X11 checks covered both aisle directions, the illuminated cabin at night and a [close view of the sleeve and pivot](../verification/bus-handgrip-20261219.png). At night the yellow frame remains clear while the sleeve has lower contrast against the windows.
