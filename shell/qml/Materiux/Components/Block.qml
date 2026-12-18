// SPDX-License-Identifier: GPL-3.0-or-later
// A flat colour block (Revision 3.3 §8): one fill from an accent family,
// no border, shadow or inner container. Corners are large; `tight` names
// corners that meet a neighbouring block and get a small radius, so blocks
// group by shape instead of by a frame around them.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    default property alias content: column.data
    property string tone: ""                 // accent family; "" = the tonal level
    property real padding: Space.blockPadding
    property alias spacing: column.spacing
    property var tight: []                   // any of "topLeft", "topRight", "bottomRight", "bottomLeft"
    property real tightRadius: Radius.blockTight
    readonly property color contentColor: tone === "" ? Theme.tonalContent : Theme.accent(tone).content

    function corner(name) { return tight.indexOf(name) >= 0 ? tightRadius : radius }

    color: tone === "" ? Theme.tonal : Theme.accent(tone).fill
    radius: Radius.block
    topLeftRadius: corner("topLeft")
    topRightRadius: corner("topRight")
    bottomRightRadius: corner("bottomRight")
    bottomLeftRadius: corner("bottomLeft")
    implicitHeight: column.implicitHeight + 2 * padding
    implicitWidth: column.implicitWidth + 2 * padding

    Column {
        id: column
        x: root.padding
        y: root.padding
        width: root.width - 2 * root.padding
    }
}
