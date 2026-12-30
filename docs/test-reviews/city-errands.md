# Calls from around town

The Family estate, Golf cart and ten everyday cars rotate three two-stop errands. The first call comes after 60 seconds of eligible driving. Existing vehicle calls now use the same interval. A pending call waits for a decision. Declining advances the rotation without starting navigation or charging a penalty. A completed delivery pays ten points and ten coins. Changing the route or car cancels a delivery.

[Swedish in-game captures](../verification/city-errands.jpg) show the incoming call, choice, pickup and delivery. The phone uses the existing ringtone and written requests. No new caller voices or cargo models were added.

## Verification

- Pinned Godot NG 26443087b on Linux. The city_errands scenario checked the first decline, three rotating offers, moving through a stop, partial progress, one checkpoint resume after pickup, exact rewards, repeat update and cancellation from the first everyday car.
- The job_call, monster_course and tablet_controls (with --tablet-controls) scenarios passed. The localization check passed across the six catalogs with 1,326 translated entries each.
- Compatibility rendering with llvmpipe at 960 × 760. Three requests in seven locales wrapped within six lines and kept the decline button within the phone viewport. The Swedish delivery showed the reward. The test advanced the call timer and placed the car at the stops. Full manual drives, native tablet hardware and voice recordings are outside these results.
