#!/usr/bin/env python3
"""Trace the Kova logo facets from the approved reference artwork.

The background is tinted glass, too close in colour to the facets for pure
colour classification, so this script:

1. builds a *strict* core mask from unmistakably facet-coloured pixels and
   keeps its largest blob as a seed;
2. grows the seed to the K's silhouette inside an allowed hull (the seed
   plus the white/lavender tip regions, dilated) that also rejects glassy
   background and the wordmark rows;
3. re-classifies the silhouette interior into facet masks, traces clean
   polygons (cv2.findContours + approxPolyDP) and fits a linear gradient
   per facet from the pixels it covers.

Writes branding/logo/traced_data.py (SILHOUETTE, FACETS, BBOX) consumed by
branding/logo/generate_logo.py.

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import json
import pathlib
import sys

import cv2
import numpy as np

REF = "/home/z/projects/Titan-OS/upload/5c0216a0c4e13fc0/Kova OS Futuristic Orbital Logo.png"
OUT = pathlib.Path(__file__).resolve().parent.parent / "branding" / "logo" / "traced_data.py"
OX, OY = 440, 130           # region offset in the full image
BX0, BY0, BX1, BY1 = 470, 148, 1150, 650   # K bounding box; wordmark starts y=653
TIPBOX = (860, 200, 975, 300)     # white tip face window (hue-safe)
VIOLBOX = (860, 460, 1035, 650)   # violet tip + lavender edge window


def load() -> np.ndarray:
    img = cv2.imread(REF)  # BGR
    assert img is not None, "reference not found"
    return img[OY:OY + 720, OX:OX + 780]


def hsv_of(reg: np.ndarray):
    hsv = cv2.cvtColor(reg, cv2.COLOR_BGR2HSV)
    return (hsv[..., 0].astype(int) * 2, hsv[..., 1].astype(int),
            hsv[..., 2].astype(int))


def rect_mask(shape, x0, y0, x1, y1) -> np.ndarray:
    m = np.zeros(shape, np.uint8)
    m[y0 - OY:y1 - OY, x0 - OX:x1 - OX] = 255
    return m


def grow(seed: np.ndarray, h, s, v, r) -> np.ndarray:
    """Grow the seed to the K silhouette using positive facet-colour gates.

    The background glass is never admitted by hue/saturation/value windows
    matched to the facets, and a dilated hull around the seed plus the tip
    windows bounds the growth."""
    wordmark_rows = np.zeros(s.shape, bool)
    wordmark_rows[648 - OY:, :] = True
    yy, xx = np.mgrid[0:s.shape[0], 0:s.shape[1]]
    sparkle = ((xx + OX - 1013) ** 2 + (yy + OY - 241) ** 2) < 58 ** 2

    pale_blue = (v >= 200) & (s >= 100) & (h >= 200) & (h <= 240)
    deep_navy = (v >= 55) & (v < 200) & (s >= 190) & (h >= 200) & (h <= 240)
    indigo = (v >= 90) & (v < 200) & (s >= 160) & (h >= 224) & (h <= 252)
    violet = (v >= 130) & (s >= 90) & (h >= 238) & (h <= 268)
    cyan = (v >= 200) & (s >= 120) & (h >= 190) & (h <= 214)
    body_gate = pale_blue | deep_navy | indigo | violet | cyan

    hull = cv2.dilate(cv2.bitwise_or(
        seed, cv2.bitwise_or(rect_mask(s.shape, *TIPBOX),
                             rect_mask(s.shape, *VIOLBOX))),
        np.ones((30, 30), np.uint8)).astype(bool)
    gate = body_gate & hull
    gate &= ~sparkle
    gate[wordmark_rows] = False

    m = seed.copy()
    k = np.ones((3, 3), np.uint8)
    for _ in range(220):
        grown = cv2.dilate(m, k) & gate
        if np.array_equal(grown, m):
            break
        m = grown
    # tips whose colours collide with the background are supplied as patches
    white_patch = ((s < 100) & (v > 210)).astype(np.uint8) * 255
    white_patch = cv2.bitwise_and(white_patch, rect_mask(s.shape, *TIPBOX))
    violet_patch = ((h >= 238) & (v > 120) & (s > 25)).astype(np.uint8) * 255
    violet_patch = cv2.bitwise_and(violet_patch, rect_mask(s.shape, *VIOLBOX))
    m = cv2.bitwise_or(cv2.bitwise_or(m, white_patch), violet_patch)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN,
                         cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3)))
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE,
                         cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13)))
    n, lab, stats, _ = cv2.connectedComponentsWithStats(m, 8)
    if n > 1:
        best = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
        m = np.where(lab == best, 255, 0).astype(np.uint8)
    ff = m.copy()
    mask2 = np.zeros((m.shape[0] + 2, m.shape[1] + 2), np.uint8)
    cv2.floodFill(ff, mask2, (0, 0), 255)
    return m | cv2.bitwise_not(ff), white_patch, violet_patch


def trace(mask: np.ndarray, eps: float = 3.0, min_area: int = 600
          ) -> list[list[tuple[int, int]]]:
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    polys = []
    for c in contours:
        if cv2.contourArea(c) < min_area:
            continue
        poly = cv2.approxPolyDP(c, eps, True).reshape(-1, 2)
        polys.append([(int(x + OX), int(y + OY)) for x, y in poly])
    return polys


def gradient(reg: np.ndarray, mask: np.ndarray, poly: list[tuple[int, int]]
             ) -> dict | None:
    """Fit a linear gradient along the polygon's principal axis.

    Returns absolute scene-space endpoints p1/p2 plus colour stops at
    12% / 50% / 88% between them."""
    pts = np.array(poly, float)
    c = pts.mean(axis=0)
    d = pts - c
    cov = d.T @ d
    _, evecs = np.linalg.eigh(cov)
    axis = evecs[:, -1]
    ys, xs = np.nonzero(mask)
    if len(xs) < 50:
        return None
    cc = np.array([c[0] - OX, c[1] - OY])
    t = (np.stack([xs, ys], axis=1).astype(float) - cc) @ axis
    tmin, tmax = t.min(), t.max()
    span = max(tmax - tmin, 1.0)
    cols = reg[ys, xs]
    stops = []
    for q in (0.12, 0.5, 0.88):
        tq = tmin + q * span
        sel = np.abs(t - tq) < max(span / 12, 6)
        if sel.sum() < 8:
            continue
        b, g, r = cols[sel].mean(axis=0)
        stops.append({"q": round(q, 3), "rgb": [int(r), int(g), int(b)]})
    p1 = c + axis * tmin
    p2 = c + axis * tmax
    return {"p1": [round(float(p1[0]), 1), round(float(p1[1]), 1)],
            "p2": [round(float(p2[0]), 1), round(float(p2[1]), 1)],
            "stops": stops}


def facet_polys(reg, sil, hue_mask, eps=3.8, min_area=700, erode=0,
                centroid_box: tuple | None = None):
    m = cv2.bitwise_and(hue_mask, sil)
    if erode:
        m = cv2.bitwise_and(m, cv2.erode(sil, np.ones((erode, erode), np.uint8)))
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    out = []
    for poly in trace(m, eps=eps, min_area=min_area):
        if centroid_box is not None:
            cx = sum(p[0] for p in poly) / len(poly)
            cy = sum(p[1] for p in poly) / len(poly)
            x0, y0, x1, y1 = centroid_box
            if not (x0 <= cx <= x1 and y0 <= cy <= y1):
                continue
        pm = np.zeros_like(m)
        cv2.fillPoly(pm, [np.array([[x - OX, y - OY] for x, y in poly])], 255)
        out.append({"poly": poly, "grad": gradient(reg, pm, poly)})
    return out


def trace_with_holes(mask: np.ndarray, eps: float = 1.2, min_area: int = 60,
                     max_height: int | None = None) -> list[list[tuple[int, int]]]:
    """All contours (outer + holes) for evenodd glyph paths."""
    contours, _ = cv2.findContours(mask, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    polys = []
    for c in contours:
        if abs(cv2.contourArea(c)) < min_area:
            continue
        if max_height is not None:
            _, _, _, bh = cv2.boundingRect(c)
            if bh > max_height:
                continue
        poly = cv2.approxPolyDP(c, eps, True).reshape(-1, 2)
        if len(poly) >= 3:
            polys.append([(int(x + OX), int(y + OY)) for x, y in poly])
    return polys


def wordmark(reg: np.ndarray) -> dict:
    """Trace the 'Kova OS' wordmark and tagline as evenodd glyph paths."""
    hsv = cv2.cvtColor(reg, cv2.COLOR_BGR2HSV)
    h, s, v = hsv[..., 0].astype(int) * 2, hsv[..., 1].astype(int), hsv[..., 2].astype(int)
    b, g, r = reg[..., 0].astype(int), reg[..., 1].astype(int), reg[..., 2].astype(int)

    rows = np.zeros(s.shape, bool)
    rows[630 - OY:782 - OY, :] = True          # wordmark band
    trows = np.zeros(s.shape, bool)
    trows[790 - OY:830 - OY, :] = True         # tagline band

    kova = ((r < 70) & (g < 85) & (b < 130) & rows).astype(np.uint8) * 255
    osm = (((b > 140) & (b - r > 45)) | ((h >= 238) & (s >= 90) & (v >= 120))) & rows
    osm = osm.astype(np.uint8) * 255
    tag = ((s < 105) & (v >= 110) & (v <= 205) & (h >= 195) & (h <= 260)
           & trows).astype(np.uint8) * 255

    def clean(m):
        return cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))

    return {
        "kova": trace_with_holes(clean(kova), eps=1.3, min_area=120),
        "os": trace_with_holes(clean(osm), eps=1.3, min_area=120),
        # max_height drops broad glass sheen; letters, dots and the thin
        # flanking lines all stay under it
        "tagline": trace_with_holes(clean(tag), eps=1.1, min_area=25, max_height=20),
    }


def fit_ring(sil: np.ndarray, reg: np.ndarray) -> dict:
    """Fit the orbit ellipse by grid search: the true ring is the ellipse
    with the most thin-bright candidate pixels lying within 6 px of it.
    Robust against the (also thin and bright) sphere rim."""
    gray = cv2.cvtColor(reg, cv2.COLOR_BGR2GRAY)
    thin = cv2.morphologyEx(gray, cv2.MORPH_TOPHAT,
                            cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13)))
    hsv = cv2.cvtColor(reg, cv2.COLOR_BGR2HSV)
    v = hsv[..., 2].astype(int)
    s = hsv[..., 1].astype(int)
    cand = ((thin > 30) & (v > 200) & (s >= 15) & (s <= 110)
            & ~cv2.dilate(sil, np.ones((5, 5), np.uint8)).astype(bool))
    yy, xx = np.nonzero(cand)
    P = np.stack([xx, yy], axis=1).astype(np.float32)

    def score(cx, cy, rx, ry, rot):
        c, sn = np.cos(np.radians(rot)), np.sin(np.radians(rot))
        dx, dy = P[:, 0] - cx, P[:, 1] - cy
        u = dx * c + dy * sn
        w = -dx * sn + dy * c
        r = np.sqrt((u / rx) ** 2 + (w / ry) ** 2)
        return int((np.abs(r - 1) * ((rx + ry) / 2) < 6).sum())

    best, best_s = None, -1
    for cx in range(765, 806, 5):
        for cy in range(390, 426, 5):
            for rx in range(330, 376, 5):
                for ry in range(165, 216, 5):
                    for rot in range(-25, -4, 5):
                        sc = score(cx - OX, cy - OY, rx, ry, rot)
                        if sc > best_s:
                            best_s, best = sc, (cx, cy, rx, ry, float(rot))
    cx, cy, rx, ry, rot = best
    for cx2 in range(cx - 4, cx + 5, 2):
        for cy2 in range(cy - 4, cy + 5, 2):
            for rx2 in range(rx - 4, rx + 5, 2):
                for ry2 in range(ry - 4, ry + 5, 2):
                    for rot2 in (rot - 2, rot - 1, rot, rot + 1, rot + 2):
                        sc = score(cx2 - OX, cy2 - OY, rx2, ry2, float(rot2))
                        if sc > best_s:
                            best_s, best = sc, (cx2, cy2, rx2, ry2, float(rot2))
    cx, cy, rx, ry, rot = best
    return {"cx": float(cx), "cy": float(cy), "rx": float(rx), "ry": float(ry),
            "rot": float(rot), "npts": best_s}


def sparkle_on_ring(ring: dict, target=(1005.0, 215.0)) -> dict:
    """Ring parametric point closest to the sparkle's measured position."""
    c, sn = np.cos(np.radians(ring["rot"])), np.sin(np.radians(ring["rot"]))
    best = None
    for deg in range(0, 3600):
        a = np.radians(deg / 10)
        px, py = ring["rx"] * np.cos(a), ring["ry"] * np.sin(a)
        wx = ring["cx"] + px * c - py * sn
        wy = ring["cy"] + px * sn + py * c
        dd = (wx - target[0]) ** 2 + (wy - target[1]) ** 2
        if best is None or dd < best[0]:
            best = (dd, deg / 10, float(wx), float(wy))
    return {"angle": best[1], "x": round(best[2], 1), "y": round(best[3], 1)}


