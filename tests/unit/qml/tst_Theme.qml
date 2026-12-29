import QtQuick
import QtTest
import Kova.Ui

//! Design tokens: presence, palette switching, accessibility and scaling.
TestCase {
    name: "Theme"

    // [foreground, background, minimum ratio] evaluated for the active palette.
    function textPairs(p) {
        return [
            [p.textPrimary, Theme.opaqueGlass, 4.5],
            [p.textSecondary, Theme.opaqueGlass, 4.5],
            [p.textPrimary, p.surface, 4.5],
            [p.textSecondary, p.surface, 4.5],
            [p.textOnAccent, p.accent, 3.0],
            [p.textOnAccent, p.accentViolet, 3.0]
        ]
    }

    function test_tokensExist() {
        compare(typeof Theme.px, "function")
        compare(Theme.radiusPill, 999)
        verify(Theme.spaceXs < Theme.spaceSm && Theme.spaceSm < Theme.spaceMd)
        verify(Theme.fontSizeDisplay > Theme.fontSizeTitle && Theme.fontSizeTitle > Theme.fontSizeBody)
        verify(Theme.durationFast <= Theme.durationNormal && Theme.durationNormal <= Theme.durationSlow)
        compare(Theme.iconSizeSm, Theme.px(16))
        compare(Theme.fontFamily.length > 0, true)
    }

    function test_brandingResourcesArePackaged() {
        compare(Theme.logoSymbol.toString(), "qrc:/kova/logo/kova-symbol.svg")
        compare(Theme.wallpaperBlurSource, "image://kova-wallpaper/" + (Theme.isDark ? "dark" : "light") + "/blurred")
        Theme.mode = "light"
        compare(Theme.wallpaper.toString(), "qrc:/kova/wallpapers/kova-default-light.svg")
        Theme.mode = "dark"
        compare(Theme.wallpaper.toString(), "qrc:/kova/wallpapers/kova-default-dark.svg")
    }

    function test_modeSwitchesPalette() {
        Theme.mode = "light"
        compare(Theme.isDark, false)
        compare(Theme.p, Theme.light)

        Theme.mode = "dark"
        compare(Theme.isDark, true)
        compare(Theme.p, Theme.dark)
        verify(Theme.p.accent !== Theme.light.accent)

        // An unknown mode is not a dark mode.
        Theme.mode = "system"
        compare(Theme.isDark, Application.styleHints.colorScheme === Qt.Dark)
    }

    function test_textMeetsContrastRequirements() {
        const modes = ["light", "dark"]
        for (const mode of modes) {
            Theme.mode = mode
            const p = Theme.p
            const pairs = textPairs(p)
            for (let i = 0; i < pairs.length; ++i) {
                const ratio = Theme.contrastRatio(pairs[i][0], pairs[i][1])
                verify(ratio >= pairs[i][2],
                    mode + ": pair " + i + " has contrast " + ratio.toFixed(2) + " < " + pairs[i][2])
            }
        }
    }

    function test_contrastRatioIsSymmetricAndOrdered() {
        const black = Qt.rgba(0, 0, 0, 1)
        const white = Qt.rgba(1, 1, 1, 1)
        const gray = Qt.rgba(7 / 15, 7 / 15, 7 / 15, 1)
        compare(Theme.contrastRatio(black, white).toFixed(2), "21.00")
        compare(Theme.contrastRatio(white, black).toFixed(2), "21.00")
        compare(Theme.contrastRatio(gray, gray).toFixed(2), "1.00")
        compare(Theme.contrastRatio(Theme.light.textPrimary, Theme.light.surface).toFixed(1),
                Theme.contrastRatio(Theme.light.surface, Theme.light.textPrimary).toFixed(1))
    }

    function test_scaleFollowsTheWindowAndIsBounded() {
        const original = Theme.scale
        Theme.fitScale(1920, 1080)
        compare(Theme.scale, 1)
        compare(Theme.px(48), 48)

        Theme.fitScale(1280, 720)
        compare(Math.round(Theme.scale * 100) / 100, 0.75)
        compare(Theme.px(48), 36)

        Theme.fitScale(3840, 2160)
        compare(Theme.scale, 2)
        Theme.fitScale(1920, 1080)
        compare(original, 1)
    }

    function test_reducedEffects() {
        Theme.reducedMotion = true
        compare(Theme.durationFast, 0)
        compare(Theme.durationNormal, 0)
        Theme.reducedMotion = false
        verify(Theme.durationFast > 0)

        Theme.reducedTransparency = true
        verify(Theme.opaqueGlass !== undefined)
        compare(Theme.contrastRatio(Theme.p.textPrimary, Theme.opaqueGlass) >= 4.5, true)
        Theme.reducedTransparency = false
    }
}
