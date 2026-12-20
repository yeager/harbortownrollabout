"""Build five unlit birthday cake candles with Bob."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    candles = import_assembly("cake_candles.pipe", "Candle1", 10, {})
    candles.name = "Birthday cake candles"
    save_assembly(candles, "CakeCandles", "cake_candles.glb")