def main() -> int:
    reg = load()
    h, s, v = hsv_of(reg)
    r = reg[..., 2].astype(int)

    strict = (((h >= 205) & (h <= 238) & (s > 200) & (v > 170)) |
              ((h >= 210) & (h <= 250) & (s > 190) & (v > 100) & (v < 195)) |
              ((h >= 190) & (h <= 212) & (s > 150) & (v > 200)) |
              ((h >= 240) & (h <= 268) & (s > 110) & (v > 150)))
    # bridge the small colour gaps at the arm junction before picking a seed
    strict = cv2.morphologyEx(strict.astype(np.uint8) * 255, cv2.MORPH_CLOSE,
                              cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15)))
    n, lab, stats, _ = cv2.connectedComponentsWithStats(strict, 8)
    seed = np.where(lab == 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA])),
                    255, 0).astype(np.uint8) if n > 1 else strict

    sil, white_patch, violet_patch = grow(seed, h, s, v, r)
    silhouette = trace(sil, eps=2.2, min_area=2000)

    masks = {
        "navy": ((h >= 200) & (h <= 240) & (s >= 190) & (v >= 55) & (v <= 200)),
        "cyan": ((h >= 190) & (h <= 214) & (s >= 120) & (v >= 200)),
        "vivid": ((h >= 202) & (h <= 238) & (s > 160) & (v >= 150)),
        "light": ((h >= 202) & (h <= 240) & (s >= 100) & (s <= 190) & (v >= 190)),
        "violet": ((h >= 238) & (h <= 268) & (s >= 90) & (v >= 130) & (v <= 250)),
        "lav": ((h >= 240) & (h <= 270) & (s >= 30) & (s <= 115) & (v >= 200)),
        "white": ((s < 60) & (v > 215)),
    }
    facets = {}
    for name, hm in masks.items():
        kw = {}
        if name == "lav":
            kw = {"erode": 8, "centroid_box": (860, 460, 1040, 660)}
        elif name == "white":
            kw = {"erode": 3, "min_area": 150, "centroid_box": (860, 200, 980, 300)}
        elif name == "cyan":
            kw = {"centroid_box": (470, 150, 640, 650)}
        facets[name] = facet_polys(reg, sil, hm.astype(np.uint8) * 255, **kw)

    ys, xs = np.nonzero(sil)
    bbox = [int(xs.min() + OX), int(ys.min() + OY),
            int(xs.max() + OX), int(ys.max() + OY)]

    ring = fit_ring(sil, reg)
    spark = sparkle_on_ring(ring)
    base = gradient(reg, sil, silhouette[0]) if silhouette else None

    data = {"silhouette": silhouette, "facets": facets, "bbox": bbox,
            "base": base, "ring": ring, "sparkle": spark,
            "wordmark": wordmark(reg),
            "lines": [[358, 805, 465, 805], [1073, 805, 1178, 805]]}

    def chaikin(poly: list[tuple[int, int]], iterations: int = 2
                ) -> list[tuple[float, float]]:
        """Corner-cutting smoothing, keeping the polygon closed."""
        pts = [(float(x), float(y)) for x, y in poly]
        for _ in range(iterations):
            out = []
            n = len(pts)
            for i in range(n):
                x0, y0 = pts[i]
                x1, y1 = pts[(i + 1) % n]
                out.append((0.75 * x0 + 0.25 * x1, 0.75 * y0 + 0.25 * y1))
                out.append((0.25 * x0 + 0.75 * x1, 0.25 * y0 + 0.75 * y1))
            pts = out
        return pts

    smoothed = [chaikin(p) for p in silhouette]

    def smooth_facets(fdict):
        out = {}
        for name, items in fdict.items():
            new = []
            for it in items:
                poly = chaikin(it["poly"], 1)
                # keep the fitted gradient; round the smoothed points
                poly = [(round(x, 1), round(y, 1)) for x, y in poly]
                new.append({"poly": poly, "grad": it["grad"]})
            out[name] = new
        return out

    facets = smooth_facets(facets)
    OUT.write_text(
        '"""Facet polygons traced from the approved Kova artwork.\n\n'
        "Generated by scripts/trace_logo_reference.py — do not edit by hand;\n"
        "re-run the script after changing the reference or the tracing rules.\n\n"
        'SPDX-License-Identifier: GPL-3.0-or-later\n'
        'SPDX-FileCopyrightText: Kova OS contributors\n"""\n\n'
        + "SILHOUETTE = " + repr(smoothed) + "\n\n"
        + "FACETS = " + repr(facets) + "\n\n"
        + "BASE = " + repr(base) + "\n\n"
        + "RING = " + repr(ring) + "\n\n"
        + "SPARKLE = " + repr(spark) + "\n\n"
        + "WORDMARK = " + repr(data["wordmark"]) + "\n\n"
        + "LINES = " + repr(data["lines"]) + "\n\n"
        + "BBOX = " + repr(bbox) + "\n",
        encoding="utf-8")
    json.dump(data, sys.stdout, indent=1)
    print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
