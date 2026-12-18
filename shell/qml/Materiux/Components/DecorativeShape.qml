// SPDX-License-Identifier: GPL-3.0-or-later
// DecorativeShape: an organic, flat shape from the Material 3 Expressive
// family (circle, squircle, scalloped cookies, clover, flower, sunny,
// burst) for non-interactive elements only: branding, widget ornaments and
// markers such as today in the week (Revision 3.3.1 §6). Interactive
// controls take their geometry from their component family (Radius.qml),
// never from here. Changing `kind` morphs with a short spring.
//
// Shapes are polar curves r(θ) sampled into a polygon and drawn with the
// curve renderer, so they stay smooth at any size without multisampling.
import QtQuick
import QtQuick.Shapes
import Materiux.Theme

Item {
    id: root
    property string kind: "circle"
    property color color: Theme.primary
    property real spin: 0            // degrees
    property int samples: 120

    implicitWidth: 48
    implicitHeight: 48
    Accessible.ignored: true

    // [lobes, depth, sharpness]; r = (1 - depth) + depth · ((1 + cos nθ) / 2)^sharpness
    readonly property var kinds: ({
        circle:   [0, 0, 1],
        cookie4:  [4, 0.12, 0.6],
        cookie6:  [6, 0.1, 0.6],
        cookie9:  [9, 0.085, 0.6],
        cookie12: [12, 0.06, 0.6],
        clover4:  [4, 0.32, 0.7],
        flower:   [8, 0.2, 1.0],
        sunny:    [8, 0.06, 1.0],
        burst:    [12, 0.16, 1.4]
    })
    function radiusAt(k, th) {
        if (k === "squircle")   // superellipse, exponent 4: fills its square
            return Math.pow(Math.pow(Math.abs(Math.cos(th)), 4) + Math.pow(Math.abs(Math.sin(th)), 4), -0.25)
        const p = kinds[k] || kinds.circle
        if (p[0] === 0) return 1
        return (1 - p[1]) + p[1] * Math.pow((1 + Math.cos(p[0] * th)) / 2, p[2])
    }

    property string fromKind: kind
    property string toKind: kind
    property real progress: 1
    onKindChanged: {
        fromKind = toKind
        toKind = kind
        if (Motion.reduced || !visible) {
            progress = 1
            return
        }
        progress = 0
        morph.restart()
    }
    NumberAnimation {
        id: morph
        target: root
        property: "progress"
        to: 1
        duration: Motion.ms(Motion.shapeMorph)
        easing.type: Easing.OutBack
        easing.overshoot: Motion.springOvershoot
    }

    readonly property var points: {
        const pts = []
        const cx = width / 2, cy = height / 2
        const t = progress, rot = spin * Math.PI / 180
        for (let i = 0; i <= samples; i++) {
            const th = i / samples * 2 * Math.PI
            const r = radiusAt(fromKind, th) * (1 - t) + radiusAt(toKind, th) * t
            pts.push(Qt.point(cx + r * cx * Math.cos(th - Math.PI / 2 + rot),
                              cy + r * cy * Math.sin(th - Math.PI / 2 + rot)))
        }
        return pts
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.color
            PathPolyline { path: root.points }
        }
    }
}
