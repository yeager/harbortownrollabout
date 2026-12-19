"""Generate close-range flask, toy, trainer and woven mat sounds for walking quests."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def save(name, signal):
    path = Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")
    signal[-240:] *= np.linspace(1, 0, 240)
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(signal * (22000 / np.max(abs(signal)))).astype("<i2").tobytes())


def flask(pickup):
    rng = np.random.default_rng(108 if pickup else 109)
    t = np.arange(11520) / RATE
    noise = rng.normal(size=t.size)
    grip = np.convolve(noise, np.ones(14)/14, mode="same")
    signal = grip * np.sin(np.pi*t/.48)**3
    # Shorter decay as the receiving hand damps the steel lid.
    for at, level in ([(.018, 1), (.081, .48)] if pickup else [(.107, .52), (.182, .9)]):
        age = np.maximum(0, t-at)
        strike = (1-np.exp(-3000*age)) * level
        signal += strike * (grip + .4*np.sin(2*np.pi*159*age)) * np.exp(-74*age)
        for hz, gain, decay in [(714,.46,22), (1189,.37,15), (2164,.21,30), (3380,.09,45)]:
            signal += strike * gain * np.sin(2*np.pi*hz*age) * np.exp(-decay*age*(1 if pickup else 2))
    return signal


def mat():
    rng = np.random.default_rng(110)
    t = np.arange(18000) / RATE
    noise = rng.normal(size=t.size)
    cloth = np.convolve(noise, np.ones(9)/9, mode="same")
    cloth -= np.convolve(noise, np.ones(55)/55, mode="same")
    signal = .18 * cloth * np.sin(np.pi*t/.75)**2
    for at in [.09, .27, .42, .54, .63]:
        age = np.maximum(0, t-at)
        flap = np.sin(2*np.pi*age*(93+420*age))
        signal += (cloth + .21*flap) * (1-np.exp(-130*age)) * np.exp(-24*age)
    return signal


def rabbit(pickup):
    rng = np.random.default_rng(111 if pickup else 112)
    t = np.arange(8400) / RATE
    noise = rng.normal(size=t.size)
    rub = np.convolve(noise, np.ones(7)/7, mode="same")
    # Fingers brush the moulded ears. The base rocks once on the wooden counter.
    signal = rub * .27 * np.sin(np.pi*t/.35)**4
    taps = [(.04, .56), (.097, .29)] if pickup else [(.122, 1), (.168, .35)]
    for at, level in taps:
        age = np.maximum(0, t-at)
        strike = level * (1-np.exp(-4200*age))
        signal += strike * .44 * noise * np.exp(-250*age)
        for hz, gain in [(811, .39), (1524, .26), (2598, .14)]:
            signal += strike * gain * np.sin(2*np.pi*hz*age) * np.exp(-(128 if pickup else 74)*age)
        if not pickup:
            signal += strike * .57 * np.sin(2*np.pi*213*age) * np.exp(-51*age)
    return signal


def trainer(pickup):
    rng = np.random.default_rng(113 if pickup else 114)
    t = np.arange(11040) / RATE
    noise = rng.normal(size=t.size)
    sole = np.convolve(noise, np.ones(21)/21, mode="same")
    cloth = np.convolve(noise, np.ones(6)/6, mode="same") - sole
    # Rubber dragging off the pavement, then laces brushing the upper.
    if pickup:
        slide = np.sin(np.pi * np.minimum(t / .19, 1))**2
        signal = slide * (sole + .32 * cloth + .07 * np.sin(2*np.pi*t*(390+710*t)))
        for at in (.16, .21, .29):
            signal += .32 * cloth * np.exp(-((t-at)/.026)**2)
    else:
        signal = .42 * cloth * np.sin(np.pi * np.minimum(t / .22, 1))**2
        # The heel lands first and the toe follows.
        for at, level in [(.22, 1), (.31, .45)]:
            age = np.maximum(0, t-at)
            thud = np.sin(2*np.pi*age*(142-190*age))
            signal += level * (sole + .52*thud) * (1-np.exp(-950*age)) * np.exp(-41*age)
    return signal


if __name__ == "__main__":
    save("flask_pickup", flask(True))
    save("flask_return", flask(False))
    save("picnic_mat", mat())
    save("rabbit_pickup", rabbit(True))
    save("rabbit_counter", rabbit(False))
    save("trainer_pickup", trainer(True))
    save("trainer_return", trainer(False))
