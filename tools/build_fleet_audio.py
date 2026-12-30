"""Render fleet WAVs into a staging directory using Firing Order and FFmpeg."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import io
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import numpy as np
from scipy import signal
from scipy.io import wavfile

from build_dumper_engine import SOURCE_SHA256

# Original mix targets and non-combustion source stems. Never process a previous
# render recursively. Keep historical filenames for saved paths and import UIDs.
BASE = '672d01963e526cf6be3ecd30f5c5ef80a7d50082'
# One-based Firing Order preset, RPM and pedal percentage. Fictional tuning.
BANK = {
    'atv_recorded_engine': (29, 2400, 29),
    'aventaro_recorded_engine': (5, 2160, 32),
    'bmv_patrol_recorded_engine': (8, 1560, 26),
    'bulldozer_recorded_engine': (16, 1080, 62),
    'bwm_y5_recorded_engine': (8, 1440, 32),
    'chevray_g20_recorded_engine': (1, 1200, 23),
    'city_bus_engine': (16, 960, 33),
    'combine_diesel': (16, 1440, 48),
    'crawler_excavator_diesel': (16, 1320, 51),
    'dumper_diesel': (16, 1200, 38),
    'farm_tractor_recorded_engine': (16, 1080, 41),
    'ferry_marine_diesel': (16, 960, 55),
    'foord_t_recorded_engine': (23, 1080, 22),
    'gullwing_recorded_engine': (8, 1680, 33),
    'harly_twin': (13, 1440, 32),
    'heavy_recovery_recorded_engine': (16, 1200, 54),
    'hooklift_truck_recorded_engine': (16, 1080, 35),
    'ice_cream_van_recorded_engine': (20, 1440, 22),
    'kadett_recorded_engine': (23, 1560, 25),
    'loader_diesel': (16, 1320, 37),
    'maybar_recorded_engine': (5, 1320, 23),
    'mini_recorded_engine': (10, 1680, 24),
    'monster_recorded_engine': (2, 1800, 47),
    'moped_engine': (15, 2520, 19),
    'mower_recorded_engine': (15, 2760, 31),
    'outboard': (10, 2160, 28),
    'peterbild_recorded_engine': (16, 960, 44),
    'police_boat_outboards': (26, 2280, 36),
    'police_motorcycle_engine': (14, 2880, 22),
    'porsje_911_recorded_engine': (7, 1920, 31),
    'porsje_917_recorded_engine': (25, 2760, 43),
    'pusch_dakotta_recorded_engine': (15, 2280, 24),
    'raggarbil_recorded_engine': (1, 1080, 32),
    'rally_coupe_recorded_engine': (9, 2040, 39),
    'saav_97_recorded_engine': (11, 1680, 26),
    'service_van_diesel': (20, 1440, 34),
    'snowmobile_recorded_engine': (15, 3120, 43),
    'sport_sedan_recorded_engine': (8, 1800, 35),
    'sprintera_recorded_engine': (20, 1560, 38),
    'street_sweeper_recorded_engine': (20, 1680, 45),
    'suv_engine': (26, 1440, 26),
    'tandem_diesel': (20, 1200, 38),
    'taxi_recorded_engine': (22, 1440, 21),
    'track_coupe_engine': (3, 2280, 35),
    'track_coupe_recorded_engine': (3, 2400, 40),
    'performance_4x4_v8': (1, 1560, 40),
    'motocross_single': (15, 3360, 35),
    'trail_buggy_twin': (29, 2640, 37),
    'muscle_coupe_v8': (1, 1320, 44),
    'classic_pickup_v8': (1, 1200, 33),
    'trail_suv_v6': (26, 1680, 25),
    'grand_tourer_v12': (5, 1560, 25),
    'stainless_coupe_v6': (26, 1440, 19),
    'tractor_diesel': (20, 1320, 52),
    'tuk_tuk_single': (15, 2040, 22),
    'volvo_241_recorded_engine': (10, 1320, 28),
    'volvo_police_recorded_engine': (9, 1560, 30),
    'warehouse_truck_diesel': (16, 1200, 32),
    'wheel_loader_recorded_engine': (16, 1440, 40),
    'willis_jip_recorded_engine': (23, 1320, 34),
}
for stem in ('electric_drive electric_pickup_drive golf_cart_drive scooter_drive '
             'shopping_trike_drive warehouse_forklift_electric tram_rolling '
             'medical_helicopter_rotor police_helicopter_rotor').split():
    BANK[stem] = (0, 0, 0)
for event in ('starter', 'shutdown'):
    for kind, preset in [('car', 10), ('diesel', 16), ('small', 13)]:
        BANK[f'{event}_{kind}'] = (preset, 0, 0)


def loudness(samples, rate):
    result = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-f', 'f32le',
                             '-ar', str(rate), '-ac', '1', '-i', '-', '-af', 'ebur128',
                             '-f', 'null', '-'], input=samples.astype('<f4').tobytes(),
                            stderr=subprocess.PIPE, check=True)
    return float(re.findall(rb'I:\s+(-?[\d.]+) LUFS', result.stderr)[-1])


def render(folder, binary, name):
    preset, rpm, pedal = BANK[name]
    # Match the duration and loudness of a related vehicle for new engine loops.
    source = {
        'classic_pickup_v8': 'raggarbil_recorded_engine',
        'trail_suv_v6': 'bwm_y5_recorded_engine',
        'grand_tourer_v12': 'bwm_y5_recorded_engine',
        'stainless_coupe_v6': 'bwm_y5_recorded_engine',
        'tandem_diesel': 'tractor_diesel',
        'tuk_tuk_single': 'pusch_dakotta_recorded_engine',
        'performance_4x4_v8': 'bwm_y5_recorded_engine',
        'motocross_single': 'pusch_dakotta_recorded_engine',
        'trail_buggy_twin': 'atv_recorded_engine',
        'muscle_coupe_v8': 'raggarbil_recorded_engine',
    }.get(name, name)
    raw = subprocess.check_output(['git', 'show', f'{BASE}:audio/{source}.wav'])
    rate, pcm = wavfile.read(io.BytesIO(raw))
    original = pcm.astype(float) / 32768
    target = loudness(original, rate)
    mode = name.split('_')[0] if not rpm and preset else 'loop'
    feed = b''
    if not preset:
        feed = signal.resample_poly(original, 96000, rate, padtype='wrap').astype('<f4').tobytes()
        rpm = len(feed) // 4
    data = subprocess.check_output([binary, str(preset), str(rpm), str(pedal / 100), mode], input=feed)
    mono = np.frombuffer(data, dtype='<f4').reshape(-1, 2).mean(axis=1, dtype=float)
    mono = signal.resample_poly(mono, rate, 48000)
    mono = signal.sosfilt(signal.butter(2, 32, 'highpass', fs=rate, output='sos'), mono)
    if mode == 'loop':
        # Align an integer number of firing cycles with the original duration.
        size = round(round(len(pcm) * rpm / (120 * rate)) * 120 * rate / rpm) if preset else len(pcm)
        fade = min(rate // 3, size // 3)
        clip = mono[4*rate:4*rate+size].copy()
        weight = np.sin(np.linspace(0, np.pi / 2, fade)) ** 2
        clip[:fade] = mono[4*rate+size:4*rate+size+fade] * (1-weight) + clip[:fade] * weight
        clip -= clip.mean()
        # Put the wrap at a quiet zero crossing for single-shot preview starts.
        clip = np.roll(clip, -np.argmin(np.abs(clip) + np.abs(np.roll(clip, 1))))
    else:
        clip = mono[:len(pcm)].copy()
        clip[:rate//200] *= np.linspace(0, 1, rate//200)
        clip[-rate//10:] *= np.linspace(1, 0, rate//10)
    clip *= 10 ** ((target - loudness(clip, rate)) / 20)
    if np.max(np.abs(clip)) > .94:
        clip = .94 * np.tanh(clip / .94)
        clip *= min(.96 / np.max(np.abs(clip)), 10 ** ((target - loudness(clip, rate)) / 20))
    if mode == 'loop' and not name.endswith(('_rotor', '_rolling')):
        # Preserve motor gain calibration. A smooth shelf trades bass against
        # upper harmonics without introducing a filter transient at the seam.
        spectrum = np.fft.rfft(clip)
        hz = np.fft.rfftfreq(len(clip), 1 / rate)
        shelf = hz**2 / (hz**2 + 180**2)
        low, high = -10, 10
        for _ in range(6):
            db = (low + high) / 2
            clip = np.fft.irfft(spectrum * 10**(db * shelf / 20), n=len(clip))
            clip *= np.std(original) / np.std(clip)
            if np.max(np.abs(clip)) > .96:
                clip = .92 * np.tanh(clip / .92)
                clip *= np.std(original) / np.std(clip)
            delta = loudness(clip, rate) - target
            if abs(delta) < .15:
                break
            if delta < 0:
                low = db
            else:
                high = db
        clip = np.roll(clip, -np.argmin(np.abs(clip) + np.abs(np.roll(clip, 1))))
    actual = loudness(clip, rate)
    assert np.isfinite(clip).all() and .001 < np.max(np.abs(clip)) < .98, name
    print(name, target, actual, round(np.max(np.abs(clip)), 3), flush=True)
    wavfile.write(folder / (name + '.wav'), rate, np.rint(clip * 32767).astype('<i2'))


def build(source, folder):
    if hashlib.sha256(source.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError('Expected the pinned Firing Order C++ source')
    folder.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        # Generalize the Studio input type so electric and rotor stems can use
        # its exterior microphone, ground reflections and level control too.
        header = source.read_text().replace('void render(Engine& e,', 'template<class T> void render(T& e,')
        Path(tmp, 'firing-order.cpp').write_text(header)
        binary = Path(tmp, 'render')
        subprocess.run(['g++', '-std=c++17', '-O2', '-I', tmp, 'tools/fleet_audio.cpp',
                        '-o', binary], check=True)
        with ThreadPoolExecutor(6) as pool:
            list(pool.map(lambda name: render(folder, binary, name), BANK))


if __name__ == '__main__':
    build(Path(sys.argv[1]), Path(sys.argv[2]))
