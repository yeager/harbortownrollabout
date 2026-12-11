# Current local time, 2026-12-11

The default time mode now follows the device's local wall clock. Day, Night and the accelerated Day and night cycle remain manual choices; existing explicit saved choices are preserved. Returning to Current time samples the clock immediately. Subsequent samples occur at most once per second, rather than issuing an OS-clock call every frame. Sun position, night lighting and analogue clocks use the sampled phase. Morning flour deliveries also recognize the real-time mode.

The settings label is translated into all six non-English catalogs (1,043 translated messages each). [Godot Time API](https://docs.godotengine.org/en/latest/classes/class_time.html#class-time-method-get-time-dict-from-system) confirms the explicit `false` argument returns local time.

Fresh-data Godot 4.8 RC 2 verification: `tests/system_time.gd` passed headless and graphical Compatibility, covering actual local time, noon/midnight/dawn/dusk, non-accelerated clock behavior, sample throttling, manual choices, saved preferences and all seven languages. `tests/weather_transition.gd` passed its existing day/night, seasonal, lamp and weather assertions. The [Swedish settings image](../verification/system-time-settings-20261211.jpg) was inspected with all four choices visible.

This completes the time-setting request; the broader release reconciliation and newly requested vehicle models remain active.
