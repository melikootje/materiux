// SPDX-License-Identifier: GPL-3.0-or-later
// Colour roles, Visual Design Revision 3.3 (docs/VISUAL_DESIGN.md §2).
// Flat and expressive: colour, not depth, separates things. There is one
// surface level; everything on it is a flat tonal block or a coloured shape.
// No shadow, outline, gradient or glass role exists here on purpose.
//
// Every role is derived from `palette`, so a user palette or a
// wallpaper-derived seed palette (SHELL_UX_SPEC §15) is a change of
// `palette` only. Components take colours from here, never literals.
pragma Singleton
import QtQuick

QtObject {
    id: theme

    // "dark" or "light"; both flat and expressive (Revision 3.3 §6). Dark
    // is the default and the primary design target; light is the variant.
    property string variant: "dark"
    readonly property bool dark: variant !== "light"
    // The optional subdued theme: accent blocks become quiet tonal ones.
    property bool subdued: false

    // The reference palette, taken from the boot splash and branding
    // (Revision 3.3 §5). Values are references, not hard rules.
    readonly property var referencePalette: ({
        canvas: "#F6EFF9",
        lavender: "#DCC8FA",
        primary: "#7655AA",
        ink: "#38234E",
        pink: "#F3AFC5",
        peach: "#F9D5D0",
        periwinkle: "#D7E2FA",
        sage: "#CBDDBF"
    })
    property var palette: referencePalette

    // A colour with the hue of `c` at lightness `l` (0-1); `sat` scales the
    // saturation (1 keeps it).
    function tone(c, l, sat) {
        const k = Qt.color(c)
        const s = Math.max(0, Math.min(1, k.hslSaturation * (sat === undefined ? 1 : sat)))
        return Qt.hsla(Math.max(0, k.hslHue), s, l, 1)
    }
    function alpha(c, a) {
        const k = Qt.color(c)
        return Qt.rgba(k.r, k.g, k.b, a)
    }

    // Neutral roles
    readonly property color background: dark ? tone(palette.primary, 0.085, 0.65) : palette.canvas
    readonly property color surface: dark ? tone(palette.primary, 0.13, 0.5) : tone(palette.canvas, 0.985)
    // The one tonal level on a surface: inactive buttons, fields, tracks.
    readonly property color tonal: dark ? tone(palette.lavender, 0.22, 0.34) : tone(palette.lavender, 0.915, 0.9)
    readonly property color tonalContent: surfaceContent
    readonly property color surfaceContent: dark ? tone(palette.lavender, 0.93, 0.6) : palette.ink
    readonly property color surfaceContentMuted: dark ? tone(palette.lavender, 0.76, 0.3) : tone(palette.ink, 0.4, 0.35)

    // Primary
    readonly property color primary: dark ? palette.lavender : palette.primary
    readonly property color primaryContent: dark ? palette.ink : "#FFFFFF"
    readonly property color primaryContainer: dark ? tone(palette.primary, 0.34, 0.75) : palette.lavender
    readonly property color primaryContainerContent: dark ? tone(palette.lavender, 0.94) : palette.ink
    readonly property color tertiary: tones.pink.fill
    readonly property color tertiaryContent: tones.pink.content

    // Accent families, each a flat fill with its content colour. Expressive
    // in light and dark; the subdued theme turns them into quiet tones.
    readonly property var toneNames: ["lavender", "pink", "peach", "periwinkle", "sage"]
    function family(name) {
        const c = palette[name]
        if (subdued)
            return dark ? { fill: tone(c, 0.24, 0.45), content: tone(c, 0.88, 0.8) }
                        : { fill: tone(c, 0.9, 0.55), content: tone(c, 0.22, 0.7) }
        return dark ? { fill: tone(c, Math.min(Qt.color(c).hslLightness, 0.8), 1.05), content: tone(c, 0.16, 0.7) }
                    : { fill: Qt.color(c), content: tone(c, 0.19, 0.65) }
    }
    readonly property var tones: ({
        lavender: family("lavender"),
        pink: family("pink"),
        peach: family("peach"),
        periwinkle: family("periwinkle"),
        sage: family("sage"),
        primary: { fill: primary, content: primaryContent },
        tonal: { fill: tonal, content: tonalContent }
    })
    function accent(name) { return tones[name] || tones.lavender }
    // A stable tone for an application that has none of its own, so running
    // apps are told apart by colour rather than all drawn in one.
    function toneFor(key) {
        let h = 0
        const s = String(key)
        for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) >>> 0
        return toneNames[h % toneNames.length]
    }

    // The scrim behind sheets: a flat tone of the ink, not a blur.
    readonly property color scrim: dark ? alpha("#000000", 0.55) : alpha(palette.ink, 0.36)
    readonly property real scrimDockOpacity: 0.35

    // Shapes drawn on the default wallpaper (flat, after the splash).
    readonly property var wallpaperShapes: dark
        ? [tone(palette.primary, 0.17, 0.6), tone(palette.pink, 0.17, 0.45), tone(palette.lavender, 0.13, 0.4)]
        : [palette.lavender, tone(palette.pink, 0.88), tone(palette.periwinkle, 0.92)]

    readonly property color androidBadge: tones.sage.fill
    readonly property color androidBadgeContent: tones.sage.content
    // Keyboard focus indicator (accessibility, not decoration).
    readonly property color focus: dark ? palette.peach : palette.primary
}
