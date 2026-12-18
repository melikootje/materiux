// SPDX-License-Identifier: GPL-3.0-or-later
// A progress meter (Revision 3.3 §8): a flat pill track with a pill fill
// and a small gap between them, as Material 3 Expressive draws progress.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property real value: 0          // 0 to 1
    property color fill: Theme.primary
    property color track: Theme.tonal
    readonly property real clamped: Math.max(0, Math.min(1, value))
    implicitHeight: Space.meterHeight
    Accessible.role: Accessible.ProgressBar

    Rectangle {
        x: fillBar.width + (fillBar.width > 0 ? 4 : 0)
        width: Math.max(0, root.width - x)
        height: root.height
        radius: height / 2
        color: root.track
    }
    Rectangle {
        id: fillBar
        width: root.width * root.clamped
        height: root.height
        radius: height / 2
        color: root.fill
    }
}
