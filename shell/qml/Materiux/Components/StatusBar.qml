// SPDX-License-Identifier: GPL-3.0-or-later
// The top status area (.status, 39 px): time; workspace dots on the
// desktop only (spec §4); connectivity and battery as one button that opens
// the system panel. A value that is unknown is left out, not invented.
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
    signal controlsRequested()
    signal workspaceSelected(int index)

    implicitHeight: Space.statusHeight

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
}
