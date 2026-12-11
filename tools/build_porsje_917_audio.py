"""Original synthesized racing loop; no recordings or third-party audio.
Six firing pulses per revolution suggest a twelve-cylinder four-stroke engine.
This is a fictional game sound, not an authentic recording of a Porsche engine.
"""
from pathlib import Path
import math
import random
import wave
import struct
ROOT=Path(__file__).resolve().parents[1]
RATE=44100
SECONDS=2
rng=random.Random(917)
# Integral cycles throughout the two-second buffer make the tonal loop periodic.
values=[]
for i in range(RATE*SECONDS):
    t=i/RATE
    modulation=1+.09*math.sin(math.tau*14*t)+.035*math.sin(math.tau*28*t)
    tone=sum(math.sin(math.tau*84*k*t+.11*k)/(k**1.05) for k in range(1,19))
    deep=.65*math.sin(math.tau*42*t)+.20*math.sin(math.tau*28*t)
    values.append(math.tanh((tone*modulation+deep)*.72))
# A crossfaded deterministic noise bed adds combustion texture without a seam.
noise=[rng.uniform(-1,1) for _ in values]
edge=2205
for i in range(edge):
    f=i/edge
    mixed=noise[i]*f+noise[-edge+i]*(1-f)
    noise[i]=mixed
    noise[-edge+i]=mixed
for i in range(len(values)):
    values[i]+=.035*noise[i]
rms=math.sqrt(sum(v*v for v in values)/len(values))
gain=10**(-16/20)/rms
values=[v*gain for v in values]
peak=max(abs(v) for v in values)
assert peak<.95
out=ROOT/'audio/porsje_917_engine.wav'
with wave.open(str(out),'wb') as audio:
    audio.setparams((1,2,RATE,0,'NONE','not compressed'))
    audio.writeframes(b''.join(struct.pack('<h',round(v*32767)) for v in values))
print(f'{out.name}: original mono loop, {SECONDS}s, RMS -16 dBFS, peak {20*math.log10(peak):.2f} dBFS')
