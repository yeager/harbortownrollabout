# Concrete pump pose updates

While driving, the game already bypasses the boom. During a pour the operator often holds the same aim for several seconds. The controller now updates input and deployment first, then skips transform writes if deployment, slew and all four trim angles are unchanged. Only the first 30 percent of travel affects the jack legs. Concrete flow, audio and mission logic remain independent.

Pinned Linux Godot NG against 1ba43e37, headless. Four blocks per variant in ABBA BAAB order. Each block started folded and ran twenty 640-step cycles at 60 Hz with the boom active for the first 475 steps and no steering input. Mean microseconds per advance fell from 4.39 to 1.58. This measures the controller alone, with no inference about overall FPS or Windows.

[Eight poses](../verification/pump-steady.jpg) from the Linux Compatibility renderer on llvmpipe matched the baseline pixel for pixel at steps 17, 100, 310, 316, 365, 430, 569 and 675. The local transforms of 25 moving parts matched within Godot tolerance at all 700 steps including direct slew changes, manual trim, retraction and redeployment. The intermediate upright pose extends above the crop. The assisted work test covers input after holding steady, jack travel, hose alignment and concrete delivery.
