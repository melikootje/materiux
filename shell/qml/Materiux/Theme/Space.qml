// SPDX-License-Identifier: GPL-3.0-or-later
// Spacing and fixed sizes (reference §1), in logical pixels.
pragma Singleton
import QtQuick

QtObject {
    readonly property real gap: 8
    readonly property real cardPadding: 13
    readonly property real sheetPadding: 13
    readonly property real sheetInset: 9
    readonly property real sheetInsetBottom: 4
    readonly property real statusHeight: 39
    readonly property real edgeHeight: 15      // the prototype's strip; production 8-16, measured (spec §8)
    readonly property real edgePillWidth: 72
    readonly property real edgePillActiveWidth: 96
    readonly property real pillHeight: 4
    readonly property real handleWidth: 39
    readonly property real appIcon: 43
    readonly property real dockButtonHeight: 46
    readonly property real dockButtonMinWidth: 38
    readonly property real roundButton: 36
    readonly property real meterHeight: 6
    readonly property real iconSize: 20
}
