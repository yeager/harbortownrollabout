# Heavy recovery camera

The recovery truck had a driver, working wheel and dashboard but was missing from the road camera selector and the eye position switch. It now shares the hooklift's face-relative view. The default remains chase view.

[Chase and cockpit captures](../verification/recovery-camera.jpg) show Axel above and Alma below. A 60 m far plane limited the inspection to nearby scenery. The construction seating scenario failed before the change at camera button visibility. Both profiles now switch through the button to within 5 mm of the eye point, show the speed display and return to chase view.

Godot NG 26443087b on Linux passed heavy recovery pickup and delivery, then a separate three-process checkpoint test restored cockpit mode during the lift and with the loaded convoy. The default exterior scenario completed its assertions but logged two leaked instances and one resource at shutdown on the first run. A verbose rerun and a second normal run exited cleanly. The cause remains unconfirmed.
