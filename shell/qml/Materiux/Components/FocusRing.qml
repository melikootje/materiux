// SPDX-License-Identifier: GPL-3.0-or-later
// Keyboard focus outline around a control (2 px primary, 3 px outside).
import QtQuick
import Materiux.Theme

Rectangle {
    property real baseRadius: 0
    anchors.fill: parent
    anchors.margins: -3
    radius: baseRadius + 3
    color: "transparent"
    border.width: 2
    border.color: Theme.primary
}
