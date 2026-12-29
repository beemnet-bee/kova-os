#!/usr/bin/env python3
"""Generate the Kova icon family as SVG files.

Every icon is drawn on a 24x24 grid with the same stroke width, line caps and
joins so the family has a consistent visual weight. Icons inherit their colour
from ``currentColor``, which lets QML tint them for light and dark surfaces.

Run from anywhere:  python3 branding/icons/generate_icons.py
Outputs are written next to this script and committed, so applications never
need Python at build time.

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import math
import pathlib
import sys

STROKE = 1.75
VIEW = 24


def star_path(cx: float, cy: float, outer: float, inner: float, points: int = 5,
              rotation: float = -90.0) -> str:
    """Path for a centred star polygon with alternating outer and inner radii."""
    coords = []
    for i in range(points * 2):
        radius = outer if i % 2 == 0 else inner
        angle = math.radians(rotation + i * 180.0 / points)
        coords.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    body = " ".join(f"{x:.2f} {y:.2f}" for x, y in coords)
    return f'<path d="M{body} Z"/>'


def gear_path(cx: float, cy: float, root_r: float, tip_r: float, teeth: int = 8) -> str:
    """Path for a gear outline with flat-topped teeth."""
    pts = []
    step = 360.0 / teeth
    # Each tooth spans: root -> flank -> tip -> flank -> root
    profile = ((0.00, root_r), (0.22, root_r), (0.30, tip_r), (0.70, tip_r), (0.78, root_r))
    for t in range(teeth):
        for offset, radius in profile:
            angle = math.radians(t * step + offset * step)
            pts.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    body = " ".join(f"{x:.2f} {y:.2f}" for x, y in pts)
    return f'<path d="M{body} Z"/>'


def sparkle_path(cx: float, cy: float, radius: float) -> str:
    """Four-point sparkle with concave sides."""
    k = 0.18
    return (
        f'<path d="M{cx} {cy - radius} '
        f'C{cx + k} {cy - radius * 0.45} {cx + radius * 0.45} {cy - k} {cx + radius} {cy} '
        f'C{cx + radius * 0.45} {cy + k} {cx + k} {cy + radius * 0.45} {cx} {cy + radius} '
        f'C{cx - k} {cy + radius * 0.45} {cx - radius * 0.45} {cy + k} {cx - radius} {cy} '
        f'C{cx - radius * 0.45} {cy - k} {cx - k} {cy - radius * 0.45} {cx} {cy - radius} Z"/>'
    )


# Each value is the inner SVG markup of one icon. Elements that must be filled
# carry fill="currentColor" stroke="none"; everything else is stroked.
ICONS: dict[str, str] = {
    # --- system status -----------------------------------------------------
    "search": '<circle cx="11" cy="11" r="6.5"/><path d="M15.8 15.8 20 20"/>',
    "wifi": (
        '<path d="M3.5 9.5C8.3 5.1 15.7 5.1 20.5 9.5"/>'
        '<path d="M6.8 13C9.9 10.4 14.1 10.4 17.2 13"/>'
        '<path d="M10 16.4c1.2-.9 2.8-.9 4 0"/>'
        '<circle cx="12" cy="19.3" r="1.1" fill="currentColor" stroke="none"/>'
    ),
    "bluetooth": '<path d="M7 7.5 17 16.5 12 21V3l5 4.5-10 9"/>',
    "sound": (
        '<path d="M4 9.5h3.5l5-4v13l-5-4H4z"/>'
        '<path d="M15.5 9.3c1.6 1.3 1.6 4.1 0 5.4"/>'
        '<path d="M18.2 7.2c2.6 2.5 2.6 7.1 0 9.6"/>'
    ),
    "battery": (
        '<rect x="3" y="8" width="16" height="8" rx="2"/>'
        '<path d="M21 11v2"/>'
    ),
    "battery-full": (
        '<rect x="3" y="8" width="16" height="8" rx="2"/>'
        '<path d="M21 11v2"/>'
        '<rect x="5" y="10" width="9" height="4" rx="1" fill="currentColor" stroke="none"/>'
    ),
    "sun": (
        '<circle cx="12" cy="12" r="4"/>'
        '<path d="M12 2.5v2.5M12 19v2.5M2.5 12H5M19 12h2.5M5.3 5.3l1.8 1.8M16.9 16.9l1.8 1.8M18.7 5.3l-1.8 1.8M7.1 16.9l-1.8 1.8"/>'
    ),
    "moon": '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/>',
    "power": '<path d="M12 3v8"/><path d="M7 5.8a8 8 0 1 0 10 0"/>',
    "airplane": (
        '<path d="M12 3l1.6 6.2 6.9 3.3v2l-6.9-1.8-.6 5.6 2.5 2V22L12 21l-3.5 1v-1.7l2.5-2-.6-5.6L3.5 14.5v-2l6.9-3.3z" fill="currentColor" stroke="none"/>'
    ),
    "battery-saver": (
        '<path d="M5.5 18.5C5.5 9.5 12 5 20 5c0 8.5-5 13.5-12.5 13.5"/>'
        '<path d="M5.5 18.5c2-4.5 5.5-7.5 9.5-9.5"/>'
    ),
    "bell": (
        '<path d="M6.5 10a5.5 5.5 0 0 1 11 0v4l1.5 3h-14l1.5-3z"/>'
        '<path d="M10 19.5a2 2 0 0 0 4 0"/>'
    ),
    "check": '<path d="M5 12.5 10 17.5 19 7.5"/>',
    "close": '<path d="M6 6l12 12M18 6 6 18"/>',
    "chevron-right": '<path d="M9 6l6 6-6 6"/>',
    "chevron-down": '<path d="M6 9l6 6 6-6"/>',
    "chevron-left": '<path d="M15 6l-6 6 6 6"/>',
    "arrow-right": '<path d="M4 12h16M14 6l6 6-6 6"/>',
    "more": (
        '<circle cx="5" cy="12" r="1.3" fill="currentColor" stroke="none"/>'
        '<circle cx="12" cy="12" r="1.3" fill="currentColor" stroke="none"/>'
        '<circle cx="19" cy="12" r="1.3" fill="currentColor" stroke="none"/>'
    ),
    "sparkle": sparkle_path(12, 12, 9.5),
    "info": '<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5.5"/><circle cx="12" cy="7.8" r="1" fill="currentColor" stroke="none"/>',
    # --- navigation and shell ---------------------------------------------
    "home": '<path d="M4 11 12 4l8 7"/><path d="M6 9.5V20h12V9.5"/>',
    "grid": (
        '<rect x="4" y="4" width="7" height="7" rx="2"/>'
        '<rect x="13" y="4" width="7" height="7" rx="2"/>'
        '<rect x="4" y="13" width="7" height="7" rx="2"/>'
        '<rect x="13" y="13" width="7" height="7" rx="2"/>'
    ),
    "list": (
        '<path d="M9 6h11M9 12h11M9 18h11"/>'
        '<circle cx="4.5" cy="6" r="1.1" fill="currentColor" stroke="none"/>'
        '<circle cx="4.5" cy="12" r="1.1" fill="currentColor" stroke="none"/>'
        '<circle cx="4.5" cy="18" r="1.1" fill="currentColor" stroke="none"/>'
    ),
    "star": star_path(12, 12.3, 9.5, 4.3),
    "settings": gear_path(12, 12, 7.2, 9.8) + '<circle cx="12" cy="12" r="3.3"/>',
    "tools": (
        '<path d="M14.7 4.3a4.6 4.6 0 0 0-5.8 5.9L4 15.1a2.1 2.1 0 0 0 3 3l4.9-4.9a4.6 4.6 0 0 0 5.9-5.8l-2.9 2.9-2.3-.6-.6-2.3z"/>'
    ),
    "media": '<circle cx="12" cy="12" r="8.5"/><path d="M10 8.5 16 12l-6 3.5z" fill="currentColor" stroke="none"/>',
    "apps": '<circle cx="12" cy="12" r="8.5"/><path d="M8 12.5l2.6 2.6L16.5 9"/>',
    "system": '<circle cx="12" cy="12" r="3"/><path d="M12 3.5v3M12 17.5v3M3.5 12h3M17.5 12h3M6 6l2.1 2.1M15.9 15.9 18 18M18 6l-2.1 2.1M8.1 15.9 6 18"/>',
    "monitor": (
        '<rect x="3" y="4.5" width="18" height="12.5" rx="2"/>'
        '<path d="M9 20.5h6M12 17v3.5"/>'
    ),
    "user": (
        '<circle cx="12" cy="8.5" r="3.75"/>'
        '<path d="M4.5 20.5c1-4 4-5.5 7.5-5.5s6.5 1.5 7.5 5.5"/>'
    ),
    "lock": (
        '<rect x="5" y="11" width="14" height="9.5" rx="2"/>'
        '<path d="M8 11V8a4 4 0 0 1 8 0v3"/>'
    ),
    "logout": (
        '<path d="M9 4.5H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h3"/>'
        '<path d="M15 8l4 4-4 4M9 12h10"/>'
    ),
    "restart": '<path d="M5.5 7.5A8 8 0 1 1 4.5 14"/><path d="M5.5 3v4.5H10"/>',
    # --- applications ------------------------------------------------------
    "folder": '<path d="M3 7a2 2 0 0 1 2-2h4.5l2 2.5H19a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
    "file": (
        '<path d="M6.5 3.5h7L18 8v11a1.5 1.5 0 0 1-1.5 1.5h-10A1.5 1.5 0 0 1 5 19V5a1.5 1.5 0 0 1 1.5-1.5z"/>'
        '<path d="M13.5 3.5V8H18"/>'
    ),
    "terminal": (
        '<rect x="3" y="4" width="18" height="16" rx="2.5"/>'
        '<path d="M7 9l3 3-3 3M12.5 15.5H17"/>'
    ),
    "store": (
        '<path d="M5 8h14l-1 12.5H6z"/>'
        '<path d="M9 8V6.5a3 3 0 0 1 6 0V8"/>'
    ),
    "trash": (
        '<path d="M4.5 7h15"/>'
        '<path d="M9.5 7V4.5h5V7"/>'
        '<path d="M6 7l1 13.5h10L18 7"/>'
        '<path d="M10 10.5v7M14 10.5v7"/>'
    ),
    "calendar": (
        '<rect x="3.5" y="5" width="17" height="15.5" rx="2"/>'
        '<path d="M3.5 9.5h17M8 3.5v3M16 3.5v3"/>'
        '<rect x="7.5" y="12.5" width="3" height="3" rx="0.8" fill="currentColor" stroke="none"/>'
    ),
    "image": (
        '<rect x="3.5" y="4.5" width="17" height="15" rx="2"/>'
        '<circle cx="8.5" cy="9.5" r="1.6"/>'
        '<path d="M4.5 17.5 10 12l3.5 3.5L16 13l4 4"/>'
    ),
    "cloud-sun": (
        '<circle cx="7.5" cy="7.5" r="2.5"/>'
        '<path d="M7.5 2.5v1.2M2.5 7.5h1.2M4 4l.8.8M11 4l-.8.8"/>'
        '<path d="M8 20a3.5 3.5 0 0 1 .4-7 4.6 4.6 0 0 1 8.9-1.1A3.6 3.6 0 0 1 17.5 20z"/>'
    ),
    "music": (
        '<path d="M9 17.5v-11l10-2v11"/>'
        '<circle cx="6.5" cy="17.5" r="2.5"/>'
        '<circle cx="16.5" cy="15.5" r="2.5"/>'
    ),
    "play": '<path d="M8 5.5 18.5 12 8 18.5z" fill="currentColor" stroke="none"/>',
    "pause": (
        '<rect x="6.5" y="5" width="4" height="14" rx="1.2" fill="currentColor" stroke="none"/>'
        '<rect x="13.5" y="5" width="4" height="14" rx="1.2" fill="currentColor" stroke="none"/>'
    ),
    "skip-back": (
        '<path d="M18 6 9 12l9 6z" fill="currentColor" stroke="none"/>'
        '<path d="M6 5.5v13"/>'
    ),
    "skip-next": (
        '<path d="M6 6l9 6-9 6z" fill="currentColor" stroke="none"/>'
        '<path d="M18 5.5v13"/>'
    ),
    "video": (
        '<rect x="3" y="6" width="12.5" height="12" rx="2"/>'
        '<path d="M15.5 10.5 21 7.5v9l-5.5-3"/>'
    ),
    "globe": (
        '<circle cx="12" cy="12" r="8.5"/>'
        '<ellipse cx="12" cy="12" rx="3.8" ry="8.5"/>'
        '<path d="M3.5 12h17"/>'
    ),
    "code": '<path d="M8.5 7 3.5 12l5 5M15.5 7l5 5-5 5M13.5 5l-3 14"/>',
    "clock": '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v5l3.5 2"/>',
    "activity": '<path d="M3 13h4l3-7 4 12 3-7h4"/>',
    "cpu": (
        '<rect x="7" y="7" width="10" height="10" rx="2"/>'
        '<path d="M10 3v4M14 3v4M10 17v4M14 17v4M3 10h4M3 14h4M17 10h4M17 14h4"/>'
    ),
}

TEMPLATE = (
    '<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" '
    'viewBox="0 0 {view} {view}" fill="none" stroke="currentColor" '
    'stroke-width="{stroke}" stroke-linecap="round" stroke-linejoin="round">'
    "{body}</svg>\n"
)


def main(argv: list[str]) -> int:
    out_dir = pathlib.Path(argv[1]) if len(argv) > 1 else pathlib.Path(__file__).resolve().parent / "kova"
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, body in ICONS.items():
        (out_dir / f"{name}.svg").write_text(
            TEMPLATE.format(size=VIEW, view=VIEW, stroke=STROKE, body=body), encoding="utf-8"
        )
    print(f"wrote {len(ICONS)} icons to {out_dir}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
