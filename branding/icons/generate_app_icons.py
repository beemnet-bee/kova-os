#!/usr/bin/env python3
"""Generate the Kova application icon set: colorful squircle tiles.

These are the icon style used by the launcher, the dock and the desktop
shortcuts for applications. Each tile is an original drawing: a rounded
square with a gradient and a simple glyph. They are deliberately similar in
spirit (colorful rounded tiles) without reproducing any third-party artwork.

Run from anywhere:  python3 branding/icons/generate_app_icons.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import pathlib
import sys

SIZE = 64
RADIUS = 20

SVG = (
    '<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" '
    'viewBox="0 0 {size} {size}">{defs}{body}</svg>\n'
)


def tile(gid: str, from_color: str, to_color: str, body: str, radius: int = RADIUS) -> str:
    defs = (
        f'<defs><linearGradient id="{gid}" x1="0" y1="0" x2="1" y2="1">'
        f'<stop offset="0" stop-color="{from_color}"/>'
        f'<stop offset="1" stop-color="{to_color}"/></linearGradient></defs>'
    )
    squircle = f'<rect width="{SIZE}" height="{SIZE}" rx="{radius}" fill="url(#{gid})"/>'
    highlight = (
        f'<rect x="1.5" y="1.5" width="{SIZE - 3}" height="{SIZE - 3}" rx="{radius - 1.5}" '
        'fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1.5"/>'
    )
    return SVG.format(size=SIZE, defs=defs, body=squircle + highlight + body)


def white_tile(body: str) -> str:
    defs = (
        '<defs><linearGradient id="w" x1="0" y1="0" x2="0" y2="1">'
        '<stop offset="0" stop-color="#FFFFFF"/>'
        '<stop offset="1" stop-color="#E8EDF6"/></linearGradient></defs>'
    )
    squircle = f'<rect width="{SIZE}" height="{SIZE}" rx="{RADIUS}" fill="url(#w)"/>'
    border = (
        f'<rect x="1.5" y="1.5" width="{SIZE - 3}" height="{SIZE - 3}" rx="{RADIUS - 1.5}" '
        'fill="none" stroke="#B9C4D8" stroke-width="1.5"/>'
    )
    return SVG.format(size=SIZE, defs=defs, body=squircle + border + body)


def glyph(paths: str, color: str = "#FFFFFF", width: float = 4.0) -> str:
    return (
        f'<g transform="translate(12,12) scale(1.667)" fill="none" stroke="{color}" '
        f'stroke-width="{width / 1.667:.2f}" stroke-linecap="round" stroke-linejoin="round">'
        f"{paths}</g>"
    )
    # The 24x24 icon geometry is reused, scaled into the 64x64 tile (40px box).


ICONS = {
    "app-browser": tile(
        "gb", "#38B6F1", "#2563C9",
        '<circle cx="32" cy="32" r="14" stroke="#FFFFFF" stroke-width="4"/>'
        '<path d="M18 32h28M32 18c-5 4.5-5 27.5 0 32M32 18c5 4.5 5 27.5 0 32" '
        'stroke="#FFFFFF" stroke-width="3.4"/>'
        '<path d="M20 26c8-3 16 5 24 2" stroke="#8FE3B4" stroke-width="4"/>',
    ),
    "app-files": tile(
        "gf", "#5BA9F5", "#2563C9",
        '<path d="M14 22a5 5 0 0 1 5-5h8l5 6h13a5 5 0 0 1 5 5v18a5 5 0 0 1-5 5H19a5 5 0 0 1-5-5z" '
        'fill="#FFFFFF" fill-opacity="0.95"/>'
        '<path d="M14 30h36" stroke="#3F83E8" stroke-width="2.5"/>',
    ),
    "app-terminal": tile(
        "gt", "#3A4250", "#171C26",
        '<path d="M18 24l9 8-9 8" stroke="#FFFFFF" stroke-width="4"/>'
        '<path d="M31 42h15" stroke="#FFFFFF" stroke-width="4"/>',
    ),
    "app-settings": white_tile(
        '<g transform="translate(14,14) scale(1.5)" fill="none" stroke="#4A5468" '
        'stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">'
        '<path d="M24 14.8a9.2 9.2 0 1 1-9.2 9.2" transform="translate(0,0)"/>'
        '<circle cx="24" cy="24" r="4.4"/>'
        '<path d="M24 10.5v3M24 34.5v3M10.5 24h3M34.5 24h3M14.2 14.2l2.1 2.1M31.7 31.7l2.1 2.1'
        'M33.8 14.2l-2.1 2.1M16.3 31.7l-2.1 2.1"/></g>',
    ),
    "app-store": tile(
        "gs", "#4FA0F2", "#2456C9",
        '<path d="M18 24h28l-2.4 20a4 4 0 0 1-4 3.5H24.4a4 4 0 0 1-4-3.5z" '
        'fill="#FFFFFF" fill-opacity="0.95"/>'
        '<path d="M25 24v-4a7 7 0 0 1 14 0v4" stroke="#FFFFFF" stroke-width="4"/>',
    ),
    "app-music": tile(
        "gm", "#F75C7E", "#C22E86",
        '<path d="M27 40V19l16-3.4V36" stroke="#FFFFFF" stroke-width="4"/>'
        '<circle cx="23.5" cy="41" r="5" fill="#FFFFFF"/>'
        '<circle cx="39.5" cy="37" r="5" fill="#FFFFFF"/>',
    ),
    "app-videos": tile(
        "gv", "#9B6BF3", "#6A35D9",
        '<path d="M26 21l17 11-17 11z" fill="#FFFFFF"/>',
    ),
    "app-photos": white_tile(
        '<g transform="translate(32,32)">'
        '<ellipse cx="0" cy="-8.5" rx="5.2" ry="8" fill="#F2536D"/>'
        '<ellipse cx="8" cy="-2.6" rx="5.2" ry="8" fill="#F7A53C" transform="rotate(72)"/>'
        '<ellipse cx="8" cy="-2.6" rx="5.2" ry="8" fill="#3EC28F" transform="rotate(144)"/>'
        '<ellipse cx="8" cy="-2.6" rx="5.2" ry="8" fill="#3D8BEB" transform="rotate(216)"/>'
        '<ellipse cx="8" cy="-2.6" rx="5.2" ry="8" fill="#9B6BF3" transform="rotate(288)"/>'
        "</g>",
    ),
    "app-calendar": white_tile(
        '<rect x="12" y="16" width="40" height="34" rx="7" fill="#FFFFFF" stroke="#E4574C" stroke-width="3"/>'
        '<path d="M12 25h40" stroke="#E4574C" stroke-width="3"/>'
        '<text x="32" y="44" font-family="Inter, sans-serif" font-size="16" font-weight="700" '
        'fill="#E4574C" text-anchor="middle">14</text>'
        '<path d="M21 12v7M43 12v7" stroke="#E4574C" stroke-width="3.4" stroke-linecap="round"/>',
    ),
    "app-weather": tile(
        "gw", "#63B3F5", "#3B7BD6",
        '<circle cx="25" cy="25" r="7.5" fill="#FFD34D"/>'
        '<path d="M20 44a7.5 7.5 0 0 1 .9-14.9 9.8 9.8 0 0 1 19-2.4A7.7 7.7 0 0 1 42 44z" '
        'fill="#FFFFFF"/>',
    ),
    "app-sparkle": tile(
        "gsp", "#9B6BF3", "#5B2ED9",
        '<path d="M32 14c1.3 8.6 5.4 12.7 14 14-8.6 1.3-12.7 5.4-14 14-1.3-8.6-5.4-12.7-14-14 '
        '8.6-1.3 12.7-5.4 14-14z" fill="#FFFFFF"/>',
    ),
    "app-code-studio": tile(
        "gc", "#5F7CF9", "#3A48C2",
        '<path d="M24 22l-9 10 9 10M40 22l9 10-9 10" stroke="#FFFFFF" stroke-width="4"/>'
        '<path d="M35 19l-6 26" stroke="#8FD0FF" stroke-width="3.4"/>',
    ),
    "app-design-studio": white_tile(
        '<circle cx="24" cy="27" r="8.5" fill="#F2536D"/>'
        '<rect x="31" y="31" width="15" height="15" rx="3.5" fill="#3D8BEB"/>'
        '<path d="M24 44l7-12" stroke="#F7A53C" stroke-width="3.6" stroke-linecap="round"/>',
    ),
    "app-chat-lounge": tile(
        "gch", "#43C79A", "#1F8FBA",
        '<path d="M16 22a6 6 0 0 1 6-6h20a6 6 0 0 1 6 6v12a6 6 0 0 1-6 6H28l-9 8v-8h-3a6 6 0 0 1 '
        '-6-6v-6" fill="#FFFFFF" fill-opacity="0.95"/>'
        '<circle cx="26" cy="28" r="2.2" fill="#2FA98C"/><circle cx="33" cy="28" r="2.2" fill="#2FA98C"/>'
        '<circle cx="40" cy="28" r="2.2" fill="#2FA98C"/>',
    ),
    "app-game-hub": tile(
        "gg", "#7A5CF5", "#4023B8",
        '<rect x="14" y="22" width="36" height="21" rx="10.5" fill="#FFFFFF" fill-opacity="0.95"/>'
        '<path d="M22 28v9M17.5 32.5h9" stroke="#6A48E8" stroke-width="3.2" stroke-linecap="round"/>'
        '<circle cx="41" cy="30" r="2.6" fill="#6A48E8"/><circle cx="41" cy="36" r="2.6" fill="#6A48E8"/>',
    ),
}


def media_thumbnail() -> str:
    body = (
        '<defs><linearGradient id="mt" x1="0" y1="0" x2="0" y2="1">'
        '<stop offset="0" stop-color="#101A3C"/><stop offset="0.55" stop-color="#2A3C74"/>'
        '<stop offset="1" stop-color="#4A5F9E"/></linearGradient></defs>'
        '<rect width="96" height="96" rx="16" fill="url(#mt)"/>'
        + "".join(
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="#FFFFFF" fill-opacity="{o}"/>'
            for x, y, r, o in (
                (18, 22, 1.4, 0.9), (34, 14, 1.1, 0.7), (52, 26, 1.5, 0.85), (70, 18, 1.1, 0.7),
                (82, 34, 1.3, 0.8), (24, 40, 1.0, 0.6), (60, 44, 1.2, 0.75), (44, 58, 1.0, 0.5),
                (78, 56, 1.1, 0.6), (14, 62, 1.2, 0.7),
            )
        )
        + '<path d="M0 96V78c14-8 26-14 40-14 22 0 34 12 56 16v16z" fill="#0C1430"/>'
        + '<path d="M0 96V86c20-6 34-10 52-10 18 0 30 6 44 12v8z" fill="#070B1D"/>'
    )
    return SVG.format(size=96, defs="", body=body)


def main(argv: list[str]) -> int:
    out_dir = pathlib.Path(argv[1]) if len(argv) > 1 else pathlib.Path(__file__).resolve().parent / "apps"
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, svg in ICONS.items():
        (out_dir / f"{name}.svg").write_text(svg, encoding="utf-8")
    (out_dir / "media-cover.svg").write_text(media_thumbnail(), encoding="utf-8")
    print(f"wrote {len(ICONS) + 1} app icons to {out_dir}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
