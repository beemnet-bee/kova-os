#!/usr/bin/env python3
"""Generate the Kova logo system from the approved artwork.

The mark is rebuilt as pure vector geometry traced from the approved
orbital-K artwork (scripts/trace_logo_reference.py -> traced_data.py):

* the faceted glassy K — silhouette, deep-navy facets, cyan stem strip,
  vivid and pale blade faces, violet tip, lavender edge and white tip face,
  each polygon carrying its own linear gradient fitted from the artwork;
* the orbit ring, an ellipse fitted to the artwork's ring pixels, split at
  the sparkle into a back arc (behind the K) and a front arc (over it);
* the four-point sparkle sitting on the ring;
* the glassy sphere backdrop on the deep-navy-to-pale scene;
* the "Kova OS" wordmark traced from the artwork itself, so the lockup
  renders identically in browsers, QtSvg and on GitHub without fonts;
* the "Dream · Create · Explore" tagline set in Space Grotesk outlines
  (fontTools) with the artwork's flanking lines.

Outputs (next to this script):
  kova-logo-scene.svg  full lockup with the background scene (hero, README)
  kova-symbol.svg      mark only (K + orbit + sparkle) on transparency

Run:  python3 branding/logo/generate_logo.py

SPDX-License-Identifier: GPL-3.0-or-later
SPDX-FileCopyrightText: Kova OS contributors
"""

from __future__ import annotations

import math
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from traced_data import BASE, BBOX, FACETS, LINES, RING, SILHOUETTE, SPARKLE, WORDMARK

FONTS = HERE.parent / "fonts" / "SpaceGrotesk"
MEDIUM = FONTS / "SpaceGrotesk-Medium.ttf"

W, H = 1536, 1024
SC, SR = 773.0, 389.0,  # glass sphere centre / radius (fitted from the rim)


# ---------------------------------------------------------------------------
# path helpers
# ---------------------------------------------------------------------------
def poly_path(poly) -> str:
    pts = [f"{x:.1f},{y:.1f}" for x, y in poly]
    return "M" + " L".join(pts) + " Z"


def contours_path(contours) -> str:
    """Multiple closed contours in one path (evenodd cuts glyph counters)."""
    return " ".join(poly_path(c) for c in contours)


def lin_grad(gid: str, g: dict, extra: str = "") -> str:
    """Linear gradient from a fitted p1/p2 + colour stops."""
    stops = "".join(
        f'<stop offset="{s["q"]}" stop-color="rgb({s["rgb"][0]},{s["rgb"][1]},{s["rgb"][2]})"/>'
        for s in g["stops"])
    return (f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" '
            f'x1="{g["p1"][0]}" y1="{g["p1"][1]}" '
            f'x2="{g["p2"][0]}" y2="{g["p2"][1]}">{stops}{extra}</linearGradient>')


