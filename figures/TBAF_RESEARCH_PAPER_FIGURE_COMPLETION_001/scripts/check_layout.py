"""Heuristic SVG layout audit: clipping, out-of-canvas geometry and text collisions.

This does not replace visual review, but it catches the failure modes the historical
charts exhibited: clipped labels, text outside the canvas and unreadable overlaps.
"""

import math
import re
import sys
from pathlib import Path
from xml.etree import ElementTree as ET

NS = "{http://www.w3.org/2000/svg}"
WIDTH_FACTOR = 0.58  # conservative average glyph advance / font size


def text_bbox(x, y, size, anchor, text, rotate):
    if rotate:
        # Rotated labels are checked as a point plus half their length in y.
        h = WIDTH_FACTOR * size * len(text)
        return (x - size * 0.75, y - h / 2, x + size * 0.75, y + h / 2)
    w = WIDTH_FACTOR * size * len(text)
    if anchor == "middle":
        x0 = x - w / 2
    elif anchor == "end":
        x0 = x - w
    else:
        x0 = x
    return (x0, y - size * 0.82, x0 + w, y + size * 0.24)


def overlap(a, b):
    x0 = max(a[0], b[0])
    y0 = max(a[1], b[1])
    x1 = min(a[2], b[2])
    y1 = min(a[3], b[3])
    if x1 <= x0 or y1 <= y0:
        return 0.0
    inter = (x1 - x0) * (y1 - y0)
    area_a = max(1e-6, (a[2] - a[0]) * (a[3] - a[1]))
    area_b = max(1e-6, (b[2] - b[0]) * (b[3] - b[1]))
    return inter / min(area_a, area_b)


def audit(path):
    root = ET.parse(path).getroot()
    W = float(root.get("viewBox").split()[2])
    H = float(root.get("viewBox").split()[3])
    problems = []
    texts = []
    for el in root.iter():
        tag = el.tag.replace(NS, "")
        if tag == "text":
            x = float(el.get("x", 0))
            y = float(el.get("y", 0))
            size = float(el.get("font-size", 10))
            anchor = el.get("text-anchor", "start")
            tr = el.get("transform") or ""
            rotate = "rotate" in tr
            txt = "".join(el.itertext()).strip()
            if not txt:
                continue
            bb = text_bbox(x, y, size, anchor, txt, rotate)
            texts.append((txt, bb, size, x, y))
            if bb[0] < 1 or bb[2] > W - 1 or bb[1] < 1 or bb[3] > H - 1:
                problems.append("OUT_OF_CANVAS %r bbox=(%.1f,%.1f,%.1f,%.1f) canvas=%.0fx%.0f"
                                % (txt[:60], bb[0], bb[1], bb[2], bb[3], W, H))
        elif tag in ("rect", "line", "circle", "polygon"):
            continue
    # collisions between text boxes on the same visual band
    for i in range(len(texts)):
        for j in range(i + 1, len(texts)):
            ti, bi, si, xi, yi = texts[i]
            tj, bj, sj, xj, yj = texts[j]
            if si < 4.5 or sj < 4.5:
                continue  # footer / micro annotations
            r = overlap(bi, bj)
            if r > 0.18:
                problems.append("TEXT_OVERLAP %.2f %r @(%.1f,%.1f) vs %r @(%.1f,%.1f)"
                                % (r, ti[:40], xi, yi, tj[:40], xj, yj))
    # geometry sanity
    for el in root.iter():
        tag = el.tag.replace(NS, "")
        if tag == "rect":
            x = float(el.get("x", 0)); y = float(el.get("y", 0))
            w = float(el.get("width", 0)); h = float(el.get("height", 0))
            if x < -0.5 or y < -0.5 or x + w > W + 0.5 or y + h > H + 0.5:
                problems.append("RECT_OUT_OF_CANVAS (%.1f,%.1f,%.1f,%.1f)" % (x, y, w, h))
    return W, H, len(texts), problems


def main():
    figdir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("figures")
    total = 0
    for p in sorted(figdir.glob("*.svg")):
        W, H, nt, problems = audit(p)
        total += len(problems)
        print("%-42s %.0fx%.0f texts=%-4d problems=%d" % (p.name, W, H, nt, len(problems)))
        for pr in problems[:12]:
            print("    " + pr)
        if len(problems) > 12:
            print("    ... %d more" % (len(problems) - 12))
    print("TOTAL PROBLEMS", total)
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
