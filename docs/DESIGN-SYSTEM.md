# Kova design system

The design system is defined once, in `desktop/designsystem/ui/Theme.qml`,
and consumed through the `Kova.Ui` module. This document explains the
tokens and how to use them.

## Direction

- Premium, minimalist, futuristic and elegant.
- Light theme by default; a complete dark theme.
- Translucent "glass" surfaces used selectively: panels and the dock frost
  the wallpaper behind them; text surfaces stay readable.
- Restrained blue and violet accents on neutral white, silver and light gray.
- High-quality typography, generous spacing, smooth but quick motion.

## Tokens

All values are in the `Theme` singleton. Sizes are designed for a 1920×1080
screen and scaled with `Theme.px()`, so they stay proportional on other
resolutions (scale is clamped to at least 0.75).

### Colors

| Token             | Light      | Dark       | Use                                   |
|-------------------|------------|------------|---------------------------------------|
| `windowBackground`| `#F3F5FA`  | `#0F121A`  | Base background                       |
| `surface`         | `#FFFFFF`  | `#171B26`  | Opaque cards, tiles                   |
| `surfaceAlt`      | `#F1F3F8`  | `#1E2330`  | Hovered or secondary surfaces         |
| `glassTint`       | white 62%  | navy 62%   | Translucent panels                    |
| `glassTintStrong` | white 80%  | navy 82%   | Panels with dense text                |
| `glassBorder`     | ink 8%     | white 10%  | 1 px outline of glass panels          |
| `textPrimary`     | `#1B1F2A`  | `#F2F4F8`  | Main text                             |
| `textSecondary`   | `#5B6475`  | `#A9B1C2`  | Secondary text                        |
| `textTertiary`    | `#8A93A6`  | `#7B8397`  | Hints, placeholders                   |
| `accent`          | `#2F7CF6`  | `#4C8DFF`  | Primary accent, active states         |
| `accentViolet`    | `#7C5CFC`  | `#9B7DFF`  | Secondary accent, gradients           |
| `accentSoft`      | blue 12%   | blue 18%   | Selected item background              |
| `success` / `warning` / `danger` | `#2FBF71` / `#F5A524` / `#E5484D` | lighter in dark | Status |
| `separator`       | ink 10%    | white 10%  | Dividers                              |

Components read the active palette as `Theme.p.<token>`. The palette
switches automatically when `Theme.mode` is `light`, `dark` or `system`.

Contrast requirements are enforced by tests: body text pairs reach at least
4.5:1 against their surface in both palettes; white text on the accent
colors reaches at least 3:1 (used for large glyphs and icons).

### Typography

The typeface is **Inter**, bundled with the design system under the SIL
Open Font License 1.1 (`branding/fonts/Inter`); weights Light through Bold
are registered at start-up. The platform fallback applies when the bundled
files are unavailable.

| Token             | Size   | Typical use                     |
|-------------------|--------|---------------------------------|
| `fontSizeDisplay` | 96 px  | Desktop clock                   |
| `fontSizeTitle`   | 20 px  | Product name, panel headers    |
| `fontSizeHeading` | 16 px  | Section titles, clock in bar   |
| `fontSizeBody`    | 14 px  | Controls, list items           |
| `fontSizeCaption` | 12 px  | Labels, secondary text         |
| `fontSizeMicro`   | 10 px  | Badges                         |

### Spacing, radii, icons, motion

| Group      | Tokens                                                   |
|------------|----------------------------------------------------------|
| Spacing    | `spaceXs` 4, `spaceSm` 8, `spaceMd` 12, `spaceLg` 16, `spaceXl` 24, `spaceXxl` 32, `spaceXxxl` 48 |
| Radii      | `radiusSm` 8, `radiusMd` 12, `radiusLg` 16, `radiusXl` 22, `radiusPill` 999 |
| Icons      | `iconSizeSm` 16, `iconSizeMd` 20, `iconSizeLg` 24, `iconSizeXl` 32, `iconSizeTile` 48 |
| Motion     | `durationFast` 120 ms, `durationNormal` 220 ms, `durationSlow` 360 ms; easing curves `easingStandard`, `easingDecelerate`, `easingAccelerate` |
| Shadows    | `shadowBlur`, `shadowOffset` (soft layered shadows under elevated panels) |

## Components

| Component      | Purpose                                                        |
|----------------|----------------------------------------------------------------|
| `GlassPanel`   | Frosted surface with tint, outline, highlight and shadow. `squareBottom` gives the dock its flush bottom corners; `strong` raises the tint for dense text. |
| `Icon`         | Any icon of the Kova family, tinted to any color at any size. |
| `AppTile`      | Icon tile with label for applications and shortcuts.           |
| `KovaButton`   | Push button with hover, focus and keyboard activation.         |
| `KovaSlider`   | Slider with accent fill and keyboard support.                   |

## Accessibility

- **Light / dark / system theme** through `Theme.mode`.
- **Reduced transparency** (`Theme.reducedTransparency`) turns glass into
  opaque surfaces.
- **Reduced motion** (`Theme.reducedMotion`) sets all durations to zero.
- **Scalable UI**: all sizes pass through `Theme.px()`.
- **Keyboard navigation**: the launcher grid supports arrow keys, Enter and
  Escape; controls use `Accessible` properties.
- High contrast mode is reserved in the tokens and implemented with the
  Settings application.

## Icons and branding

The icon family (`branding/icons/kova`) is original, drawn on a 24×24 grid
with a common stroke (1.75, round caps and joins) and generated by
`branding/icons/generate_icons.py`. Icons use `currentColor` so they can be
tinted at run time. The logo system is generated by
`branding/logo/generate_logo.py`; the symbol is a rounded tile with a
geometric "K". Application icons (`branding/icons/apps`,
`generate_app_icons.py`) are the colorful tiles used by the launcher, dock
and recommended lists. Wallpapers are original procedural landscapes
generated by `branding/wallpapers/generate_wallpapers.py`.
