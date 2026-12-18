// SPDX-License-Identifier: GPL-3.0-or-later
// The drag handle on top of a sheet (.handle): down more than 22 px
// dismisses, up more than 22 px expands (the compact dock into the deck).
// A Sheet does this over its whole surface, and turns the handle's own
// drag off.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property real threshold: 22
    // Off when the sheet around it is a drag surface itself.
    property alias dragEnabled: drag.enabled
    signal dismissRequested()
    signal expandRequested()

    implicitHeight: 16
    Accessible.role: Accessible.Grip
    Accessible.name: "Drag to expand or dismiss"

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Space.handleWidth
        height: Space.pillHeight
        radius: height / 2
        color: Theme.surfaceContentMuted
    }
    DragHandler {
        id: drag
        target: null
        xAxis.enabled: false
        property real lastDy: 0
        onTranslationChanged: lastDy = translation.y
        onActiveChanged: {
            if (active) {
                lastDy = 0
                return
            }
            if (lastDy > root.threshold) root.dismissRequested()
            else if (lastDy < -root.threshold) root.expandRequested()
        }
    }
}
