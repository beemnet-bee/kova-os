#!/usr/bin/env python3
"""Generate the Kova logo system as SVG files.

The Kova symbol is a rounded tile carrying a geometric "K" built from a
vertical bar and a chevron. The tile uses the brand gradient; the mark alone is
provided for use on dark and light backgrounds without a tile.

Run from anywhere:  python3 branding/logo/generate_logo.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import pathlib
import sys

BLUE = "#2F7CF6"
VIOLET = "#7C5CFC"
INK = "#1B1F2A"

SVG = (
    '<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{view}" '
    'fill="none">{defs}{body}</svg>\n'
)

GRADIENT = (
    '<defs><linearGradient id="kova-gradient" x1="0" y1="0" x2="1" y2="1">'
    f'<stop offset="0" stop-color="{BLUE}"/><stop offset="1" stop-color="{VIOLET}"/>'
    "</linearGradient></defs>"
)

# Geometry on a 100x100 grid.
TILE = '<rect x="4" y="4" width="92" height="92" rx="24" fill="{fill}"/>'
TILE_HIGHLIGHT = '<rect x="4.75" y="4.75" width="90.5" height="90.5" rx="23.25" fill="none" stroke="#FFFFFF" stroke-opacity="0.28" stroke-width="1.5"/>'


def mark(color: str) -> str:
    return (
        f'<g stroke="{color}" stroke-width="11" stroke-linecap="round" stroke-linejoin="round">'
        '<path d="M33 26V74"/>'
        '<path d="M67 27 46 50l21 23"/>'
        "</g>"
    )


def write(path: pathlib.Path, w: int, h: int, view: str, defs: str, body: str) -> None:
    path.write_text(SVG.format(w=w, h=h, view=view, defs=defs, body=body), encoding="utf-8")


def main(argv: list[str]) -> int:
    out = pathlib.Path(argv[1]) if len(argv) > 1 else pathlib.Path(__file__).resolve().parent
    out.mkdir(parents=True, exist_ok=True)
    tile = TILE.format(fill="url(#kova-gradient)")

    files = {
        # Full colour symbol for light surfaces (app icon, boot splash, installer).
        "kova-symbol.svg": (512, 512, "0 0 100 100", GRADIENT, tile + TILE_HIGHLIGHT + mark("#FFFFFF")),
        # Single-colour versions for monochrome reproduction.
        "kova-symbol-mono.svg": (
            512, 512, "0 0 100 100", "",
            TILE.format(fill="none")
            .replace("<rect ", '<rect stroke="currentColor" stroke-width="6" ')
            + mark("currentColor"),
        ),
        # Mark only, for dark and for light backgrounds.
        "kova-mark-light.svg": (512, 512, "0 0 100 100", "", mark("#FFFFFF")),
        "kova-mark-dark.svg": (512, 512, "0 0 100 100", "", mark(INK)),
        # Horizontal lockup: symbol plus wordmark. The wordmark is provisional
        # text until the brand typeface is licensed and converted to outlines.
        "kova-logo-horizontal.svg": (
            600, 160, "0 0 300 80", GRADIENT,
            f'<g transform="translate(10,4) scale(0.72)">{tile}{mark("#FFFFFF")}</g>'
            f'<text x="90" y="54" font-family="Inter, \'Noto Sans\', \'DejaVu Sans\', sans-serif" '
            f'font-size="36" font-weight="700" fill="{INK}">Kova OS</text>',
        ),
        "kova-logo-horizontal-light.svg": (
            600, 160, "0 0 300 80", GRADIENT,
            f'<g transform="translate(10,4) scale(0.72)">{tile}{mark("#FFFFFF")}</g>'
            '<text x="90" y="54" font-family="Inter, \'Noto Sans\', \'DejaVu Sans\', sans-serif" '
            'font-size="36" font-weight="700" fill="#FFFFFF">Kova OS</text>',
        ),
    }
    for name, spec in files.items():
        write(out / name, *spec)
    print(f"wrote {len(files)} logo files to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
