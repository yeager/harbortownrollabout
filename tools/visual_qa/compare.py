"""Measure registered vehicle silhouettes and retain a separate final view sheet."""
import argparse
import hashlib
import json
from pathlib import Path

import cv2 as cv
import numpy as np
from PIL import Image, ExifTags


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write(path, image):
    if not cv.imwrite(str(path), image):
        raise OSError(path)


def mask_for(photo, outline):
    # A traced seed is important when dark tyres touch a dark cast shadow.
    mask = np.zeros(photo.shape[:2], np.uint8)
    cv.fillPoly(mask, [np.int32(outline)], 255)
    band = np.ones((7, 7), np.uint8)
    labels = np.where(mask, cv.GC_PR_FGD, cv.GC_PR_BGD).astype(np.uint8)
    labels[cv.erode(mask, band) > 0] = cv.GC_FGD
    labels[cv.dilate(mask, band) == 0] = cv.GC_BGD
    cv.setRNGSeed(74)
    cv.grabCut(photo, labels, None, None, None, 3, cv.GC_INIT_WITH_MASK)
    return (labels & 1) * 255


def measure(ref, mask):
    if ref.shape != mask.shape or not ref.any() or not mask.any():
        raise ValueError("Both nonempty masks must use the locked resolution")
    edges = [m - cv.erode(m, np.ones((3, 3), np.uint8)) for m in (ref, mask)]
    distances = [cv.distanceTransform(255 - e, cv.DIST_L2, cv.DIST_MASK_PRECISE) for e in edges]
    errors = np.concatenate([distances[i][edges[1-i] > 0] for i in range(2)])
    return dict(iou=float(np.count_nonzero(ref & mask) / np.count_nonzero(ref | mask)),
                mean_px=float(errors.mean()), p95_px=float(np.percentile(errors, 95)),
                missing=int(np.count_nonzero(ref > mask)), excess=int(np.count_nonzero(mask > ref)))


def render_image(folder, name, size):
    im = cv.imread(str(folder / (name + ".png")), cv.IMREAD_UNCHANGED)
    if im is None or im.shape != (*size, 4):
        raise ValueError(f"Missing or invalid RGBA capture {name}")
    mask = np.uint8(im[:, :, 3] >= 32) * 255
    if mask[[0, -1]].any() or mask[:, [0, -1]].any():
        raise ValueError(f"Clipped view {name}")
    alpha = im[:, :, 3:] / 255.
    return np.uint8(im[:, :, :3] * alpha + 195 * (1 - alpha)), mask


def label(image, text):
    out = image.copy()
    cv.putText(out, text, (10, 23), cv.FONT_HERSHEY_SIMPLEX, .54, (20, 20, 20), 1, cv.LINE_AA)
    return out


def views(spec, folders, out, group):
    rows = []
    for name in spec[group]:
        pair = [render_image(folder, name, spec["resolution"][::-1])[0] for folder in folders]
        rows.append(np.hstack([label(cv.resize(im, (550, 375), interpolation=cv.INTER_AREA),
                                     name + title) for title, im in zip((" / baseline", " / revision"), pair)]))
    write(out / (group + ".jpg"), np.vstack(rows))


def diagnose(photo, ref, folders, out, view):
    images = [render_image(folder, view, ref.shape) for folder in folders]
    rows = []
    total = np.zeros_like(ref)
    results = []
    for title, (image, mask) in zip(("baseline", "revision"), images):
        stats = measure(ref, mask)
        results.append(stats)
        write(out / (title + ".png"), mask)
        diff = mask ^ ref
        total |= diff
        heat = image // 3 + 36
        heat[mask > ref] = (32, 63, 255)
        heat[ref > mask] = (255, 195, 32)
        write(out / (title + "-heat.png"), heat)
        rows.append(np.hstack([label(image, title), label(heat, f"IoU {stats['iou']:.4f}   mean {stats['mean_px']:.2f} px")]))
    # Rank disjoint local windows by differing pixel count across both versions.
    scores = cv.boxFilter(total.astype(np.float32), -1, (140, 140), borderType=cv.BORDER_CONSTANT)
    points = []
    for _ in range(3):
        _, score, _, (x, y) = cv.minMaxLoc(scores)
        if score <= 0:
            break
        points.append((x, y))
        cv.rectangle(scores, (x-140, y-140), (x+140, y+140), 0, -1)
    sheet = cv.resize(np.vstack(rows), (1200, 900), interpolation=cv.INTER_AREA)
    crops = []
    for x, y in points:
        tiles = []
        for image in [photo] + [pair[0] for pair in images]:
            roi = cv.getRectSubPix(cv.copyMakeBorder(image, 70, 70, 70, 70, cv.BORDER_CONSTANT),
                                   (140, 140), (x+70, y+70))
            tiles.append(cv.resize(roi, (280, 280)))
        crops.append(np.hstack(tiles))
    if crops:
        strip = np.vstack(crops)
        sheet = np.hstack([sheet, cv.copyMakeBorder(strip, 60, 900-60-len(strip), 0, 0,
                                                   cv.BORDER_CONSTANT, value=(195,195,195))])
        cv.putText(sheet, "Reference                   Baseline                    Revision", (1210, 34),
                   cv.FONT_HERSHEY_SIMPLEX, .75, (20, 20, 20), 2)
    write(out / "diagnostics.jpg", sheet)
    return dict(metrics=results, crop_centres=points)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("config", "reference", "baseline", "revision", "output"):
        parser.add_argument(key, type=Path)
    parser.add_argument("--change", required=True)
    parser.add_argument("--final", action="store_true")
    args = parser.parse_args()
    spec = json.loads(args.config.read_text())
    if digest(args.reference) != spec["sha256"]:
        parser.error("Reference changed")
    photo = cv.imread(str(args.reference))
    if list(photo.shape[:2][::-1]) != spec["resolution"]:
        parser.error("Reference resolution changed")
    out = args.output
    folders = [args.baseline, args.revision]
    lock = digest(args.config)
    for folder in folders:
        if (folder / "camera.json").read_bytes() != args.config.read_bytes():
            parser.error("Camera or illumination changed")
    out.mkdir(parents=True, exist_ok=False)
    ref = mask_for(photo, spec["outline"])
    pad = spec["padding"]
    ref = cv.copyMakeBorder(ref, 0, 0, pad, pad, cv.BORDER_CONSTANT)
    photo = cv.copyMakeBorder(photo, 0, 0, pad, pad, cv.BORDER_CONSTANT)
    spec["resolution"][0] += 2 * pad
    write(out / "reference.png", ref)
    views(spec, folders, out, "holdouts" if args.final else "views")
    data = diagnose(photo, ref, folders, out, spec["reference_view"])
    exif = Image.open(args.reference).getexif().get_ifd(ExifTags.IFD.Exif)
    fields = ("FocalLength", "ExposureTime", "FNumber", "LightSource")
    data.update(change=args.change, config_sha256=lock, opencv=cv.__version__, final=args.final,
                photo_metadata={k: str(exif.get(getattr(ExifTags.Base, k), "unknown")) for k in fields},
                captures=[{p.name: digest(p) for p in f.glob("*.png")} for f in folders])
    a, b = data["metrics"]
    data["improved"] = b["iou"] > a["iou"] and b["mean_px"] < a["mean_px"] and b["p95_px"] <= a["p95_px"]
    (out / "report.json").write_text(json.dumps(data, indent=2) + "\n")
    print(data["metrics"], data["crop_centres"])
    if args.baseline != args.revision and not data["improved"]:
        raise SystemExit("Profile gate failed")


if __name__ == "__main__":
    main()
