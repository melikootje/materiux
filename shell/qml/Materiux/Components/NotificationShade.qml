// SPDX-License-Identifier: GPL-3.0-or-later
// The top shade (SHELL_UX_SPEC §7d, §14): pulled down from the status
// area. First stage: notifications. Pulled further: the quick settings
// open above them. One flat surface from the top, the sheet's radius and
// padding, no shadow (the scrim separates it). While the finger is down
// (`pull` >= 0) the surface follows it; otherwise it settles to the
// committed stage's height.
//
// The quick settings are the system panel's controls (tiles that morph to
// a pill when on, flat sliders, now playing); each is shown only when its
// value comes from a service (undefined or -1 hides it).
// notifications: [{ id, app, title, body }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string stage: ""            // "", notifications, controls
    property real pull: -1               // finger distance while dragging
    property var notifications: []
    property var wifi
    property bool wifiConnected: false
    property var bluetooth
    property int brightness: -1
    property int volume: -1
    property var media: null
    property int battery: -1
    property bool charging: false
    property real topOffset: Space.statusHeight
    readonly property bool shown: panel.height > 0.5
    signal dismissRequested()
    signal expandRequested()
    signal notificationDismissed(var id)
    signal clearAllRequested()
    signal toggled(string control)
    signal appearanceRequested()
    signal brightnessMoved(int value)
    signal volumeMoved(int value)
    signal playPauseRequested()

    Accessible.role: Accessible.Pane
    Accessible.name: stage === "controls" ? "Quick settings and notifications" : "Notifications"

    Scrim {
        anchors.fill: parent
        presence: Math.min(1, panel.height / 160)
        onDismissRequested: root.dismissRequested()
    }

    Rectangle {
        id: panel
        x: Space.sheetInset
        y: root.topOffset
        width: root.width - 2 * Space.sheetInset
        readonly property real fullHeight: Math.min(content.implicitHeight + 2 * Space.sheetPadding + handle.height,
                                                    root.height - root.topOffset - 2 * Space.sheetInset)
        readonly property bool dragging: root.pull >= 0
        height: root.stage === "" ? 0 : dragging ? Math.min(fullHeight, root.pull) : fullHeight
        Behavior on height {
            enabled: !panel.dragging
            NumberAnimation { duration: Motion.ms(Motion.expand); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized }
        }
        visible: height > 0.5
        color: Theme.surface
        radius: Radius.sheet
        clip: true

        // Presses on the surface stop here (they never reach the scrim).
        MouseArea { anchors.fill: parent }

        Flickable {
            id: flick
            x: Space.sheetPadding
            y: Space.sheetPadding
            width: parent.width - 2 * Space.sheetPadding
            height: panel.fullHeight - 2 * Space.sheetPadding - handle.height
            contentHeight: content.implicitHeight
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: content
                width: flick.width
                spacing: 0

                // Quick settings: only in the second stage.
                Column {
                    id: controls
                    visible: root.stage === "controls"
                    width: parent.width
                    spacing: 0
                    Item {
                        width: parent.width
                        height: 24
                        TypeText { anchors.verticalCenter: parent.verticalCenter; role: "eyebrow"; text: "Quick settings" }
                        TypeText {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.battery >= 0
                            role: "small"
                            text: "Battery " + root.battery + "%" + (root.charging ? " · charging" : "")
                        }
                    }
                    Item { width: 1; height: 10 }
                    Grid {
                        id: tiles
                        width: parent.width
                        columns: 2
                        spacing: 6
                        readonly property real cell: (width - spacing) / 2
                        Tile {
                            visible: root.wifi !== undefined
                            width: tiles.cell
                            icon: "wifi"; iconSize: 22; checkable: true
                            text: "Wi-Fi"
                            subtext: !root.wifi ? "Off" : root.wifiConnected ? "Connected" : "On"
                            active: !!root.wifi
                            onClicked: root.toggled("wifi")
                        }
                        Tile {
                            visible: root.bluetooth !== undefined
                            width: tiles.cell
                            icon: "bluetooth"; iconSize: 22; checkable: true
                            text: "Bluetooth"; subtext: root.bluetooth ? "On" : "Off"
                            active: !!root.bluetooth
                            onClicked: root.toggled("bluetooth")
                        }
                        Tile {
                            width: tiles.cell
                            icon: Theme.dark ? "moon" : "sun"; iconSize: 22
                            text: "Appearance"; subtext: Theme.dark ? "Dark" : "Light"
                            onClicked: root.appearanceRequested()
                        }
                    }
                    Column {
                        visible: root.brightness >= 0 || root.volume >= 0
                        width: parent.width
                        spacing: 8
                        Item { width: 1; height: 6 }
                        LevelRow {
                            visible: root.brightness >= 0
                            icon: "sun"; label: "Brightness"; value: root.brightness
                            onMoved: v => root.brightnessMoved(v)
                        }
                        LevelRow {
                            visible: root.volume >= 0
                            icon: "volume"; label: "Volume"; value: root.volume
                            onMoved: v => root.volumeMoved(v)
                        }
                    }
                    Row {
                        visible: root.media !== null
                        width: parent.width
                        topPadding: 14
                        spacing: 9
                        Item {
                            width: 48; height: 48
                            DecorativeShape { anchors.fill: parent; kind: "cookie9"; color: Theme.accent("pink").fill }
                            Icon { anchors.centerIn: parent; name: "music"; size: 22; color: Theme.accent("pink").content }
                        }
                        Column {
                            width: parent.width - 48 - Space.roundButton - 18
                            anchors.verticalCenter: parent.verticalCenter
                            TypeText { width: parent.width; role: "body"; font.weight: Font.Bold; elide: Text.ElideRight; text: root.media ? root.media.title : "" }
                            TypeText { width: parent.width; role: "small"; elide: Text.ElideRight; text: root.media ? root.media.artist : "" }
                        }
                        RoundButton {
                            anchors.verticalCenter: parent.verticalCenter
                            icon: root.media && root.media.playing ? "pause" : "play"
                            iconSize: 20
                            accent: true
                            morphed: !!(root.media && root.media.playing)
                            label: root.media && root.media.playing ? "Pause" : "Play"
                            onClicked: root.playPauseRequested()
                        }
                    }
                    Item { width: 1; height: 18 }
                }

                // Notifications: both stages.
                Item {
                    width: parent.width
                    height: 36
                    TypeText { anchors.verticalCenter: parent.verticalCenter; role: "title"; text: "Notifications" }
                    SecondaryActionButton {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.notifications.length > 0
                        height: 36
                        text: "Clear all"
                        onClicked: root.clearAllRequested()
                    }
                }
                Item { width: 1; height: 8 }
                TypeText {
                    visible: root.notifications.length === 0
                    role: "label"
                    text: "No notifications"
                    color: Theme.surfaceContentMuted
                    bottomPadding: 6
                }
                Column {
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: root.notifications
                        delegate: Rectangle {
                            id: note
                            required property var modelData
                            readonly property var family: Theme.accent(Theme.toneFor(modelData.app))
                            width: content.width
                            height: Math.max(60, text.implicitHeight + 24)
                            radius: Radius.tile
                            color: Theme.tonal
                            Accessible.role: Accessible.ListItem
                            Accessible.name: modelData.app + ": " + modelData.title
                            Rectangle {
                                x: 12; anchors.verticalCenter: parent.verticalCenter
                                width: 36; height: 36
                                radius: Radius.appIcon * 36 / Space.appIcon
                                color: note.family.fill
                                Icon { anchors.centerIn: parent; name: "bell"; size: 18; color: note.family.content }
                            }
                            Column {
                                id: text
                                x: 60
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 60 - Space.roundButton - 8
                                TypeText { width: parent.width; role: "small"; elide: Text.ElideRight; text: note.modelData.app }
                                TypeText { width: parent.width; role: "label"; font.weight: Type.emphasis; elide: Text.ElideRight; text: note.modelData.title }
                                TypeText {
                                    width: parent.width
                                    visible: note.modelData.body !== ""
                                    role: "small"; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
                                    text: note.modelData.body
                                }
                            }
                            RoundButton {
                                anchors.right: parent.right; anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                icon: "close"; iconSize: 18
                                label: "Dismiss"
                                onClicked: root.notificationDismissed(note.modelData.id)
                            }
                        }
                    }
                }
            }
        }

        SheetHandle {
            id: handle
            anchors.bottom: parent.bottom
            width: parent.width
            height: 20
            dragEnabled: false
        }

        // Over the content, passive until a vertical drag passes the
        // threshold: up closes the shade, down opens the quick settings.
        Item {
            anchors.fill: parent
            DragHandler {
                target: null
                xAxis.enabled: false
                enabled: !flick.moving
                property real lastDy: 0
                onTranslationChanged: lastDy = translation.y
                onActiveChanged: {
                    if (active) { lastDy = 0; return }
                    if (lastDy < -22) root.dismissRequested()
                    else if (lastDy > 22 && root.stage === "notifications") root.expandRequested()
                }
            }
        }
    }

    component LevelRow: Column {
        id: row
        property string icon
        property string label
        property int value
        signal moved(int value)
        width: parent ? parent.width : 0
        Item {
            width: parent.width
            height: 22
            Icon { anchors.verticalCenter: parent.verticalCenter; name: row.icon; size: 20; color: Theme.surfaceContent }
            TypeText { x: 29; anchors.verticalCenter: parent.verticalCenter; role: "label"; text: row.label }
            TypeText { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; role: "small"; text: row.value + "%" }
        }
        Slider {
            width: parent.width
            value: row.value
            label: row.label
            onMoved: v => row.moved(Math.round(v))
        }
    }
}
