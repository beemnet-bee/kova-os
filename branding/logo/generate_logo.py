#!/usr/bin/env python3
"""Generate the Kova logo system: a typed pixel wordmark.

"KOVA" is set in a chunky pixel alphabet (6x7 grids per letter, square
pixels) with the stepped mint-to-teal gradient and scattered pixel
confetti of the theme it follows, on a near-black green scene:

  kova-logo-scene.svg  hero lockup: wordmark + confetti + tagline
  kova-symbol.svg      the KOVA wordmark alone, on transparency

The tagline and subline are set in real Cascadia Mono outlines via
fontTools, so the scene renders identically everywhere with no fonts.

Run:  python3 branding/logo/generate_logo.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
FONTS = HERE.parent / "fonts" / "CascadiaMono"
MONO = FONTS / "CascadiaMono-Regular.ttf"

# ---------------------------------------------------------------------------
# the pixel alphabet (6 wide x 7 tall)
# ---------------------------------------------------------------------------
GLYPHS = {
    "K": ["XX...XX",
          "XX..XX.",
          "XX.XX..",
          "XXXXXX.",
          "XX.XX..",
          "XX..XX.",
          "XX...XX"],
    "O": [".XXXXX.",
          "XX...XX",
          "XX...XX",
          "XX...XX",
          "XX...XX",
          "XX...XX",
          ".XXXXX."],
    "V": ["XX...XX",
          "XX...XX",
          "XX...XX",
          ".XX.XX.",
          ".XX.XX.",
          "..XXXX.",
          "...XX.."],
    "A": [".XXXXX.",
          "XX...XX",
          "XX...XX",
          "XXXXXXX",
          "XX...XX",
          "XX...XX",
          "XX...XX"],
}
GLYPH_W, GLYPH_H = 7, 7
TRACK = 2  # pixel columns between letters


def word_geometry(word: str) -> tuple[int, int]:
    """Pixel width/height of a word at 1x pixel scale."""
    return (len(word) * GLYPH_W + (len(word) - 1) * TRACK), GLYPH_H


def word_path(word: str, x0: float, y0: float, px: float) -> str:
    """All pixels of the word as one path of unit squares."""
    cmds = []
    cx = x0
    for ch in word:
        grid = GLYPHS[ch]
        for row, cells in enumerate(grid):
            for col, cell in enumerate(cells):
                if cell == "X":
                    x = cx + col * px
                    y = y0 + row * px
                    cmds.append(f"M{x:.1f} {y:.1f}h{px:.1f}v{px:.1f}h-{px:.1f}z")
        cx += (GLYPH_W + TRACK) * px
    return "".join(cmds)


# theme (sampled from the reference this style follows)
BG = "#090F0D"
GRAD = [("#BCD6CB", 0.00), ("#84B49E", 0.22), ("#509475", 0.47),
        ("#35614D", 0.72), ("#1E372C", 0.92)]
CONFETTI = ["#35614D", "#27523F", "#1B3D30", "#509475"]
CREAM = "#F7E8B2"
SAGE = "#C1C497"


def grad_def(gid: str, y0: float, y1: float) -> str:
    """The theme's stepped gradient: hard stops, like banded pixels."""
    stops = []
    for i, (color, off) in enumerate(GRAD):
        hi = GRAD[i + 1][1] if i + 1 < len(GRAD) else 1.0
        stops.append(f'<stop offset="{off}" stop-color="{color}"/>')
        stops.append(f'<stop offset="{hi:.2f}" stop-color="{color}"/>')
    return (f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" '
            f'x1="0" y1="{y0:.1f}" x2="0" y2="{y1:.1f}">{"".join(stops)}</linearGradient>')


def confetti(seed: int, n: int, w: float, h: float, px: float) -> str:
    """Deterministically scattered pixel squares, like the theme's stars."""
    state = seed

    def rnd(m: int) -> int:
        nonlocal state
        state = (state * 1103515245 + 12345) % (1 << 31)
        return state % m

    out = []
    for _ in range(n):
        size = (2 + rnd(4)) * px / 2
        x = rnd(int(w)) + px / 2
        y = rnd(int(h)) + px / 2
        color = CONFETTI[rnd(len(CONFETTI))]
        op = 0.5 + rnd(50) / 100
        out.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{size:.1f}" '
                   f'height="{size:.1f}" fill="{color}" opacity="{op:.2f}"/>')
    return "".join(out)


