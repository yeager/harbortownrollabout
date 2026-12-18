"""Generate short sneaker contacts for indoor floors, dry and wet pavement, puddles, grass, gravel, timber and packed snow."""

import math
from pathlib import Path
import random
import struct
import wave

RATE = 24000
OUTPUT = Path(__file__).resolve().parents[1] / "audio"


def contact(time, decay, attack):
    if time < 0:
        return 0
    return (1 - math.exp(-time / attack)) * math.exp(-time / decay)


def render(surface, take):
    rng = random.Random(731 + take + 100 * (surface == "snow"))
    snow = surface == "snow"
    duration = .28 if snow else .22
    toe_delay = rng.uniform(.043, .067)
    heel_frequency = rng.uniform(87, 115)
    low = mid = 0.0
    samples = []
    if surface == "puddle":
        drops = [(rng.uniform(.016, .15), rng.uniform(530, 2650)) for _ in range(18)]
    if surface == "gravel":
        # Separate clusters of stones shifting under the heel and toe.
        stones = [(strike + rng.expovariate(33), rng.uniform(530, 3600), rng.uniform(.03, .115))
                  for strike in (0, toe_delay) for _ in range(32)]
    for frame in range(round(duration * RATE)):
        time = frame / RATE
        noise = rng.uniform(-1, 1)
        low += .065 * (noise - low)
        mid += .25 * (noise - mid)
        heel = contact(time, .046 if snow else .023, .003)
        toe = contact(time - toe_delay, .047 if snow else .027, .009)
        body = math.sin(math.tau * heel_frequency * time) * heel * (.11 if snow else .21)
        if surface == "puddle":
            spray = contact(time, .049, .004) + .64 * contact(time-toe_delay, .032, .003)
            texture = (.52 * mid + .12 * (noise - mid)) * spray
            for onset, frequency in drops:
                age = time - onset
                if 0 <= age < .06:
                    phase = math.tau * frequency * age * (1 + 6 * age)
                    texture += .049 * math.sin(phase) * contact(age, .009, .0006)
        elif surface == "wet":
            # Thin water film squeezed out at heel strike and toe-off.
            squeeze = contact(time, .026, .002) + .74*contact(time-toe_delay, .041, .005)
            texture = (.29*low + .22*(mid-low)) * (heel + .7*toe)
            texture += (.12*(noise-mid) + .11*mid)*squeeze
            body *= .84
        elif surface == "gravel":
            texture = (.52*mid + .11*noise) * (heel + .82*toe)
            for onset, frequency, level in stones:
                age = time - onset
                if 0 <= age < .035:
                    texture += level * math.sin(math.tau*frequency*age) * contact(age, .005, .0003)
        elif surface == "grass":
            body *= .34
            rustle = (mid - low)*.38 + (noise - mid)*rng.uniform(.015, .09)
            texture = (.52*low + rustle) * (heel + .83*toe)
            texture += .20*rustle*contact(time-toe_delay, .066, .014)
        elif surface == "indoor":
            # A firm sole on a smooth floor, with a second, softer toe contact.
            tap = contact(time, .012, .0006) + .58*contact(time-toe_delay, .013, .001)
            texture = (.31*mid + .14*noise) * tap
            body += .11*math.sin(math.tau*heel_frequency*3.4*time)*tap
        elif surface == "timber":
            # Board resonance after the heel strike, followed by a softer toe tap.
            body = 0.0
            for age, gain in [(time, 1.0), (time-toe_delay, .47)]:
                if age >= 0:
                    phase = math.tau * heel_frequency * age
                    body += gain * (.29*math.sin(1.43*phase) + .16*math.sin(3.21*phase)
                                    + .08*math.sin(6.52*phase)) * contact(age, .041, .001)
            texture = (.2*mid + .07*noise) * (heel + .55*toe)
        elif snow:
            compression = .64 * low + .29 * (mid - low)
            grains = (noise - mid) * (.19 if rng.random() < .16 else .045)
            texture = (compression + grains) * (heel + .79 * toe)
        else:
            texture = (.32 * low + .21 * (mid - low)) * (heel + .7 * toe)
            texture += .055 * (noise - mid) * (heel + toe)
        tail = max(0, min(1, (duration - time) / .036))
        samples.append((body + texture) * tail)
    if surface == "indoor":
        # Short wall and ceiling reflections baked into the sample.
        direct = samples.copy()
        for delay, gain in [(.012, .22), (.021, .16), (.034, .13), (.051, .09), (.073, .05)]:
            lag = round(delay * RATE)
            for i in range(lag, len(samples)):
                samples[i] += direct[i-lag] * gain
    scale = .66 / max(abs(sample) for sample in samples)
    return struct.pack(f"<{len(samples)}h", *(round(sample * scale * 32767) for sample in samples))


for surface in ("pavement", "snow", "timber", "grass", "puddle", "gravel", "indoor", "wet"):
    for take in range(1, 5):
        with wave.open(str(OUTPUT / f"shoe_{surface}_{take}.wav"), "wb") as audio:
            audio.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            audio.writeframes(render(surface, take))
