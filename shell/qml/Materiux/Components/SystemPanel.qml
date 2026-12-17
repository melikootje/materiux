// SPDX-License-Identifier: GPL-3.0-or-later
// The system control centre (spec §14): toggles as morphing tiles,
// brightness and volume, now playing. Every value comes from a system
// service through the caller; one that isn't available hides its control
// (undefined or -1), it is never shown as if it worked.
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var wifi            // true, false, or undefined (no Wi-Fi service)
    property var bluetooth
    property var quiet
    property int brightness: -1  // percent; -1 hides the slider
    property int volume: -1
    property var media: null     // { title, artist, playing } or null
    signal toggled(string control)
    signal appearanceRequested()
    signal brightnessMoved(int value)
    signal volumeMoved(int value)
    signal playPauseRequested()

    SheetHeader {
        width: parent.width
        label: "System panel"
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 5 }
    TypeText { role: "sheetTitle"; text: "Controls" }
    Item { width: 1; height: 15 }
    Grid {
        id: tiles
        width: parent.width
        columns: 2
        spacing: 7
        readonly property real cell: (width - spacing) / 2
        Tile {
            visible: root.wifi !== undefined
            width: tiles.cell
            icon: "wifi"; iconSize: 22; checkable: true
            text: "Wi-Fi"; subtext: root.wifi ? "Connected" : "Off"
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
            visible: root.quiet !== undefined
            width: tiles.cell
            icon: "bell"; iconSize: 22; checkable: true
            text: "Quiet mode"; subtext: root.quiet ? "On" : "Off"
            active: !!root.quiet
            onClicked: root.toggled("quiet")
        }
        Tile {
            width: tiles.cell
            icon: Theme.dark ? "moon" : "sun"; iconSize: 22
            text: "Appearance"; subtext: Theme.dark ? "Dark" : "Light"
            onClicked: root.appearanceRequested()
        }
    }
    Item { width: 1; height: 11; visible: sliders.visible }
    Rectangle {
        id: sliders
        visible: root.brightness >= 0 || root.volume >= 0
        width: parent.width
        height: visible ? sliderColumn.implicitHeight + 26 : 0
        radius: Radius.card
        color: Theme.surfaceRaised
        Column {
            id: sliderColumn
            x: 13; y: 13
            width: parent.width - 26
            spacing: 6
            SliderRow {
                visible: root.brightness >= 0
                icon: "sun"; label: "Brightness"; value: root.brightness
                onMoved: v => root.brightnessMoved(v)
            }
            SliderRow {
                visible: root.volume >= 0
                icon: "volume"; label: "Volume"; value: root.volume
                onMoved: v => root.volumeMoved(v)
            }
        }
    }
    Column {
        visible: root.media !== null
        width: parent.width
        Item { width: 1; height: 17 }
        TypeText { x: 2; role: "eyebrow"; text: "Now playing" }
        Item { width: 1; height: 8 }
        Row {
            width: parent.width
            spacing: 9
            Rectangle {
                width: 48; height: 48; radius: Radius.album
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.albumStart }
                    GradientStop { position: 0.5; color: Theme.albumMid }
                    GradientStop { position: 1; color: Theme.albumEnd }
                }
                Icon { anchors.centerIn: parent; name: "music"; size: 24; color: "#FFFFFF" }
            }
            Column {
                width: parent.width - 48 - 36 - 18
                anchors.verticalCenter: parent.verticalCenter
                TypeText { width: parent.width; role: "body"; font.weight: Font.Bold; text: root.media ? root.media.title : "" }
                TypeText { width: parent.width; role: "small"; text: root.media ? root.media.artist : "" }
            }
            RoundButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: root.media && root.media.playing ? "pause" : "play"
                iconSize: 20
                accent: true
                label: root.media && root.media.playing ? "Pause" : "Play"
                onClicked: root.playPauseRequested()
            }
        }
    }

    component SliderRow: Column {
        id: row
        property string icon
        property string label
        property int value
        signal moved(int value)
        width: parent ? parent.width : 0
        Item {
            width: parent.width
            height: 22
            Icon { anchors.verticalCenter: parent.verticalCenter; name: row.icon; size: 20; color: Theme.primary }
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
