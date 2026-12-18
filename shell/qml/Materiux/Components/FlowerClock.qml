// SPDX-License-Identifier: GPL-3.0-or-later
// The organic analogue clock: eight flat petals, a disc and hands, colours
// set by the widget that holds it (Revision 3.3: the dashboard clock's
// floral clock). Unlike the prototype's
// still picture the hands follow the time.
import QtQuick
import QtQuick.Shapes
import Materiux.Theme

Item {
    id: root
    property date time: new Date()
    property bool live: true
    property color petalColor: Theme.tertiary
    property color discColor: Theme.primary
    property color handColor: Theme.primaryContainer

    implicitWidth: 88
    implicitHeight: 88
    Accessible.ignored: true

    readonly property real minuteAngle: (time.getMinutes() + time.getSeconds() / 60) * 6
    readonly property real hourAngle: ((time.getHours() % 12) + time.getMinutes() / 60) * 30

    function fmt(v) { return Math.round(v * 1000) / 1000 }
    function circle(cx, cy, r) {
        return "M" + fmt(cx - r) + " " + fmt(cy) + "A" + r + " " + r + " 0 1 0 " + fmt(cx + r) + " " + fmt(cy)
             + "A" + r + " " + r + " 0 1 0 " + fmt(cx - r) + " " + fmt(cy) + "Z"
    }
    // Ellipse rx 15, ry 22 centred 23 above the middle, rotated in 45° steps
    // around the middle (the prototype's petals).
    function petals() {
        let d = ""
        for (let i = 0; i < 8; i++) {
            let t = i * Math.PI / 4, s = Math.sin(t), c = Math.cos(t)
            let cx = 50 + 23 * s, cy = 50 - 23 * c
            let ax = -22 * s, ay = 22 * c
            let arc = "A15 22 " + (i * 45) + " 1 0 "
            d += "M" + fmt(cx - ax) + " " + fmt(cy - ay) + arc + fmt(cx + ax) + " " + fmt(cy + ay)
               + arc + fmt(cx - ax) + " " + fmt(cy - ay) + "Z"
        }
        return d
    }
    function hand(angle, length) {
        let t = angle * Math.PI / 180
        return "M50 50L" + fmt(50 + length * Math.sin(t)) + " " + fmt(50 - length * Math.cos(t))
    }
    readonly property string petalPath: petals()

    Shape {
        width: 100
        height: 100
        scale: root.width / 100
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.petalColor
            PathSvg { path: root.petalPath }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.discColor
            PathSvg { path: root.circle(50, 50, 27) }
        }
        ShapePath {
            strokeColor: root.handColor
            strokeWidth: 3.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg { path: root.hand(root.minuteAngle, 17) + root.hand(root.hourAngle, 12) }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.handColor
            PathSvg { path: root.circle(50, 50, 3) }
        }
    }
    Timer {
        interval: 30000
        repeat: true
        running: root.live && root.visible
        onTriggered: root.time = new Date()
    }
}
