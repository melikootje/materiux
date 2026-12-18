// SPDX-License-Identifier: GPL-3.0-or-later
// The top status area (.status, 39 px): time; workspace dots on the
// desktop only (spec §4); connectivity and battery as one button that opens
// the system panel. A value that is unknown is left out, not invented.
// It is also the handle of the top shade (§7d): a drag down from anywhere
// on it reports its distance; taps on its buttons still work.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string time: ""
    property bool desktop: true
    property int workspaceCount: 0
    property int workspace: 0
    property var workspaceNames: []
    property bool wifi: false
    property bool cellular: false
    property int battery: -1            // percent; -1 unknown
    property bool controlsEnabled: true
    property bool pullEnabled: true
    // Over an application the bar is a solid tonal surface (the sheets'
    // surface tone, flat, no shadow); over the desktop it is see-through.
    property bool solid: false
    signal controlsRequested()
    signal workspaceSelected(int index)
    signal pullMoved(real distance)      // while the finger is down
    signal pullReleased(real distance)
    signal pullCancelled()

    implicitHeight: Space.statusHeight

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        opacity: root.solid ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.ms(Motion.expand); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized } }
    }

    TypeText {
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 2
        role: "status"
        text: root.time
    }
    WorkspaceDots {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 16
        visible: root.desktop && root.workspaceCount > 0
        count: root.workspaceCount
        current: root.workspace
        names: root.workspaceNames
        onSelected: index => root.workspaceSelected(index)
    }
    Item {
        id: controls
        anchors.right: parent.right
        anchors.rightMargin: 13
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 2
        width: row.implicitWidth + 6
        height: 22
        activeFocusOnTab: root.controlsEnabled
        Accessible.role: root.controlsEnabled ? Accessible.Button : Accessible.StaticText
        Accessible.name: root.controlsEnabled ? "System controls"
                         : [root.wifi ? "Wi-Fi connected" : "",
                            root.battery >= 0 ? "Battery " + root.battery + " percent" : ""]
                           .filter(t => t !== "").join(", ")
        Accessible.onPressAction: if (root.controlsEnabled) root.controlsRequested()
        Keys.onReturnPressed: if (root.controlsEnabled) root.controlsRequested()
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 4
            Icon { name: "wifi"; size: 14; visible: root.wifi; anchors.verticalCenter: parent.verticalCenter }
            Icon { name: "signal"; size: 13; visible: root.cellular; anchors.verticalCenter: parent.verticalCenter }
            Icon { name: "battery"; size: 17; visible: root.battery >= 0; anchors.verticalCenter: parent.verticalCenter }
            TypeText {
                role: "status"
                visible: root.battery >= 0
                text: root.battery
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        TapHandler { enabled: root.controlsEnabled; onTapped: root.controlsRequested() }
        FocusRing { visible: root.controlsEnabled && controls.activeFocus; baseRadius: 8 }
    }

    // Passive until the drag passes its threshold, so the dots and the
    // controls button keep their taps.
    DragHandler {
        id: pull
        enabled: root.pullEnabled
        target: null
        xAxis.enabled: false
        dragThreshold: 6
        property bool cancelledNow: false
        property real distance: 0
        onTranslationChanged: if (active) { distance = Math.max(0, translation.y); root.pullMoved(distance) }
        onCanceled: cancelledNow = true
        onActiveChanged: {
            if (active) { cancelledNow = false; distance = 0; return }
            if (cancelledNow) root.pullCancelled()
            else root.pullReleased(distance)
        }
    }
}
