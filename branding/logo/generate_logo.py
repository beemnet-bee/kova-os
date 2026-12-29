#!/usr/bin/env python3
"""Generate the Kova logo system (second generation).

The symbol is a rounded tile carrying a geometric "K" monogram encircled by
an orbit ring - the same planet motif as the default wallpaper. The ring
passes behind the tile and re-emerges in front, giving the mark depth.

Run from anywhere:  python3 branding/logo/generate_logo.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import pathlib
import sys

BLUE = "#4C8DFF"
VIOLET = "#7C5CFC"
PINK = "#B45CF7"
INK = "#12151E"

SVG = (
    '<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{view}" '
    'fill="none">{defs}{body}</svg>\n'
)

DEFS = """<defs>
<linearGradient id="kova-tile" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="{blue}"/>
<stop offset="0.55" stop-color="{violet}"/>
<stop offset="1" stop-color="{pink}"/>
</linearGradient>
<linearGradient id="kova-ring" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="#FFFFFF" stop-opacity="0.05"/>
<stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.95"/>
<stop offset="1" stop-color="#FFFFFF" stop-opacity="0.25"/>
</linearGradient>
<linearGradient id="kova-ring-mono" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="currentColor" stop-opacity="0.25"/>
<stop offset="0.5" stop-color="currentColor" stop-opacity="1"/>
<stop offset="1" stop-color="currentColor" stop-opacity="0.4"/>
</linearGradient>
</defs>"""

# Geometry on a 128x128 grid. The tile sits low so the orbit ring sweeps
# across the top-left corner and exits bottom-right.
TILE = '<rect x="16" y="22" width="96" height="92" rx="30" fill="url(#kova-tile)"/>'
TILE_HIGHLIGHT = (
    '<rect x="17.5" y="23.5" width="93" height="89" rx="28.5" fill="none" '
    'stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="2"/>'
)
RING_BACK = (
    '<g transform="rotate(-18 64 64)">'
    '<path d="M8 78 A 58 30 0 0 1 120 50" stroke="url(#kova-ring)" stroke-width="5" '
    'stroke-linecap="round"/>'
    "</g>"
)
RING_FRONT = (
    '<g transform="rotate(-18 64 64)">'
    '<path d="M10 84 A 58 30 0 0 0 122 58" stroke="url(#kova-ring)" stroke-width="5.5" '
    'stroke-linecap="round"/>'
    "</g>"
)
RING_BACK_MONO = (
    '<g transform="rotate(-18 64 64)">'
    '<path d="M8 78 A 58 30 0 0 1 120 50" stroke="url(#kova-ring-mono)" stroke-width="5" '
    'stroke-linecap="round"/>'
    "</g>"
)
RING_FRONT_MONO = (
    '<g transform="rotate(-18 64 64)">'
    '<path d="M10 84 A 58 30 0 0 0 122 58" stroke="url(#kova-ring-mono)" stroke-width="5.5" '
    'stroke-linecap="round"/>'
    "</g>"
)


def k_mark(color: str, opacity: float = 1.0) -> str:
    """The K monogram: a rounded stem and two sweeping arms."""
    return (
        f'<g stroke="{color}" stroke-opacity="{opacity}" stroke-width="13" '
        'stroke-linecap="round" stroke-linejoin="round">'
        '<path d="M48 44V86"/>'
        '<path d="M79 47 62 65l17 18"/>'
        "</g>"
    )


def wordmark(color: str) -> str:
    return (
        f'<text x="86" y="52" font-family="\'Space Grotesk\', Inter, sans-serif" '
        f'font-size="30" font-weight="700" letter-spacing="0.5" fill="{color}">Kova</text>'
        f'<text x="86" y="74" font-family="\'Space Grotesk\', Inter, sans-serif" '
        f'font-size="15" font-weight="500" letter-spacing="6" fill="{color}" '
        f'fill-opacity="0.85">OS</text>'
    )


def write(path: pathlib.Path, w: int, h: int, view: str, defs: str, body: str) -> None:
    path.write_text(SVG.format(w=w, h=h, view=view, defs=defs, body=body), encoding="utf-8")


def main(argv: list[str]) -> int:
    out = pathlib.Path(argv[1]) if len(argv) > 1 else pathlib.Path(__file__).resolve().parent
    out.mkdir(parents=True, exist_ok=True)

    defs = DEFS.format(blue=BLUE, violet=VIOLET, pink=PINK)

    files = {
        # Full colour symbol: tile + orbit ring + K.
        "kova-symbol.svg": (
            512, 512, "0 0 128 128", defs,
            RING_BACK + TILE + TILE_HIGHLIGHT + k_mark("#FFFFFF") + RING_FRONT,
        ),
        # Monochrome reproduction (single colour, follows currentColor).
        "kova-symbol-mono.svg": (
            512, 512, "0 0 128 128", defs,
            RING_BACK_MONO
            + '<rect x="16" y="22" width="96" height="92" rx="30" fill="none" '
            'stroke="currentColor" stroke-width="7"/>'
            + k_mark("currentColor") + RING_FRONT_MONO,
        ),
        # Mark only: the orbit and K without a tile, for dark surfaces.
        "kova-mark-light.svg": (
            512, 512, "0 0 128 128", defs,
            RING_BACK + k_mark("#FFFFFF") + RING_FRONT,
        ),
        # Mark only for light surfaces.
        "kova-mark-dark.svg": (
            512, 512, "0 0 128 128", defs,
            RING_BACK + k_mark(INK) + RING_FRONT,
        ),
        # Horizontal lockups. The wordmark is live text until the brand
        # typeface is converted to outlines.
        "kova-logo-horizontal.svg": (
            620, 160, "0 0 310 80", defs,
            '<g transform="translate(2,0) scale(0.625)">'
            + RING_BACK + TILE + TILE_HIGHLIGHT + k_mark("#FFFFFF") + RING_FRONT + "</g>"
            + wordmark(INK),
        ),
        "kova-logo-horizontal-light.svg": (
            620, 160, "0 0 310 80", defs,
            '<g transform="translate(2,0) scale(0.625)">'
            + RING_BACK + TILE + TILE_HIGHLIGHT + k_mark("#FFFFFF") + RING_FRONT + "</g>"
            + wordmark("#FFFFFF"),
        ),
    }
    for name, spec in files.items():
        write(out / name, *spec)
    print(f"wrote {len(files)} logo files to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
