// SPDX-License-Identifier: GPL-3.0-or-later
// The default wallpaper (Revision 3.3 §8): the canvas colour with flat
// organic shapes after the boot splash, in solid theme colours: no
// gradient, glow or blur. A user wallpaper (`source`) replaces it; colour
// derived from it reaches the shell through Theme.palette (spec §15).
import QtQuick
import QtQuick.Shapes
import Materiux.Theme

Rectangle {
    id: root
    property url source: ""
    color: Theme.background

    Image {
        anchors.fill: parent
        visible: root.source.toString() !== ""
        source: root.source
        fillMode: Image.PreserveAspectCrop
    }

    // Drawn in a 100 x 200 box stretched to the screen, like the splash's
    // shapes at the corners: top left and bottom right in the first colour,
    // top right in the second, bottom left in the third.
    Shape {
        visible: root.source.toString() === ""
        width: 100
        height: 200
        transform: Scale { xScale: root.width / 100; yScale: root.height / 200 }
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: Theme.wallpaperShapes[0]
            PathSvg { path: "M0 0H52C47 17 34 22 24 34C14 46 11 58 0 64Z M100 200H38C49 187 58 170 72 161C84 153 93 152 100 144Z" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: Theme.wallpaperShapes[1]
            PathSvg { path: "M72 0H100V62C92 58 85 47 82 34C79 20 68 13 72 0Z" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: Theme.wallpaperShapes[2]
            PathSvg { path: "M0 200V156C11 148 23 151 30 161C37 172 35 189 43 200Z" }
        }
    }
}
