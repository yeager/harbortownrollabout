"""Fill missing phone prompts from the project root using Piper, msgfmt and FFmpeg."""

import gettext
import hashlib
import io
import re
import subprocess
import wave
from pathlib import Path

sources = {
    "environment/heavy_recovery.gd": "WORKING TASKS",
    "environment/concrete_plant.gd": "TASKS",
    "environment/pancake_rescue.gd": "DRIVE RAISE FLIP TITLE",
    "environment/runaway_duck.gd": "SEARCH TOW",
    "environment/cushion_party.gd": "DRIVE JUMP",
    "environment/toy_recovery.gd": "DRIVE LOAD",
    "environment/snow_ice_cream.gd": "ORDER DIRECTIONS",
    "scripts/main.gd": "WORK_PROMPTS PATROL_PROMPTS DOCTOR_WAIT_FOR_AMBULANCE DOCTOR_AMBULANCE_ARRIVED EXCAVATOR_GRAVEL_TASK EXCAVATOR_GRAVEL_WAIT TIPPER_PREPARE CRATE_PICKUP CRATE_RETURN FLOUR_PICKUP FLOUR_ROUTE FIRE_TASKS MOTORCYCLE_PATROL_TASKS DOCTOR_RESPONSE_TASKS PETERBILD_FREIGHT_TASKS PORSJE_TRIAL_TASKS ELECTRIC_CHARGE_TASK MAYBAR_CHAUFFEUR_TASKS CITY_VACUUM_JOB VACUUM_JOB DOZER_SNOW_JOB TIPPER_TASKS LOADER_GRAVEL_LOAD LOADER_GRAVEL_UNLOAD MOWING_JOB MILLING_JOB SCHOOL_PLOUGH_JOB",
    "environment/container_jobs.gd": "COLLECT DELIVER LOAD UNLOAD TITLE",
    "environment/bucket_truck_jobs.gd": "DRIVE RAISE WORK TITLE",
    "environment/hooklift_jobs.gd": "TASKS BLOCKED",
}
langs = "sv en de es fi fr nb".split()

jobs = []
for file, keys in sources.items():
    s = Path(file).read_text()
    for key in keys.split():
        m = re.search(r"^const " + key + r' := (\[[^\]]+\]|"[^"]+")', s, re.M)
        if not m:
            raise ValueError(key)
        for job in re.findall('"([^"]+)"', m[1]):
            if job != "Gravel delivered." and job not in jobs:
                jobs.append(job)


def target(l, j):
    return Path("audio/dispatch") / (
        l + "_" + hashlib.md5(j.encode()).hexdigest() + ".ogg"
    )


units = {
    "sv": ("tjugofem kilometer i timmen", "åttio procent"),
    "en": ("twenty five kilometres per hour", "eighty percent"),
    "de": ("fünfundzwanzig Kilometer pro Stunde", "achtzig Prozent"),
    "fi": ("kaksikymmentäviisi kilometriä tunnissa", "kahdeksankymmentä prosenttia"),
    "es": ("veinticinco kilómetros por hora", "ochenta por ciento"),
    "fr": ("vingt-cinq kilomètres par heure", "quatre-vingts pour cent"),
    "nb": ("tjuefem kilometer i timen", "åtti prosent"),
}


def write_clip(voice, line, path):
    buf = io.BytesIO()
    with wave.open(buf, "wb") as out:
        voice.synthesize_wav(line, out)
    data = subprocess.check_output(
        [
            "ffmpeg",
            "-loglevel",
            "error",
            "-i",
            "pipe:0",
            "-af",
            "loudnorm=I=-17:TP=-2:LRA=7",
            "-ar",
            "22050",
            "-ac",
            "1",
            "-c:a",
            "libvorbis",
            "-q:a",
            "4",
            "-f",
            "ogg",
            "pipe:1",
        ],
        input=buf.getvalue(),
    )
    with path.open("xb") as clip:
        clip.write(data)
    print(path, line)


def generate():
    from piper import PiperVoice
    import ast

    stations = ast.literal_eval(
        re.search(
            r"^const STATION_NAMES := (.+)$", Path("scripts/tram.gd").read_text(), re.M
        )[1]
    )
    bus_stops = ast.literal_eval(
        re.search(
            r"^const BUS_STOP_NAMES := (.+)$", Path("scripts/main.gd").read_text(), re.M
        )[1]
    )
    for l in langs:
        missing = [j for j in jobs if not target(l, j).exists()]
        intro = Path(f"audio/voices/{l}_tram_next.ogg")
        names = {
            Path(f"audio/voices/sv_tram_stop_{i}.ogg"): name
            for i, name in enumerate(stations)
            if l == "sv"
        }
        # Västra torget shares the tram recording. Sickla udde keeps its Swedish name.
        for i, stop in enumerate(bus_stops):
            if stop == "VÄSTRA TORGET" or (stop == "SICKLA UDDE" and l != "sv"):
                continue
            names[Path(f"audio/voices/{l}_bus_stop_{i}.ogg")] = stop
        if not missing and intro.exists() and all(path.exists() for path in names):
            continue
        catalog = (
            gettext.NullTranslations()
            if l == "en"
            else gettext.GNUTranslations(
                io.BytesIO(
                    subprocess.check_output(["msgfmt", "-o", "-", f"l10n/{l}.po"])
                )
            )
        )
        prefix = "no" if l == "nb" else l
        (model,) = (Path.home() / ".local/share/axel-fordon/voices").glob(
            prefix + "_*-medium.onnx"
        )
        voice = PiperVoice.load(model)
        if not intro.exists():
            line = catalog.gettext("Next stop: %s").split("%s")[0].rstrip(" :")
            write_clip(voice, line, intro)
        for path, name in names.items():
            if not path.exists():
                if name in bus_stops:
                    name = (
                        catalog.gettext(name)
                        .capitalize()
                        .replace("harbor town", "Harbor Town")
                    )
                write_clip(voice, name, path)
        for job in missing:
            line = catalog.gettext(job)
            if l != "en" and line == job:
                raise ValueError((l, job))
            speed, percent = units[l]
            line = (
                re.sub("25 km/[ht]", speed, line)
                .replace("80 %", percent)
                .replace("80%", percent)
            )
            write_clip(voice, line, target(l, job))


if __name__ == "__main__":
    generate()
