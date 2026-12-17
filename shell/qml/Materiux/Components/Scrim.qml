// SPDX-License-Identifier: GPL-3.0-or-later
// The scrim behind a sheet (.shade). It takes every touch, so a tap that
// dismisses the sheet never also reaches the application (spec §7).
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property real strength: 1
    signal dismissRequested()

    color: Theme.scrim
    opacity: strength
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissRequested()
    }
}
