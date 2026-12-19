// SPDX-License-Identifier: GPL-3.0-or-later
// A 24x24 line icon from Icons.js (generated from the prototype's set)
// or AppIcons.js (the apps' additions, same style),
// drawn at any size in one colour. Decorative: the control that holds it
// carries the accessible name.
import QtQuick
import QtQuick.Shapes
import Materiux.Theme
import "Icons.js" as Icons
import "AppIcons.js" as AppIcons

Item {
    id: root
    property string name: "grid"
    property real size: Space.iconSize
    property color color: Theme.surfaceContent
    readonly property var parts: Icons.icons[name] || AppIcons.icons[name] || Icons.icons.grid

    implicitWidth: size
    implicitHeight: size
    Accessible.ignored: true

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        antialiasing: true

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.7
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.parts.stroke || "" }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.parts.heavy || "" }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.7
            fillColor: "transparent"
            strokeStyle: ShapePath.DashLine
            dashPattern: [3 / 1.7, 2 / 1.7]
            capStyle: ShapePath.RoundCap
            PathSvg { path: root.parts.dashed || "" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            PathSvg { path: root.parts.fill || "" }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.7
            fillColor: Theme.surface
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.parts.surface || "" }
        }
    }
}
