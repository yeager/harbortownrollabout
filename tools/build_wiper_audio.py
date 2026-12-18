"""Generate wet rubber friction and the short flex of a reversing blade."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(591)
rate = 24000
t = np.arange(2*rate)/rate
freq = np.fft.rfftfreq(len(t), 1/rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    layer = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/width)**2))
    return layer/layer.std()


def write(name, signal):
    pcm = np.round(signal*(20500/np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1]/"audio"/name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


film = band(815, 340)+.36*band(2620, 950)
rubber = band(212, 67)+.25*band(445, 55)
write("wiper_slide.wav", rubber+film*(.71+.055*band(14, 6)))
flex = np.minimum(t*220, 1)*np.exp(-t*36)
snap = np.sin(2*np.pi*(243*t-630*t*t))+.48*band(466, 173)
write("wiper_flex.wav", (flex*snap)[:rate//6])