# ---------------------------------------------------------------------------
# the faceted K — the traced silhouette is the clip; clean interior facets
# with artwork-tuned gradients are painted generously inside it, so the
# artwork's outer contour does all the edge work.
# ---------------------------------------------------------------------------
K_FACETS = [
    # stem right facet: deep navy upper two thirds, vivid blue below
    ("stemDark", [(560, 240), (652, 240), (668, 600), (545, 600)],
     '<linearGradient id="g-stemDark" gradientUnits="userSpaceOnUse" '
     'x1="580" y1="240" x2="600" y2="592">'
     '<stop offset="0" stop-color="#1E44A8"/><stop offset="0.4" stop-color="#123095"/>'
     '<stop offset="0.85" stop-color="#1650C8"/><stop offset="1" stop-color="#2E7BF2"/>'
     "</linearGradient>"),
    # bright cyan strip along the stem's left edge, bright at the tip point
    ("stemStrip", [(583, 200), (615, 245), (595, 330), (570, 460), (562, 610), (495, 610), (528, 330)],
     '<linearGradient id="g-stemStrip" gradientUnits="userSpaceOnUse" '
     'x1="560" y1="215" x2="545" y2="592">'
     '<stop offset="0" stop-color="#A8E2FF"/><stop offset="0.45" stop-color="#54ACF6"/>'
     '<stop offset="1" stop-color="#2382F2"/>'
     "</linearGradient>"),
    # dark underside wedge beneath the upper blade, meeting the lower blade
    ("wedge", [(560, 470), (914, 286), (922, 545)],
     '<linearGradient id="g-wedge" gradientUnits="userSpaceOnUse" '
     'x1="610" y1="460" x2="910" y2="440">'
     '<stop offset="0" stop-color="#203F9E"/><stop offset="1" stop-color="#10266F"/>'
     "</linearGradient>"),
    # lower blade: deep navy flowing to the violet tip
    ("armLow", [(560, 455), (1024, 556), (1034, 622), (988, 650), (668, 618), (548, 596)],
     '<linearGradient id="g-armLow" gradientUnits="userSpaceOnUse" '
     'x1="590" y1="555" x2="1018" y2="595">'
     '<stop offset="0" stop-color="#0C2168"/><stop offset="0.45" stop-color="#2F46B5"/>'
     '<stop offset="0.8" stop-color="#7C63E8"/><stop offset="1" stop-color="#AC90F6"/>'
     "</linearGradient>"),
    # light lavender edge highlight on the lower blade tip
    ("armLowEdge", [(948, 585), (1030, 596), (1000, 644), (940, 620)],
     '<linearGradient id="g-armLowEdge" gradientUnits="userSpaceOnUse" '
     'x1="945" y1="590" x2="1028" y2="615">'
     '<stop offset="0" stop-color="#B9A6F8"/><stop offset="1" stop-color="#E4DCFF"/>'
     "</linearGradient>"),
    # upper blade: one clean ribbon from the stem to the pale tip
    ("blade", [(612, 238), (672, 212), (800, 212), (905, 218), (968, 240),
               (990, 272), (895, 312), (775, 362), (645, 472), (612, 470)],
     '<linearGradient id="g-blade" gradientUnits="userSpaceOnUse" '
     'x1="620" y1="452" x2="940" y2="240">'
     '<stop offset="0" stop-color="#2E7FF0"/><stop offset="0.55" stop-color="#4E9AF5"/>'
     '<stop offset="0.85" stop-color="#9FCBFA"/><stop offset="1" stop-color="#DDEBFE"/>'
     "</linearGradient>"),
    # white tip face
    ("tipFace", [(900, 226), (962, 222), (972, 258), (910, 282)],
     '<linearGradient id="g-tipFace" gradientUnits="userSpaceOnUse" '
     'x1="905" y1="232" x2="960" y2="255">'
     '<stop offset="0" stop-color="#F4F7FF"/><stop offset="1" stop-color="#D8E6FC"/>'
     "</linearGradient>"),
]


def k_defs() -> str:
    out = [lin_grad("kovaBase", BASE)]
    out.extend(grad for _, _, grad in K_FACETS)
    return "".join(out)


def k_clip() -> str:
    return f'<clipPath id="kclip"><path d="{poly_path(SILHOUETTE[0])}"/></clipPath>'


def k_mark() -> str:
    parts = [f'<path d="{poly_path(SILHOUETTE[0])}" fill="url(#kovaBase)"/>']
    for name, poly, _grad in K_FACETS:
        pts = " L".join(f"{x},{y}" for x, y in poly)
        parts.append(f'<path d="M{pts} Z" fill="url(#g-{name})"/>')
    return '<g clip-path="url(#kclip)">' + "".join(parts) + "</g>"


# ---------------------------------------------------------------------------
# orbit ring, split at the sparkle into a back and a front arc
# ---------------------------------------------------------------------------
def ring_pt(angle_deg: float) -> tuple[float, float]:
    a = math.radians(angle_deg)
    return (RING["cx"] + RING["rx"] * math.cos(a),
            RING["cy"] + RING["ry"] * math.sin(a))


def ring_arc(a_from: float, a_to: float, sweep: int) -> str:
    """Arc between two parametric angles inside the rotated ring group."""
    x0, y0 = ring_pt(a_from)
    x1, y1 = ring_pt(a_to)
    delta = abs(a_to - a_from)
    large = 1 if delta > 180 else 0
    return (f"M {x0:.1f},{y0:.1f} A {RING['rx']:.1f} {RING['ry']:.1f} "
            f"0 {large} {sweep} {x1:.1f},{y1:.1f}")


SPARK_A = SPARKLE["angle"]
FRONT_END = SPARK_A - 360 + 216.4   # front arc runs on past the bottom/left
BACK_END = SPARK_A - 143.6          # back arc runs over the top

RING_GROUP_OPEN = (f'<g transform="rotate({RING["rot"]} {RING["cx"]} {RING["cy"]})">')

def ring_back() -> str:
    d = ring_arc(SPARK_A, BACK_END, sweep=0)
    return (RING_GROUP_OPEN
            + f'<path d="{d}" fill="none" stroke="#9FC2F5" stroke-width="13" '
              'stroke-linecap="round" opacity="0.15"/>'
            + f'<path d="{d}" fill="none" stroke="url(#ringGrad)" stroke-width="7" '
              'stroke-linecap="round" opacity="0.65"/>'
            + "</g>")


