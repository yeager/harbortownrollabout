# Pickup reversing controls

The old pedal-relative stack intersected the projected monitor at 960 × 600, 1280 × 720 and 800 × 600. Anchor its lower edge at 51.5% of viewport height with four logical pixels between actions. Move the radio card beside the headlight button when their rectangles intersect. The camera test checks exact restoration of the exterior and interior button rectangles across two switches because their vertical order depends on radio visibility.

Pinned Godot NG 26443087b on Linux passed traffic_camera_range headless and in Compatibility with an additional frame capture on each layout. The [large text captures](../verification/pickup-controls.jpg) show 1280 × 720 and 1600 × 720 above 800 × 600 and 960 × 600. Normal text also passed. The checks cover the three right-side buttons. The original centre keyboard guide could still cover the lower corner of the monitor.

## Keyboard guide

The pickup cockpit now reserves space left of the monitor using the viewport height so the inset follows the projection on wide screens. The guide keeps three columns where possible and switches to two when large text would crowd the wheel. The layout stays fixed when reverse engages.

Pinned Linux Godot NG passed traffic_camera_range headless and in Compatibility with an extra capture frame. The test checks at least eight logical pixels of horizontal clearance from every projected screen corner, at least 142 logical pixels on the wheel side and an unchanged guide rectangle after shifting. [Rendered comparison](../verification/pickup-guide.jpg) shows normal and large text at 800 × 600, 960 × 600, 1280 × 720, 1600 × 720 and 1920 × 600. Coverage is for the default forward cockpit view.
