// SPDX-License-Identifier: GPL-3.0-or-later
// A thin progress meter (.meter): 6 high, track in the background colour.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property real value: 0          // 0 to 1
    property color fill: Theme.primary

    implicitHeight: Space.meterHeight
    radius: height / 2
    color: Theme.background
    Accessible.role: Accessible.ProgressBar

    Rectangle {
        width: root.width * Math.max(0, Math.min(1, root.value))
        height: root.height
        radius: root.radius
        color: root.fill
    }
}
