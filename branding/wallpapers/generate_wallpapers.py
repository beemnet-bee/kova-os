#!/usr/bin/env python3
"""Generate the default Kova wallpapers as SVG files.

The wallpaper is an original, procedurally drawn alpine landscape: a soft sky,
a large planet arc, layered mountain ridges, mist, a lake and a single pine.
Every shape is computed here, so nothing is copied from other artwork and the
light and dark variants share the same geometry.

Run from anywhere:  python3 branding/wallpapers/generate_wallpapers.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import math
import pathlib
import sys

WIDTH, HEIGHT = 1920, 1080

PALETTES = {
    "nord": {
        "sky": ["#2E3440", "#3B4252", "#4C566A", "#5E6F8C"],
        "planet": ["#D8DEE9", "#88A2C0"],
        "planet_rim": "#ECEFF4",
        "cloud": "#88A2C0",
        "ridges": ["#3E4A63", "#323C52", "#273049", "#151A28"],
        "snow": "#D8DEE9",
        "mist": "#88A2C0",
        "lake": ["#252C3E", "#3B4664"],
        "tree": "#0C0F18",
    },
    "rose": {
        "sky": ["#B76E9B", "#D9A0C4", "#F2C9DC", "#FBE8EE"],
        "planet": ["#FFF3F6", "#E9BFDB"],
        "planet_rim": "#FFF3F6",
        "cloud": "#FBE0EA",
        "ridges": ["#C993B8", "#A96F9C", "#7C4E78", "#43284C"],
        "snow": "#FFF0F4",
        "mist": "#F2D3E2",
        "lake": ["#C99BC0", "#F2DCE9"],
        "tree": "#3A2138",
    },
    "violet": {
        "sky": ["#241A4A", "#3D2B7A", "#6C4FB5", "#9D7BE0"],
        "planet": ["#EDE6FF", "#9F8AD1"],
        "planet_rim": "#EDE6FF",
        "cloud": "#8B76C9",
        "ridges": ["#3A2C6E", "#2E2358", "#221A42", "#100B22"],
        "snow": "#D9CDF4",
        "mist": "#8B76C9",
        "lake": ["#2A2050", "#4A3A85"],
        "tree": "#0B0818",
    },
    "forest": {
        "sky": ["#5E8F7C", "#8FBBA6", "#C6DFCE", "#EAF3E8"],
        "planet": ["#F2FBEF", "#B3D6BC"],
        "planet_rim": "#F2FBEF",
        "cloud": "#DDF0E2",
        "ridges": ["#84AE93", "#639475", "#3F6F55", "#1E3D2C"],
        "snow": "#F0FAF0",
        "mist": "#CDE6D4",
        "lake": ["#9DC3AC", "#E4F1E6"],
        "tree": "#12291B",
    },
    "light": {
        "sky": ["#6E9BE4", "#A9C3EE", "#E0DCF2", "#F4E3E8"],
        "planet": ["#FFF7F0", "#C3CFF0"],
        "planet_rim": "#FFF2E4",
        "cloud": "#FBEFF0",
        "ridges": ["#AEC2E8", "#87A2D6", "#5F7CB8", "#2E4272"],
        "snow": "#FDF6F2",
        "mist": "#F2E7F0",
        "lake": ["#C9D6EE", "#EFE3EE"],
        "tree": "#1B2740",
    },
    "dark": {
        "sky": ["#0B1026", "#1A2450", "#33406F", "#4B5789"],
        "planet": ["#E6E4FF", "#7A7FD1"],
        "planet_rim": "#C9C6FF",
        "cloud": "#9FA9D9",
        "ridges": ["#2F3A6A", "#252F5B", "#1A2347", "#0D1226"],
        "snow": "#C7CDF2",
        "mist": "#8E97C9",
        "lake": ["#232C55", "#3A4478"],
        "tree": "#070A16",
    },
}


def ridge(base: float, amp: float, period: float, phase: float, seed: float, step: int = 6) -> list[tuple[float, float]]:
    """Points of a mountain ridge with sharp peaks and gentle irregularity."""
    pts = []
    x = 0
    while x <= WIDTH + step:
        t = ((x / period) + phase) % 1.0
        triangle = 1.0 - abs(2.0 * t - 1.0)
        triangle = triangle ** 1.7
        noise = 0.18 * math.sin(x * 0.0121 + seed) + 0.12 * math.sin(x * 0.0297 + seed * 2.3)
        pts.append((x, base - amp * (triangle + noise)))
        x += step
    return pts


def polyline(pts: list[tuple[float, float]]) -> str:
    return " ".join(f"{x:.0f},{y:.1f}" for x, y in pts)


def ridge_polygon(pts: list[tuple[float, float]]) -> str:
    d = f"M{polyline(pts)} L{WIDTH},{HEIGHT} L0,{HEIGHT} Z"
    return f'<path d="{d}"/>'


def clouds(p: dict, bands: list[tuple[float, float, float]]) -> str:
    """Soft cloud clusters built from overlapping ellipses (SVG filters are not
    supported by every renderer, so softness comes from layered opacity)."""
    out = []
    for cx, cy, scale in bands:
        out.append(f'<g fill="{p["cloud"]}" transform="translate({cx},{cy}) scale({scale})">')
        for dx, dy, rx, ry, op in (
            (-120, 10, 150, 34, 0.35), (40, 0, 190, 44, 0.45), (210, 12, 140, 30, 0.35),
            (-30, -22, 120, 36, 0.35), (110, -18, 110, 30, 0.3),
        ):
            out.append(f'<ellipse cx="{dx}" cy="{dy}" rx="{rx}" ry="{ry}" opacity="{op}"/>')
        out.append("</g>")
    return "".join(out)


def wallpaper(name: str, p: dict) -> str:
    sky = p["sky"]
    ridge_layers = [
        (600, 150, 760, 0.10, 1.0),   # far, faint
        (660, 230, 560, 0.45, 2.0),   # mid with snow
        (760, 190, 430, 0.80, 3.0),   # near
        (900, 150, 360, 0.25, 4.0),   # foreground shoulders
    ]
    ridges = [ridge(base, amp, period, phase, seed) for base, amp, period, phase, seed in ridge_layers]
    colors = p["ridges"]

    # Snow: a light band following the top of the mid ridge, only high up.
    mid = ridges[1]
    snow = (
        f'<clipPath id="snow-line"><rect x="0" y="0" width="{WIDTH}" height="520"/></clipPath>'
        f'<g clip-path="url(#snow-line)"><polyline points="{polyline(mid)}" fill="none" '
        f'stroke="{p["snow"]}" stroke-width="34" stroke-linejoin="round" opacity="0.6"/></g>'
    )

    mist = "".join(
        f'<rect x="0" y="{y}" width="{WIDTH}" height="{h}" fill="url(#mist-grad)" opacity="{op}"/>'
        for y, h, op in ((560, 150, 0.35), (690, 190, 0.5), (800, 160, 0.3))
    )

    lake_top = 880
    tree = (
        f'<g fill="{p["tree"]}" transform="translate(150,1010)">'
        '<rect x="-7" y="-40" width="14" height="48" rx="3"/>'
        '<path d="M0,-250 L62,-120 L-62,-120 Z"/>'
        '<path d="M0,-200 L80,-58 L-80,-58 Z"/>'
        '<path d="M0,-140 L98,-5 L-98,-5 Z"/>'
        "</g>"
    )

    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{HEIGHT}" viewBox="0 0 {WIDTH} {HEIGHT}">
<defs>
<linearGradient id="sky-grad" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="{sky[0]}"/><stop offset="0.42" stop-color="{sky[1]}"/>
<stop offset="0.72" stop-color="{sky[2]}"/><stop offset="1" stop-color="{sky[3]}"/>
</linearGradient>
<linearGradient id="lake-grad" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="{p["lake"][0]}"/><stop offset="1" stop-color="{p["lake"][1]}"/>
</linearGradient>
<linearGradient id="mist-grad" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="{p["mist"]}" stop-opacity="0"/>
<stop offset="0.5" stop-color="{p["mist"]}" stop-opacity="1"/>
<stop offset="1" stop-color="{p["mist"]}" stop-opacity="0"/>
</linearGradient>
<radialGradient id="planet-grad" cx="0.5" cy="0.5" r="0.5">
<stop offset="0.72" stop-color="{p["planet"][1]}" stop-opacity="0.18"/>
<stop offset="0.97" stop-color="{p["planet"][0]}" stop-opacity="0.75"/>
<stop offset="1" stop-color="{p["planet"][0]}" stop-opacity="0.2"/>
</radialGradient>
{snow}
</defs>
<rect width="{WIDTH}" height="{HEIGHT}" fill="url(#sky-grad)"/>
<circle cx="1150" cy="-520" r="820" fill="none" stroke="{p["planet_rim"]}" stroke-width="70" opacity="0.08"/>
<circle cx="1150" cy="-520" r="760" fill="url(#planet-grad)" stroke="{p["planet_rim"]}" stroke-width="2.5" stroke-opacity="0.7"/>
{clouds(p, [(380, 300, 1.0), (1500, 420, 1.3), (980, 560, 1.6), (300, 640, 1.2)])}
<g>{ridge_polygon(ridges[0]).replace('<path', f'<path fill="{colors[0]}"', 1)}</g>
<g>{ridge_polygon(ridges[1]).replace('<path', f'<path fill="{colors[1]}"', 1)}</g>
<g>{ridge_polygon(ridges[2]).replace('<path', f'<path fill="{colors[2]}"', 1)}</g>
{mist}
<g>{ridge_polygon(ridges[3]).replace('<path', f'<path fill="{colors[3]}"', 1)}</g>
<rect x="0" y="{lake_top}" width="{WIDTH}" height="{HEIGHT - lake_top}" fill="url(#lake-grad)"/>
<g fill="{p["mist"]}" opacity="0.25">
<rect x="300" y="920" width="900" height="3" rx="1.5"/>
<rect x="600" y="960" width="1100" height="2.5" rx="1.25"/>
<rect x="200" y="1010" width="1300" height="2" rx="1"/>
</g>
{tree}
</svg>
"""


def main(argv: list[str]) -> int:
    out = pathlib.Path(argv[1]) if len(argv) > 1 else pathlib.Path(__file__).resolve().parent
    out.mkdir(parents=True, exist_ok=True)
    for name, palette in PALETTES.items():
        (out / f"kova-default-{name}.svg").write_text(wallpaper(name, palette), encoding="utf-8")
    print(f"wrote {len(PALETTES)} wallpapers to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
