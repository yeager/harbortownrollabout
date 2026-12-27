# Central junction bumper release

On 687a9ed3 the continuous parcel trip with vehicle 44 and seed 2 stopped at x = −3.975292, z = 2.35 before the pickup. Both turning vehicles requested forward motion. A trace of the swept turn check showed that the player blocked the A-tractor, which blocked the compact. Neither signal nor queue braking was active. A tighter turn and holding the compact back both failed in isolated trials. Keep the routes and traffic collision checks intact.

After a second low-speed front contact during the existing three-second yield window, a player pressing forward against a stopped, angled vehicle inside a junction receives a small rebound. The normal reverse collision checks run on the next step. Limit the impulse to 1.2 m/s and estimate a 30 cm coast per tap from the current acceleration and mass response. This is not a distance guarantee if conditions change. Brake input during rebound slows the vehicle instead of selecting reverse. Assisted stops with crashes disabled, semitrailers and recovery vehicles are excluded.

## AMD Linux checks

Pinned Godot NG 26443087b with separate fresh profiles. The unchanged parcel_trip test with arguments 44 2 --trace completed all three receipts and awarded 30 coins. The new junction_bumper_release test ran 540 steps at 60 Hz with no reverse input. The car reached x = 7.663057, with a minimum speed of −1.2 m/s, 0.851 m total backward movement across several contacts and zero sampled overlap with visible city traffic. At the exit, a separate 60-step held-brake test replayed that rebound velocity and stopped without reversing. Four 1280 × 720 Compatibility captures from above showed both turning cars and the player clearing the intersection.

Also passed bumper_contact, bakery_contact_release, low_speed_steering_release, traffic_turn_body, traffic_network_contacts, junction_queue and crash_tow. All six localization catalogs have 1,306 translated messages. No Windows or FPS claim.
