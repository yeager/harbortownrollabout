"""Create three distinct, gentle loopable siren tones for the game."""
import math
import struct
import wave
from pathlib import Path

RATE = 24000

def render(path: Path, duration: float, phase_model, amplitude_model):
    frames = bytearray()
    for i in range(int(RATE * duration)):
        t = i / RATE
        phase_cycles = phase_model(t)
        amplitude = amplitude_model(t)
        phase = math.tau * phase_cycles
        sample = amplitude * (math.sin(phase) + 0.18 * math.sin(phase * 2 + 0.2) + 0.12 * math.sin(phase * 3 + 0.6))
        frames.extend(struct.pack("<h", max(-32767, min(32767, int(sample * 32767)))))
    with wave.open(str(path), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(frames)

def two_tone(t: float, interval: float, low: int, high: int) -> float:
    """Integrate a 12 ms smoothstep in pitch, including across the loop seam."""
    local = t % (2 * interval)
    phase = low * min(local, interval) + high * max(0, local - interval)
    # Each complete pair contains an integer number of cycles. The correction
    # to the abrupt switch vanishes at both ends of the transition.
    half = .006
    edge = round(local / interval)
    distance = local - edge * interval
    if abs(distance) < half:
        u = (distance + half) / (2 * half)
        integrated = 2 * half * (u**3 - .5 * u**4)
        jump = high - low if edge == 1 else low - high
        phase += jump * (integrated - max(0, distance))
    return phase + (high - low) * 3 * half / 16


def ambulance_phase(t: float) -> float:
    return two_tone(t, .5, 480, 620)


def police_phase(t: float) -> float:
    period = 0.8
    return 650 * t + 260 * period / math.tau * (1 - math.cos(math.tau * t / period))

def fire_phase(t: float) -> float:
    return two_tone(t, .8, 390, 540)


def suv_engine_phase(t: float) -> float:
    # A low, smooth V8 idle loop with enough harmonics to read as an engine.
    return 105 * t + 12 * 1.4 / math.tau * (1 - math.cos(math.tau * t / 1.4))

def suv_engine_gain(t: float) -> float:
    return 0.19 + 0.05 * (0.5 + 0.5 * math.sin(math.tau * t / 1.4))

def steady_gain(_t: float) -> float:
    return 0.30

def police_gain(t: float) -> float:
    return 0.24 + 0.06 * (0.5 + 0.5 * math.sin(math.tau * t / 0.2))

render(Path("audio/siren_ambulance.wav"), 4.0, ambulance_phase, steady_gain)
render(Path("audio/siren_police.wav"), 4.0, police_phase, police_gain)
render(Path("audio/siren_fire.wav"), 4.8, fire_phase, steady_gain)
render(Path("audio/suv_engine.wav"), 4.2, suv_engine_phase, suv_engine_gain)
print("Generated ambulance, police, and fire sirens plus a BWM Y5 N70i V8 idle loop.")
