pragma Singleton
import QtQuick

/**
 * Kova design tokens.
 *
 * Single source of truth for colours, typography, spacing, radii, shadows,
 * motion and icon sizes. Components must read values from here instead of
 * hardcoding their own, so the whole desktop follows one design system.
 *
 * Palette variants: light (default) and dark. Accessibility variants:
 * reduced transparency, reduced motion and high contrast.
 */
QtObject {
    id: root

    // ---- Appearance mode ------------------------------------------------
    // "system" follows the platform colour scheme.
    property string mode: "system"
    readonly property bool isDark: mode === "dark"
        || (mode === "system" && Application.styleHints.colorScheme === Qt.Dark)

    property bool reducedTransparency: false
    property bool reducedMotion: false
    property bool highContrast: false

    // ---- Scaling ---------------------------------------------------------
    // The layout is designed at 1920x1080 and scales proportionally, with a
    // lower bound so that small windows remain legible. `density` is the
    // user's interface scale preference (Compact/Standard/Large in
    // Personalisation); the compact default keeps more of the desktop
    // visible.
    property real scale: 1
    property real density: 0.85
    function fitScale(width, height) {
        scale = Math.max(0.75, Math.min(width / 1920, height / 1080))
    }
    function px(value) {
        return Math.round(value * scale * density)
    }

    // ---- Typography ------------------------------------------------------
    // Space Grotesk is the default; Quicksand and Cascadia Mono are bundled
    // as well and can be selected in Personalisation. All three are
    // licensed under the SIL Open Font License.
    property string fontFamily: "Space Grotesk"
    readonly property real fontSizeDisplay: px(96)
    readonly property real fontSizeTitle: px(20)
    readonly property real fontSizeHeading: px(16)
    readonly property real fontSizeBody: px(14)
    readonly property real fontSizeCaption: px(12)
    readonly property real fontSizeMicro: px(10)

    // ---- Spacing ---------------------------------------------------------
    readonly property int spaceXs: px(4)
    readonly property int spaceSm: px(8)
    readonly property int spaceMd: px(12)
    readonly property int spaceLg: px(16)
    readonly property int spaceXl: px(24)
    readonly property int spaceXxl: px(32)
    readonly property int spaceXxxl: px(48)

    // ---- Radii and sizes -------------------------------------------------
    readonly property int radiusSm: px(8)
    readonly property int radiusMd: px(12)
    readonly property int radiusLg: px(16)
    readonly property int radiusXl: px(22)
    readonly property int radiusPill: 999

    readonly property int iconSizeSm: px(16)
    readonly property int iconSizeMd: px(20)
    readonly property int iconSizeLg: px(24)
    readonly property int iconSizeXl: px(32)
    readonly property int iconSizeTile: px(48)

    // ---- Motion ----------------------------------------------------------
    readonly property int durationFast: reducedMotion ? 0 : px(120)
    readonly property int durationNormal: reducedMotion ? 0 : px(220)
    readonly property int durationSlow: reducedMotion ? 0 : px(360)
    readonly property int easingStandard: Easing.OutCubic
    readonly property int easingDecelerate: Easing.OutQuint
    readonly property int easingAccelerate: Easing.InCubic

    // ---- Shadows ---------------------------------------------------------
    readonly property int shadowBlur: px(24)
    readonly property int shadowOffset: px(6)

    // ---- Theme packs -----------------------------------------------------
    // A pack switches accent colours, wallpaper and colour mode together,
    // like the theme switcher in Omarchy. Selection and persistence live in
    // ShellSettings; ShellState.applyThemePack applies one.
    property string pack: "day"  //!< active theme pack id (bound from ShellSettings)
    readonly property var packs: ({
        "day":    { label: "Day",    mode: "light", accent: "#2F7CF6", violet: "#7C5CFC",
                    wallpaper: "qrc:/kova/wallpapers/kova-default-light.svg",
                    blurVariant: "light" },
        "night":  { label: "Night",  mode: "dark",  accent: "#4C8DFF", violet: "#9B7DFF",
                    wallpaper: "qrc:/kova/wallpapers/kova-default-dark.svg",
                    blurVariant: "dark" },
        "nord":   { label: "Nord",   mode: "dark",  accent: "#5E81AC", violet: "#81A1C1",
                    wallpaper: "qrc:/kova/wallpapers/kova-nord.svg",
                    blurVariant: "nord" },
        "rose":   { label: "Rose",   mode: "light", accent: "#C2598C", violet: "#8E4E9C",
                    wallpaper: "qrc:/kova/wallpapers/kova-rose.svg",
                    blurVariant: "rose" },
        "violet": { label: "Violet", mode: "dark",  accent: "#8B6BE8", violet: "#B57BEB",
                    wallpaper: "qrc:/kova/wallpapers/kova-violet.svg",
                    blurVariant: "violet" },
        "forest": { label: "Forest", mode: "light", accent: "#2E7D5B", violet: "#55906F",
                    wallpaper: "qrc:/kova/wallpapers/kova-forest.svg",
                    blurVariant: "forest" }
    })
    readonly property var activePack: packs[pack] || packs["day"]

    // ---- Branding --------------------------------------------------------
    readonly property url logoSymbol: "qrc:/kova/logo/kova-symbol.svg"
    readonly property url logoMarkLight: "qrc:/kova/logo/kova-mark-light.svg"
    readonly property url logoMarkDark: "qrc:/kova/logo/kova-mark-dark.svg"
    readonly property url wallpaper: activePack.wallpaper
    // Pre-blurred copy of the wallpaper, rendered by the shell's image
    // provider and used by GlassPanel for the frosted-glass effect.
    readonly property string wallpaperBlurSource: "image://kova-wallpaper/"
        + activePack.blurVariant + "/blurred"

    // ---- Palettes --------------------------------------------------------
    readonly property QtObject light: QtObject {
        readonly property color accent: root.activePack.accent
        readonly property color accentViolet: root.activePack.violet
        readonly property color windowBackground: "#F3F5FA"
        readonly property color surface: "#FFFFFF"
        readonly property color surfaceAlt: "#F1F3F8"
        readonly property color glassTint: Qt.rgba(1, 1, 1, 0.62)
        readonly property color glassTintStrong: Qt.rgba(1, 1, 1, 0.80)
        readonly property color glassBorder: Qt.rgba(0.10, 0.12, 0.17, 0.08)
        readonly property color glassHighlight: Qt.rgba(1, 1, 1, 0.75)
        readonly property color textPrimary: "#1B1F2A"
        readonly property color textSecondary: "#5B6475"
        readonly property color textTertiary: "#8A93A6"
        readonly property color textDisabled: "#A9B0BF"
        readonly property color textOnAccent: "#FFFFFF"
        readonly property color accentSoft: Qt.rgba(0.18, 0.49, 0.96, 0.12)
        readonly property color success: "#2FBF71"
        readonly property color warning: "#F5A524"
        readonly property color danger: "#E5484D"
        readonly property color separator: Qt.rgba(0.10, 0.12, 0.17, 0.10)
        readonly property color pillActive: "#FFFFFF"
        readonly property color shadow: Qt.rgba(0.09, 0.12, 0.20, 0.16)
        readonly property color desktopLabelShadow: Qt.rgba(0, 0, 0, 0.45)
        readonly property color desktopLabel: "#FFFFFF"
        readonly property color tileActive: "#2F7CF6"
        readonly property color tileInactive: Qt.rgba(1, 1, 1, 0.72)
        readonly property color tileInactiveBorder: Qt.rgba(1, 1, 1, 0.9)
    }

    readonly property QtObject dark: QtObject {
        readonly property color accent: root.activePack.accent
        readonly property color accentViolet: root.activePack.violet
        readonly property color windowBackground: "#0F121A"
        readonly property color surface: "#171B26"
        readonly property color surfaceAlt: "#1E2330"
        readonly property color glassTint: Qt.rgba(0.10, 0.12, 0.17, 0.62)
        readonly property color glassTintStrong: Qt.rgba(0.10, 0.12, 0.17, 0.82)
        readonly property color glassBorder: Qt.rgba(1, 1, 1, 0.10)
        readonly property color glassHighlight: Qt.rgba(1, 1, 1, 0.10)
        readonly property color textPrimary: "#F2F4F8"
        readonly property color textSecondary: "#A9B1C2"
        readonly property color textTertiary: "#7B8397"
        readonly property color textDisabled: "#5A6172"
        readonly property color textOnAccent: "#FFFFFF"
        readonly property color accentSoft: Qt.rgba(0.30, 0.55, 1.00, 0.18)
        readonly property color success: "#3DD68C"
        readonly property color warning: "#FFB84D"
        readonly property color danger: "#FF6B70"
        readonly property color separator: Qt.rgba(1, 1, 1, 0.10)
        readonly property color pillActive: Qt.rgba(1, 1, 1, 0.14)
        readonly property color shadow: Qt.rgba(0, 0, 0, 0.45)
        readonly property color desktopLabelShadow: Qt.rgba(0, 0, 0, 0.6)
        readonly property color desktopLabel: "#F2F4F8"
        readonly property color tileActive: "#4C8DFF"
        readonly property color tileInactive: Qt.rgba(0.12, 0.14, 0.20, 0.72)
        readonly property color tileInactiveBorder: Qt.rgba(1, 1, 1, 0.14)
    }

    // Active palette. Components use `Theme.p.<token>`.
    readonly property QtObject p: isDark ? dark : light

    // Opaque tint used instead of translucency when transparency is reduced.
    readonly property color opaqueGlass: isDark ? "#1A1F2C" : "#F7F9FD"

    // ---- Accessibility helpers -------------------------------------------
    // WCAG 2.x relative luminance and contrast ratio, used by tests and by
    // components that need to pick a readable text colour over a surface.
    function __channel(value) {
        return value <= 0.03928 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
    }
    function luminance(color) {
        return 0.2126 * __channel(color.r) + 0.7152 * __channel(color.g) + 0.0722 * __channel(color.b)
    }
    function contrastRatio(first, second) {
        const l1 = luminance(first)
        const l2 = luminance(second)
        const lighter = Math.max(l1, l2)
        const darker = Math.min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
}
