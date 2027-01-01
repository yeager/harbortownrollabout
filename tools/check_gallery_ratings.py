"""Check selectable vehicle ratings, assembled scene scores and review links."""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def constant(file, key):
    source = (ROOT / "scripts" / file).read_text(encoding="utf-8")
    value = source.split(f"const {key} := ", 1)[1]
    return json.JSONDecoder().raw_decode(value.replace(",\n]", "\n]"))[0]


def report_range(group, scores):
    lowest = min(scores)
    print(f"{group} range {lowest}–{max(scores)} out of 100, {scores.count(lowest)} at the minimum.")


def check_scene_ratings(ledger):
    table = ledger.split("### Buildings, people and street furniture by weakest axis", 1)[1].split("###", 1)[0]
    subjects = {}
    reviews = {}
    for line in table.splitlines():
        if not line.startswith("| ["):
            continue
        row = line[2:].removesuffix(" |").split(" | ")
        name, path = re.findall(r"\[([^]]+)\]\(([^)#]+)", row[0])[0]
        axes = tuple(map(int, row[1:7]))
        if name in subjects or min(axes) < 0 or max(axes) > 100 or row[7] != f"**{min(axes)}/100**":
            raise ValueError(f"Duplicate or invalid scene rating for {name}")
        subjects[name] = axes
        reviews.setdefault(path, []).append(axes)
    if not subjects:
        raise ValueError("No assembled subjects in scorecard")
    museum = (ROOT / "environment/aviation_museum.gd").read_text(encoding="utf-8")
    exhibits = set(re.findall(r'^\s*_display\(\s*"([^"]+)"', museum, re.MULTILINE))
    if not exhibits or exhibits - subjects.keys():
        raise ValueError(f"Check aircraft display list and missing ratings: {sorted(exhibits - subjects.keys())}")
    for line in ledger.splitlines():
        if line.startswith("| [`") and "model-reviews/" in line and "**" in line:
            path = re.search(r"\((model-reviews/[^)#]+)", line)[1]
            score = int(re.search(r"\*\*(\d+)/100\*\*", line)[1])
            axes = tuple(map(int, re.findall(r"\b[SDCMLI](\d+)\b", line)))
            if not any(score == min(r) and (not axes or axes == r) for r in reviews.get(path, [])):
                raise ValueError(f"Inconsistent inventory score for {path}")
        if line.startswith("| [Villa ") and line not in table:
            name = line.split("]", 1)[0][3:]
            axes = tuple(map(int, line.split(" | ")[1:7]))
            if subjects.get(name) != axes or f"**{min(axes)}/100**" not in line:
                raise ValueError(f"Inconsistent inventory score for {name}")
    for link in set(re.findall(r"\((model-reviews/[^)]+)\)", ledger)):
        path, _, anchor = link.partition("#")
        review = ROOT / "docs" / path
        if not review.is_file():
            raise ValueError(f"Missing review {path}")
        if anchor:
            headings = re.findall(r"^#+ (.+)$", review.read_text(encoding="utf-8"), re.MULTILINE)
            if anchor not in {re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-") for h in headings}:
                raise ValueError(f"Missing review section {link}")
    report_range("Assembled subjects", [min(axes) for axes in subjects.values()])
    print(f"Checked {len(subjects)} assembled subjects, inventory scores and review links.")


def check_mesh_register():
    generated = subprocess.check_output(
        [sys.executable, ROOT / "tools/model_register.py"], cwd=ROOT, encoding="utf-8"
    )
    if generated != (ROOT / "docs/ModelRegister.md").read_text(encoding="utf-8"):
        raise ValueError(
            "Stale mesh register. Stage new mesh sources and run "
            "python3 tools/model_register.py > docs/ModelRegister.md"
        )
    print("Checked tracked mesh sources and geometry counts against the register.")


def check_fitted_ratings(ledger):
    files = subprocess.check_output(
        ["git", "ls-files", "-z", "--", "vehicle_bodies/*.glb"], cwd=ROOT, text=True
    ).split("\0")
    expected = [Path(name).stem for name in files if name]
    table = ledger.split("## Visual review\n", 1)[1].split("\n#", 1)[0]
    anchors = {re.sub(r"[^\w -]", "", title.lower()).replace(" ", "-")
               for title in re.findall(r"^#+ (.+)$", ledger, re.M)}
    scores = {}
    for line in table.splitlines():
        if not line.startswith("| ["):
            continue
        row = [cell.strip() for cell in line.strip("|").split("|")]
        link = re.fullmatch(r"\[([^]]+)\]\((https://.+|#.+)\)", row[0])
        if not link or len(row) != 9 or not row[8]:
            raise ValueError(f"Incomplete fitted review: {line}")
        name, reference = link.groups()
        if reference.startswith("#") and reference[1:] not in anchors:
            raise ValueError(f"Missing review section for {name}: {reference}")
        axes = tuple(map(int, row[1:7]))
        if name in scores or min(axes) < 0 or max(axes) > 100 or row[7] != str(min(axes)):
            raise ValueError(f"Duplicate or invalid fitted rating for {name}")
        scores[name] = min(axes)
    if sorted(scores) != sorted(expected):
        raise ValueError(f"Fitted review mismatch: {sorted(set(expected) ^ scores.keys())}")
    report_range(f"Fitted bodies ({len(scores)})", list(scores.values()))


def check():
    check_mesh_register()
    check_fitted_ratings((ROOT / "docs/model-reviews/local-bodies.md").read_text(encoding="utf-8"))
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
    check_scene_ratings(ledger)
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
    report_range("Gallery", list(scores.values()))
    print(f"Checked {len(rows)} gallery identities, six-axis minima, gaps and indexed scores.")


if __name__ == "__main__":
    check()
