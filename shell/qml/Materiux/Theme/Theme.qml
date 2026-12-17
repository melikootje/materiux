// SPDX-License-Identifier: GPL-3.0-or-later
// Colour roles (docs/SHELL_PROTOTYPE_REFERENCE.md §1). Components take every
// colour from here, never a literal, so variants and dynamic colour are a
// change of tokens. Values are the prototype's reference palette.
pragma Singleton
import QtQuick

QtObject {
    // "dark" or "light". OLED, high contrast and wallpaper-derived colour
    // (SHELL_UX_SPEC §15) are later variants of the same roles.
    property string variant: "dark"
    readonly property bool dark: variant !== "light"

    readonly property color background: dark ? "#18151E" : "#F4EEF8"
    readonly property color surface: dark ? "#25212E" : "#E9E1EF"
    readonly property color surfaceRaised: dark ? "#342D40" : "#DDD1E8"
    readonly property color primary: dark ? "#D1BAFF" : "#694B9B"
    readonly property color primaryContent: dark ? "#34234C" : "#FFFFFF"
    readonly property color primaryContainer: dark ? "#493779" : "#E4D3FF"
    readonly property color tertiary: dark ? "#EFB6D2" : "#92516F"
    readonly property color surfaceContentMuted: dark ? "#BCB0CB" : "#665A73"
    readonly property color surfaceContent: dark ? "#F3EAF8" : "#251D31"
    readonly property color outline: dark ? "#554962" : "#C4B5D3"

    // Fixed roles from the prototype (ARGB: QML puts alpha first).
    readonly property color scrim: "#55090710"
    readonly property real scrimDockOpacity: 0.35
    readonly property color wallGlowA: "#44C18AC0"   // radial at 98 % / 20 %, to 42 %
    readonly property color wallGlowB: "#558263BA"   // radial at 0 % / 90 %, to 50 %
    readonly property color workspacePreviewEnd: "#80654C82"
    readonly property color albumStart: "#D9AFDF"
    readonly property color albumMid: "#8465B1"
    readonly property color albumEnd: "#493779"
    readonly property color androidBadge: "#B9DDC4"
    readonly property color androidBadgeContent: "#244333"
    readonly property color shadow: "#55000000"
}
