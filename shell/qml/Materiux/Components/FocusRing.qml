// SPDX-License-Identifier: GPL-3.0-or-later
// Keyboard focus outline around a control (2 px, 3 px outside). The one
// outline Revision 3.3 keeps: it is an accessibility indicator, shown only
// with keyboard focus, never decoration.
import QtQuick
import Materiux.Theme

Rectangle {
    property real baseRadius: 0
    anchors.fill: parent
    anchors.margins: -3
    radius: baseRadius + 3
    color: "transparent"
    border.width: 2
    border.color: Theme.focus
}