def ring_front() -> str:
    d = ring_arc(SPARK_A, SPARK_A + 216.4, sweep=1)
    return (RING_GROUP_OPEN
            + f'<path d="{d}" fill="none" stroke="#9FC2F5" stroke-width="13" '
              'stroke-linecap="round" opacity="0.16"/>'
            + f'<path d="{d}" fill="none" stroke="url(#ringGrad)" stroke-width="7" '
              'stroke-linecap="round"/>'
            + "</g>")


# ---------------------------------------------------------------------------
# sparkle (positioned on the ring by the tracer)
# ---------------------------------------------------------------------------
def sparkle() -> str:
    x, y = SPARKLE["x"], SPARKLE["y"]
    return f"""<circle cx="{x:.1f}" cy="{y:.1f}" r="48" fill="url(#starGlow)"/>
<path d="M{x:.1f} {y - 55:.1f} C {x + 6:.1f} {y - 17:.1f} {x + 13:.1f} {y - 8:.1f} {x + 45:.1f} {y:.1f}
         C {x + 13:.1f} {y + 8:.1f} {x + 6:.1f} {y + 17:.1f} {x:.1f} {y + 55:.1f}
         C {x - 6:.1f} {y + 17:.1f} {x - 13:.1f} {y + 8:.1f} {x - 45:.1f} {y:.1f}
         C {x - 13:.1f} {y - 8:.1f} {x - 6:.1f} {y - 17:.1f} {x:.1f} {y - 55:.1f} Z" fill="#FFFFFF"/>
<path d="M{x:.1f} {y - 26:.1f} C {x + 3:.1f} {y - 8:.1f} {x + 7:.1f} {y - 4:.1f} {x + 23:.1f} {y:.1f}
         C {x + 7:.1f} {y + 4:.1f} {x + 3:.1f} {y + 8:.1f} {x:.1f} {y + 26:.1f}
         C {x - 3:.1f} {y + 8:.1f} {x - 7:.1f} {y + 4:.1f} {x - 23:.1f} {y:.1f}
         C {x - 7:.1f} {y - 4:.1f} {x - 3:.1f} {y - 8:.1f} {x:.1f} {y - 26:.1f} Z" fill="#EAF1FF"/>"""


# ---------------------------------------------------------------------------
# glassy sphere backdrop
# ---------------------------------------------------------------------------
def sphere() -> str:
    return f"""<circle cx="{SC}" cy="{SR}" r="366" fill="url(#sphereGrad)"/>
<circle cx="{SC}" cy="{SR}" r="366" fill="none" stroke="#DCE7F8" stroke-width="2"
        opacity="0.3"/>
<path d="M419,294 A 366 366 0 0 1 648,45" fill="none" stroke="#EAF1FF"
      stroke-width="6" stroke-linecap="round" opacity="0.42"/>
<path d="M1053,154 A 366 366 0 0 1 1137,357" fill="none" stroke="#E4EDFC"
      stroke-width="5" stroke-linecap="round" opacity="0.32"/>"""


# ---------------------------------------------------------------------------
# tagline in real Space Grotesk outlines
# ---------------------------------------------------------------------------
def tagline_paths() -> tuple[list[str], float]:
    from fontTools.misc.transform import Transform
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    text = "Dream · Create · Explore"
    size, x0, baseline, target = 24.0, 500.0, 812.0, 540.0
    font = TTFont(str(MEDIUM))
    cmap = font.getBestCmap()
    glyphset = font.getGlyphSet()
    hmtx = font["hmtx"]
    scale = size / font["head"].unitsPerEm
    names = [cmap.get(ord(ch), cmap[ord("?")]) for ch in text]
    natural = sum(hmtx[n][0] * scale for n in names)
    track = (target - natural) / max(len(text) - 1, 1)
    paths, penx = [], x0
    for ch, name in zip(text, names):
        if ch != " ":
            spen = SVGPathPen(glyphset)
            tpen = TransformPen(spen, Transform(scale, 0, 0, -scale, penx, baseline))
            glyphset[name].draw(tpen)
            d = spen.getCommands()
            if d:
                paths.append(d)
        penx += hmtx[name][0] * scale + track
    return paths, penx - track - x0


