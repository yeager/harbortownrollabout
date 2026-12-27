"""Cross-check the visual review ledger against the game's selectable vehicles."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def constant(file, key):
    source = (ROOT / "scripts" / file).read_text(encoding="utf-8")
    value = source.split(f"const {key} := ", 1)[1]
    return json.JSONDecoder().raw_decode(value.replace(",\n]", "\n]"))[0]


def check():
    names = constant("vehicle_labels.gd", "ROAD_NAMES")
    # The menu includes the bus route in the public label.
    main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
    names[constant("main.gd", "BUS")] = re.search(r'tile.text = "([^"]+)" if index == BUS', main)[1]
    split = constant("main.gd", "LEGACY_ROAD_COUNT")
    road = [(name, f"Road ID {i}") for i, name in enumerate(names)]
    extras = constant("vehicle_labels.gd", "EXTRA_NAMES")
    sites = constant("workplace_activities.gd", "ENTRIES")
    expected = road[:split] + [(name, f"Extra {i}") for i, name in enumerate(extras, 1)]
    expected += [(entry["name"], f'Site `{entry["id"]}`') for entry in sites] + road[split:]

    ledger = (ROOT / "docs/Modellbetyg.md").read_text(encoding="utf-8")
    table = ledger.split("### Provisional reference-backed vehicle ratings", 1)[1].split("###", 1)[0]
    scores = {}
    for line in table.splitlines():
        if not line.startswith("| ") or "**" not in line:
            continue
        row = line[2:].split(" | ")
        axes = [int(value) for value in row[1:7]]
        score = min(axes)
        if row[0] in scores or score < 0 or max(axes) > 100:
            raise ValueError(f"Duplicate or invalid rating for {row[0]}")
        if row[7:9] != [f"**{score}/100**", str(100 - score)]:
            raise ValueError(f"Incorrect minimum or gap for {row[0]}")
        scores[row[0]] = score

    index = ledger.split("### Gallery entries in actual menu order", 1)[1].split("\n## ", 1)[0]
    rows = [line[2:].split(" | ") for line in index.splitlines() if re.match(r"^\| \d+ \|", line)]
    if len(rows) != len(expected) or len(scores) != len(expected):
        raise ValueError(f"Expected {len(expected)} entries, found {len(rows)} slots and {len(scores)} ratings")
    for slot, ((name, identity), row) in enumerate(zip(expected, rows), 1):
        if row[:3] != [str(slot), name, identity] or not row[3].startswith(f"[Provisional {scores[name]}/100]"):
            raise ValueError(f"Check slot {slot} for {name} ({identity})")
    print(f"Checked {len(rows)} gallery identities, six-axis minima, gaps and indexed scores.")


if __name__ == "__main__":
    check()
