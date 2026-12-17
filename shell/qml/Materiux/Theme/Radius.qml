// SPDX-License-Identifier: GPL-3.0-or-later
// Corner radii (reference §1). Pills use height / 2.
pragma Singleton
import QtQuick

QtObject {
    readonly property real sheet: 29
    readonly property real clockCard: 29
    readonly property real tileActive: 26
    readonly property real dock: 25
    readonly property real search: 24
    readonly property real article: 23
    readonly property real card: 22
    readonly property real workspaceCard: 20
    readonly property real tile: 18
    readonly property real windowCard: 17
    readonly property real album: 17
    readonly property real appIcon: 16
    readonly property real dockButton: 16
    readonly property real splitPane: 15
    readonly property real workspacePreview: 12
    readonly property real thumbnail: 10
}