# ---------------------------------------------------------------------------
# shared defs
# ---------------------------------------------------------------------------
DEFS = f"""<defs>
<linearGradient id="bgGrad" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#0A1122"/>
  <stop offset="0.42" stop-color="#24406E"/>
  <stop offset="0.75" stop-color="#7E9BC9"/>
  <stop offset="1" stop-color="#D8E1F1"/>
</linearGradient>
<radialGradient id="sphereGrad" cx="0.42" cy="0.16" r="1.05">
  <stop offset="0" stop-color="#5F7FC4" stop-opacity="0.5"/>
  <stop offset="0.55" stop-color="#33549C" stop-opacity="0.26"/>
  <stop offset="1" stop-color="#8FA6D5" stop-opacity="0.1"/>
</radialGradient>
<radialGradient id="shadowGrad">
  <stop offset="0" stop-color="#0A1436" stop-opacity="0.32"/>
  <stop offset="0.7" stop-color="#0A1436" stop-opacity="0.12"/>
  <stop offset="1" stop-color="#0A1436" stop-opacity="0"/>
</radialGradient>
<linearGradient id="ringGrad" gradientUnits="userSpaceOnUse"
      x1="440" y1="580" x2="1150" y2="230">
  <stop offset="0" stop-color="#D6E6FF"/>
  <stop offset="0.5" stop-color="#FFFFFF"/>
  <stop offset="1" stop-color="#A9C6F2"/>
</linearGradient>
<radialGradient id="starGlow">
  <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.95"/>
  <stop offset="0.4" stop-color="#CFE3FF" stop-opacity="0.5"/>
  <stop offset="1" stop-color="#CFE3FF" stop-opacity="0"/>
</radialGradient>
<linearGradient id="osGrad" gradientUnits="userSpaceOnUse" x1="872" y1="0" x2="1126" y2="0">
  <stop offset="0" stop-color="#3D7BF8"/>
  <stop offset="1" stop-color="#9B5BF7"/>
</linearGradient>
{k_defs()}
{k_clip()}
</defs>"""


def scene_body() -> str:
    tag_paths, _ = tagline_paths()
    tag = "".join(f'<path d="{d}" fill="#7C8DB6"/>' for d in tag_paths)
    lines = "".join(
        f'<rect x="{x0}" y="803" width="{x1 - x0}" height="3" rx="1.5" '
        'fill="#8FA3D4" opacity="0.9"/>'
        for x0, _, x1, _ in LINES)
    return f"""<rect width="{W}" height="{H}" fill="url(#bgGrad)"/>
<path d="M0,905 C 300,850 520,930 780,905 C 1040,880 1260,930 1536,880 L1536,1024 L0,1024 Z" fill="#B7C7E8" opacity="0.5"/>
<path d="M0,960 C 320,915 560,975 860,950 C 1160,925 1330,970 1536,935 L1536,1024 L0,1024 Z" fill="#D6E0F2" opacity="0.55"/>
{sphere()}
{ring_back()}
<ellipse cx="745" cy="648" rx="310" ry="44" fill="url(#shadowGrad)"/>
{k_mark()}
{ring_front()}
{sparkle()}
<g fill-rule="evenodd">
  <path d="{contours_path(WORDMARK['kova'])}" fill="#111A31"/>
  <path d="{contours_path(WORDMARK['os'])}" fill="url(#osGrad)"/>
</g>
{tag}
{lines}
"""


def symbol_viewbox() -> str:
    xs, ys = [], []
    for deg in range(0, 360, 2):
        a = math.radians(deg)
        lx, ly = RING["rx"] * math.cos(a), RING["ry"] * math.sin(a)
        c, sn = math.cos(math.radians(RING["rot"])), math.sin(math.radians(RING["rot"]))
        xs.append(RING["cx"] + lx * c - ly * sn)
        ys.append(RING["cy"] + lx * sn + ly * c)
    for poly in SILHOUETTE:
        xs.extend(p[0] for p in poly)
        ys.extend(p[1] for p in poly)
    sx, sy = SPARKLE["x"], SPARKLE["y"]
    xs += [sx - 50, sx + 50]
    ys += [sy - 58, sy + 58]
    pad = 14
    x0, y0 = min(xs) - pad, min(ys) - pad
    w, h = max(xs) - min(xs) + 2 * pad, max(ys) - min(ys) + 2 * pad
    return f'viewBox="{x0:.0f} {y0:.0f} {w:.0f} {h:.0f}"'


SCENE = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
         f'viewBox="0 0 {W} {H}">{DEFS}{scene_body()}</svg>\n')
SYMBOL = (f'<svg xmlns="http://www.w3.org/2000/svg" {symbol_viewbox()}>'
          f'{DEFS}{ring_back()}{k_mark()}{ring_front()}{sparkle()}</svg>\n')


def main(argv: list[str]) -> int:
    out = pathlib.Path(argv[1]) if len(argv) > 1 else HERE
    out.mkdir(parents=True, exist_ok=True)
    (out / "kova-logo-scene.svg").write_text(SCENE, encoding="utf-8")
    (out / "kova-symbol.svg").write_text(SYMBOL, encoding="utf-8")
    print(f"wrote kova-logo-scene.svg ({len(SCENE) // 1024} KB) and "
          f"kova-symbol.svg ({len(SYMBOL) // 1024} KB) to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