# ---------------------------------------------------------------------------
# tagline / subline in real Cascadia Mono outlines
# ---------------------------------------------------------------------------
def mono_outlines(text: str, size: float, x: float, baseline: float
                  ) -> tuple[list[str], float]:
    from fontTools.misc.transform import Transform
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    font = TTFont(str(MONO))
    cmap = font.getBestCmap()
    glyphset = font.getGlyphSet()
    hmtx = font["hmtx"]
    scale = size / font["head"].unitsPerEm
    names = [cmap.get(ord(ch), cmap[ord("?")]) for ch in text]
    paths, penx = [], x
    for ch, name in zip(text, names):
        if ch != " ":
            spen = SVGPathPen(glyphset)
            tpen = TransformPen(spen, Transform(scale, 0, 0, -scale, penx, baseline))
            glyphset[name].draw(tpen)
            d = spen.getCommands()
            if d:
                paths.append(d)
        penx += hmtx[name][0] * scale
    return paths, penx - x


# ---------------------------------------------------------------------------
# scene 1200x630 (the theme's hero proportions)
# ---------------------------------------------------------------------------
W, H = 1200, 630
PX = 26.0
word_w, word_h = word_geometry("KOVA")
WX0 = (W - word_w * PX) / 2
WY0 = 108.0

TAG_SIZE = 36.0
TAG_TEXT = "Dream · Create · Explore"
SUB_SIZE = 22.0
SUB_TEXT = "The desktop OS for the age of agents."

DEFS = f"""<defs>
<linearGradient id="bgV" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{BG}"/>
  <stop offset="1" stop-color="#0A1310"/>
</linearGradient>
{grad_def("kovaGrad", WY0, WY0 + word_h * PX)}
</defs>"""


def scene() -> str:
    tag_paths, tag_w = mono_outlines(TAG_TEXT, TAG_SIZE, 0, 0)
    sub_paths, sub_w = mono_outlines(SUB_TEXT, SUB_SIZE, 0, 0)
    tag_base = WY0 + word_h * PX + 122
    sub_base = tag_base + 60
    tag_x = (W - tag_w) / 2
    sub_x = (W - sub_w) / 2
    tag = "".join(f'<path d="{d}" fill="{CREAM}"/>' for d in tag_paths)
    sub = "".join(f'<path d="{d}" fill="{SAGE}" opacity="0.9"/>' for d in sub_paths)
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
        f'viewBox="0 0 {W} {H}">'
        + DEFS
        + f'<rect width="{W}" height="{H}" rx="24" fill="url(#bgV)"/>'
        + confetti(20260101, 90, W, H, 8)
        + f'<path d="{word_path("KOVA", WX0, WY0, PX)}" fill="url(#kovaGrad)"/>'
        + f'<g transform="translate({tag_x:.1f} {tag_base:.1f})">' + tag + "</g>"
        + f'<g transform="translate({sub_x:.1f} {sub_base:.1f})">' + sub + "</g>"
        + "</svg>\n")


def symbol() -> str:
    sw, sh = word_geometry("KOVA")
    px = 10.0
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {sw * px:.0f} {sh * px:.0f}">'
        + f"<defs>{grad_def('kovaGrad', 0, sh * px)}</defs>"
        + f'<path d="{word_path("KOVA", 0, 0, px)}" fill="url(#kovaGrad)"/>'
        + "</svg>\n")


def main(argv: list[str]) -> int:
    out = pathlib.Path(argv[1]) if len(argv) > 1 else HERE
    out.mkdir(parents=True, exist_ok=True)
    scene_svg = scene()
    symbol_svg = symbol()
    (out / "kova-logo-scene.svg").write_text(scene_svg, encoding="utf-8")
    (out / "kova-symbol.svg").write_text(symbol_svg, encoding="utf-8")
    print(f"wrote kova-logo-scene.svg ({len(scene_svg) // 1024} KB) and "
          f"kova-symbol.svg ({len(symbol_svg) // 1024} KB) to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
