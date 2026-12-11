"""Synthesize two seamless six-cylinder diesel loops for the work trucks."""

import math
import struct
import wave
from pathlib import Path

RATE = 24000
DURATION = 2
TARGET_RMS = 10 ** (-17 / 20)
AUDIO = Path(__file__).resolve().parents[1] / "audio"


def render(name, firing_rate, harmonics, whine_rate, whine_level):
    samples = []
    for frame in range(RATE * DURATION):
        time = frame / RATE
        crank = math.tau * firing_rate * time
        exhaust = sum(
            weight * math.sin(order * crank - .19 * order)
            for order, weight in enumerate(harmonics, start=1)
        )
        unevenness = .88 + .12 * math.cos(crank / 3)
        injector = .023 * math.sin(9 * crank + .7 * math.sin(crank / 3))
        turbo = whine_level * math.sin(math.tau * whine_rate * time + .18 * math.sin(crank))
        samples.append(unevenness * exhaust + injector + turbo)
    rms = math.sqrt(sum(sample * sample for sample in samples) / len(samples))
    gain = 32767 * TARGET_RMS / rms
    pcm = [round(sample * gain) for sample in samples]
    with wave.open(str(AUDIO / f"{name}_engine.wav"), "wb") as target:
        target.setparams((1, 2, RATE, 0, "NONE", ""))
        target.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))


render("hooklift_truck", 63, (.38, .43, .23, .14, .09, .04), 630, .036)
render("heavy_recovery", 48, (.62, .35, .19, .10, .055, .025), 432, .017)
