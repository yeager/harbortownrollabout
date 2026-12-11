"""Synthesize periodic electric motors for work and road vehicles."""

import math
from pathlib import Path
import struct
import wave

RATE = 44100
FRAMES = RATE * 2
AUDIO = Path(__file__).resolve().parents[1] / "audio"

def write_loop(name, fundamental, hum_weights, switching_tones, flutter_hz, flutter_depth):
    samples = []
    for frame in range(FRAMES):
        angle = math.tau * frame / RATE
        hum = sum(weight * math.sin(fundamental * harmonic * angle)
                  for harmonic, weight in enumerate(hum_weights, start=1))
        switching = sum(weight * math.sin(hz * angle) for hz, weight in switching_tones)
        samples.append(hum + switching * (1 + flutter_depth * math.sin(flutter_hz * angle)))

    rms = math.sqrt(sum(sample ** 2 for sample in samples) / FRAMES)
    gain = 10 ** (-24 / 20) / rms
    pcm = [round(sample * gain * 32767) for sample in samples]
    with wave.open(str(AUDIO / name), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{FRAMES}h", *pcm))


if __name__ == "__main__":
    write_loop("warehouse_forklift_electric.wav", 49, (.50, .25),
               ((392, .17), (588, .08)), 11, .20)
    write_loop("electric_pickup_drive.wav", 71, (.53, .24, .085),
               ((426, .18), (639, .075), (923, .035)), 8.5, .15)
    write_loop("shopping_trike_drive.wav", 149, (.35, .29, .12),
               ((745, .25), (1043, .11)), 13, .22)
    write_loop("scooter_drive.wav", 227, (.45, .23),
               ((1135, .23), (1816, .09)), 17.5, .13)
