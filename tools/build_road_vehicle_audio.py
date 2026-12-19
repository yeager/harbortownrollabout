"""Generate fictional road audio from firing patterns and filtered noise."""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 24_000
AUDIO = Path(__file__).resolve().parents[1] / "audio"


def write_sound(name, samples, rms_db):
    rms = math.sqrt(sum(sample * sample for sample in samples) / len(samples))
    peak = max(abs(sample) for sample in samples)
    gain = min(32_767 * 10 ** (rms_db / 20) / rms, 30_000 / peak)
    pcm = [round(sample * gain) for sample in samples]
    with wave.open(str(AUDIO / f"{name}.wav"), "wb") as target:
        target.setparams((1, 2, RATE, 0, "NONE", ""))
        target.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))


def exhaust(name, firing_rate, weights, modulation, intake):
    samples = []
    for frame in range(2 * RATE):
        time = frame / RATE
        crank = math.tau * firing_rate * time
        wandering = modulation * math.sin(math.tau * 2 * time)
        pulse = sum(
            weight * math.sin(harmonic * (crank + wandering) - .21 * harmonic)
            for harmonic, weight in enumerate(weights, 1)
        )
        beat = .9 + .1 * math.cos(crank / 3)
        intake_note = intake * math.sin(7 * crank + .7 * math.sin(crank / 3))
        samples.append(beat * pulse + intake_note)
    write_sound(name, samples, -17)


def friction(name, duration, cutoff, resonance_hz, tonal_mix, release=None):
    randomizer = random.Random(37)
    low = high = 0.0
    samples = []
    for frame in range(round(RATE * duration)):
        time = frame / RATE
        noise = randomizer.uniform(-1, 1)
        low += cutoff * (noise - low)
        high += .48 * (noise - high)
        texture = high - low
        tone = math.sin(math.tau * resonance_hz * time + .65 * math.sin(math.tau * 5 * time))
        envelope = 1.0 if release is None else min(1.0, time / .035) * math.exp(-release * time)
        if release is not None:
            envelope *= min(1.0, (duration - time) / .09)
        samples.append(envelope * ((1 - tonal_mix) * texture + tonal_mix * tone))
    if release is None:
        # Keep the loop seam continuous without changing the level at the ends.
        blend = RATE // 25
        for index in range(blend):
            fraction = index / blend
            samples[index] = (1 - fraction) * samples[index - blend] + fraction * samples[index]
        del samples[-blend:]
    write_sound(name, samples, -23)


exhaust("compact_petrol_engine", 66, (.46, .38, .20, .10, .06), .035, .047)
exhaust("classic_petrol_engine", 39, (.64, .29, .20, .11, .055), .09, .021)
friction("excavator_hydraulics", 1.8, .14, 240, .065)
friction("ferry_propeller_wash", 2.4, .15, 53, .006)
friction("disc_brake", 1.2, .095, 460, .10)
friction("tire_slush", 1.3, .19, 170, .04)
friction("tire_heavy_scrub", 1.1, .085, 340, .20)
friction("tire_roll", 1.6, .055, 113, .028)
friction("tire_water_spray", 1.45, .26, 227, .008)

duration = .36
horn = []
for frame in range(round(RATE * duration)):
    time = frame / RATE
    envelope = min(1, time / .023, (duration - time) / .07)
    phase = math.tau * 510 * time
    horn.append(envelope * (.78 * math.sin(phase) + .19 * math.sin(2 * phase) + .08 * math.sin(3 * phase)))
write_sound("horn_police_motorcycle", horn, -19)


def electric_alert(name, frequencies, weights, modulation):
    samples = []
    for frame in range(2 * RATE):
        time = frame / RATE
        drift = .12 * math.sin(math.tau * 2 * time)
        tone = sum(
            weight * math.sin(math.tau * frequency * time + drift)
            for frequency, weight in zip(frequencies, weights)
        )
        envelope = 1.0 - modulation * (.5 - .5 * math.cos(math.tau * 2 * time))
        samples.append(envelope * tone)
    write_sound(name, samples, -22)


electric_alert("electric_low_speed_alert", (168, 336, 503, 672), (.37, .31, .18, .08), .08)
electric_alert("electric_reverse_alert", (240, 361, 480, 721), (.32, .20, .29, .10), .55)


def relay_click(name, frequencies, decay):
    randomizer = random.Random(13)
    samples = []
    for frame in range(RATE // 12):
        time = frame / RATE
        transient = randomizer.uniform(-1, 1) * math.exp(-1500 * time) * .28
        shell = sum(math.sin(math.tau * frequency * time) for frequency in frequencies) * math.exp(-decay * time)
        samples.append(min(1.0, time / .001) * (transient + .30 * shell))
    write_sound(name, samples, -26)


relay_click("indicator_relay_on", (480, 930, 1740), 95)
relay_click("indicator_relay_off", (380, 750, 1430), 112)


def beam_stalk():
    # The lever snaps into contact, then springs back against its plastic stop.
    samples = [0.] * round(.21 * RATE)
    rng = random.Random(570)
    for start, pitch, gain in [(0, 1, 1), (.014, 1.65, .25), (.122, .76, .68)]:
        for i in range(RATE // 12):
            t = i / RATE
            shell = sum(math.sin(math.tau * hz * pitch * t) for hz in (320, 637, 1310))
            tap = shell * .24 + rng.uniform(-1, 1) * .5 * math.exp(-350*t)
            samples[round(start * RATE) + i] += gain * tap * min(1., t*3100) * math.exp(-85*t)
    write_sound("beam_stalk", samples, -29)


beam_stalk()


def track_contact(name, links_per_second, metallic):
    randomizer = random.Random(19)
    duration = 2
    bed = 0.0
    samples = []
    for frame in range(RATE * duration):
        time = frame / RATE
        noise = randomizer.uniform(-1, 1)
        bed += .14 * (noise - bed)
        link_age = (time * links_per_second) % 1.0 / links_per_second
        link = min(link_age / .002, 1.0) * math.exp(-link_age * 140)
        ring = .65 * math.sin(math.tau * 420 * link_age) + .35 * math.sin(math.tau * 820 * link_age)
        samples.append(.45 * bed + link * (noise * .22 + ring * metallic))
    blend = RATE // 25
    for index in range(blend):
        fraction = index / blend
        samples[index] = (1 - fraction) * samples[index - blend] + fraction * samples[index]
    write_sound(name, samples[:-blend], -23)


track_contact("crawler_track_roll", 18, .66)
track_contact("snowmobile_track_roll", 32, .04)
