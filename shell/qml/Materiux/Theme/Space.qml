// SPDX-License-Identifier: GPL-3.0-or-later
// Spacing and fixed sizes (reference §1), in logical pixels.
pragma Singleton
import QtQuick

QtObject {
    readonly property real gap: 8
    readonly property real cardPadding: 13
    readonly property real blockPadding: 18
    readonly property real sheetPadding: 16
    readonly property real sheetInset: 9
    readonly property real sheetInsetBottom: 4
    readonly property real statusHeight: 39
    readonly property real edgeHeight: 15      // the prototype's strip; production 8-16, measured (spec §8)
    readonly property real sideEdgeWidth: 14    // side back/forward strips (2026-12-18 amendment)
    readonly property real edgePillWidth: 72
    readonly property real edgePillActiveWidth: 96
    readonly property real pillHeight: 4
    readonly property real handleWidth: 39
    readonly property real appIcon: 50
    readonly property real appIconCompact: 40
    readonly property real navButtonHeight: 64
    readonly property real secondaryActionHeight: 48
    readonly property real searchHeight: 52
    readonly property real dockButtonHeight: 46
    readonly property real dockButtonMinWidth: 38
    readonly property real roundButton: 44
    readonly property real meterHeight: 8
    readonly property real iconSize: 20
}
