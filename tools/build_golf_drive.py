"""Loopable, low-level electric motor with reduction gear harmonics."""
import math
import struct
import wave
from pathlib import Path

rate = 24000
samples = []
for i in range(2*rate):
    time = i/rate
    turn = math.tau*time
    phase = 116*turn + .017*math.sin(3*turn)
    motor = .42*math.sin(phase)+.36*math.sin(2*phase)+.08*math.sin(6*phase)
    reducer = (.08+.019*math.sin(7*turn))*math.sin(9*phase)
    samples.append(round(5200*(motor+reducer)))
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/golf_cart_drive.wav"),"wb") as stream:
    stream.setparams((1,2,rate,0,"NONE",""))
    stream.writeframes(struct.pack(f"<{len(samples)}h",*samples))
