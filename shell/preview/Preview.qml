// SPDX-License-Identifier: GPL-3.0-or-later
// Development preview, not part of the shell and never installed: renders
// the components in the prototype's phone frame with SAMPLE DATA, to
// compare against design/prototype/materiux-prototype.html. The "app" here
// is a drawing standing in for a Wayland client.
//
//   qml -I shell/qml shell/preview/Preview.qml -- --scene deck --out deck.png
// scenes: desktop, dock, deck, deck-light, desktop-stage, launcher, spaces,
// controls, layouts
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme
import Materiux.Components

Window {
    id: win
    width: 380
    height: 770
    visible: true
    color: Theme.background
    title: "Materiux preview: " + scene

    function arg(name, fallback) {
        const a = Qt.application.arguments
        const i = a.indexOf(name)
        return i >= 0 && i + 1 < a.length ? a[i + 1] : fallback
    }
    readonly property string scene: arg("--scene", "desktop")
    readonly property string out: arg("--out", "")
    readonly property bool appMode: scene !== "desktop"
    Component.onCompleted: {
        Theme.variant = scene.endsWith("-light") ? "light" : "dark"
        Motion.reduced = out !== ""      // render the end state, not mid-animation
    }

    // SAMPLE DATA (preview only)
    readonly property date sampleTime: new Date(2026, 11, 17, 14, 28)
    readonly property var workspaceNames: ["Personal", "Development", "Media", "Android"]
    readonly property var apps: [
        { id: "files", name: "Files", icon: "folder", tint: "#D1BAFF", running: true },
        { id: "signal", name: "Signal", icon: "chat", tint: "#B8C6FF", android: true, running: true, focused: true },
        { id: "browser", name: "Browser", icon: "globe", tint: "#B8C6FF", running: true },
        { id: "notes", name: "Notes", icon: "notes", tint: "#EFB6D2", running: true },
        { id: "camera", name: "Camera", icon: "camera", tint: "#B9D8D6", running: true }
    ]
    readonly property var pinned: [
        { id: "files", name: "Files", icon: "folder", tint: "#D1BAFF", running: true },
        { id: "terminal", name: "Terminal", icon: "terminal", tint: "#B9DDC4", running: false },
        { id: "browser", name: "Browser", icon: "globe", tint: "#B8C6FF", running: true },
        { id: "signal", name: "Signal", icon: "chat", tint: "#B8C6FF", running: true }
    ]

    Wallpaper {
        anchors.fill: parent
    }

    // Desktop
    Flickable {
        visible: !win.appMode
        y: Space.statusHeight
        width: parent.width
        height: parent.height - Space.statusHeight - Space.edgeHeight
        contentHeight: desk.implicitHeight + 98
        clip: true
        Column {
            id: desk
            x: 12
            y: 10
            width: parent.width - 24
            spacing: 8
            ClockCard {
                width: parent.width
                time: win.sampleTime
                live: false
                workspaceName: win.workspaceNames[0]
            }
            Row {
                width: parent.width
                spacing: 8
                Card {
                    width: (parent.width - 8) / 2
                    Icon { name: "cloud"; size: 25; color: Theme.tertiary }
                    Item { width: 1; height: 9 }
                    TypeText { role: "value"; text: "8°" }
                    Item { width: 1; height: 2 }
                    TypeText { role: "small"; text: "Partly cloudy" }
                }
                Card {
                    width: (parent.width - 8) / 2
                    Icon { name: "cpu"; size: 25; color: Theme.primary }
                    Item { width: 1; height: 9 }
                    TypeText { role: "value"; text: "3.2 GB" }
                    Item { width: 1; height: 9 }
                    Meter { width: parent.width; value: 0.27 }
                    Item { width: 1; height: 9 }
                    TypeText { role: "small"; text: "Memory · 12 GB" }
                }
            }
            Card {
                width: parent.width
                Row {
                    width: parent.width
                    spacing: 10
                    Rectangle {
                        width: 48; height: 48; radius: Radius.album
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Theme.albumStart }
                            GradientStop { position: 0.5; color: Theme.albumMid }
                            GradientStop { position: 1; color: Theme.albumEnd }
                        }
                        Icon { anchors.centerIn: parent; name: "music"; size: 25; color: "#FFFFFF" }
                    }
                    Column {
                        width: parent.width - 48 - 36 - 20
                        anchors.verticalCenter: parent.verticalCenter
                        TypeText { role: "body"; font.weight: Font.Bold; text: "Daydream" }
                        TypeText { role: "small"; text: "Materiux Sessions" }
                        Item { width: 1; height: 9 }
                        Meter { width: parent.width; value: 0.38; fill: Theme.tertiary }
                    }
                    RoundButton { anchors.verticalCenter: parent.verticalCenter; icon: "play"; iconSize: 19; accent: true; label: "Play" }
                }
            }
            Item {
                width: parent.width
                height: 34
                TypeText { anchors.bottom: parent.bottom; anchors.bottomMargin: 2; x: 2; role: "eyebrow"; text: "Active windows" }
                Icon { anchors.right: parent.right; anchors.bottom: parent.bottom; name: "arrow"; size: 17; color: Theme.primary }
            }
            Grid {
                width: parent.width
                columns: 2
                spacing: 8
                Repeater {
                    model: win.apps.slice(0, 4)
                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        width: (desk.width - 8) / 2
                        height: 106
                        radius: Radius.windowCard
                        color: Theme.surface
                        Rectangle {
                            x: 9; y: 9; width: parent.width - 18; height: 65
                            radius: Radius.thumbnail
                            color: Theme.background
                            Column {
                                x: 7; y: 10; width: parent.width - 14; spacing: 6
                                Repeater {
                                    model: [0.85, 0.63, 0.75]
                                    delegate: Rectangle {
                                        required property real modelData
                                        width: parent.width * modelData; height: 4; radius: 2
                                        color: Theme.surfaceContentMuted; opacity: 0.45
                                    }
                                }
                            }
                        }
                        Row {
                            x: 9; y: 82; spacing: 9
                            Icon { name: card.modelData.icon; size: 16; color: Theme.primary }
                            TypeText { role: "small"; muted: false; text: card.modelData.name; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }
            }
            Item { width: 1; height: 6 }
            SearchField { width: parent.width }
        }
    }

    // A stand-in for a focused Wayland client (preview only).
    Rectangle {
        visible: win.appMode
        y: Space.statusHeight
        width: parent.width
        height: parent.height - Space.statusHeight
        color: Theme.background
        Column {
            x: 15
            width: parent.width - 30
            Item {
                width: parent.width; height: 52
                TypeText { anchors.verticalCenter: parent.verticalCenter; role: "appTitle"; text: "Signal" }
                Icon { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; name: "more" }
            }
            Repeater {
                model: ["Alex", "Development", "Friends", "Community", "Saved messages", "Family", "Linux enthusiasts", "Weekend plans", "Design team"]
                delegate: Item {
                    id: chat
                    required property string modelData
                    required property int index
                    width: parent.width
                    height: 72
                    Rectangle {
                        width: 44; height: 44; radius: 22
                        anchors.verticalCenter: parent.verticalCenter
                        color: ["#B8C6FF", "#D1BAFF", "#EFB6D2", "#B9DDC4"][chat.index % 4]
                        Text { anchors.centerIn: parent; text: chat.modelData[0]; font.pixelSize: 18; color: "#33264D" }
                    }
                    Column {
                        x: 55; anchors.verticalCenter: parent.verticalCenter
                        TypeText { role: "label"; font.weight: Font.Bold; text: chat.modelData }
                        TypeText { role: "small"; text: "Sample message" }
                    }
                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.surface }
                }
            }
        }
    }

    StatusBar {
        width: parent.width
        time: Qt.formatTime(win.sampleTime, "hh:mm")
        desktop: !win.appMode
        workspaceCount: win.workspaceNames.length
        workspace: 0
        workspaceNames: win.workspaceNames
        wifi: true
        cellular: true
        battery: 82
    }
    Rectangle {   // the camera cutout; on the phone it is the hardware
        visible: win.appMode
        width: 11; height: 11; radius: 5.5
        x: (parent.width - width) / 2; y: 9
        color: "#08070B"
    }

    DesktopDock {
        visible: !win.appMode
        x: 10
        width: parent.width - 20
        y: parent.height - 20 - height
        pinned: win.pinned
    }

    // Overlay host: between the status bar and the edge strip.
    Item {
        id: overlay
        visible: win.appMode
        y: Space.statusHeight
        width: parent.width
        height: parent.height - Space.statusHeight - Space.edgeHeight
        Scrim {
            anchors.fill: parent
            strength: win.scene === "dock" ? Theme.scrimDockOpacity : 1
        }
        ContextualDock {
            visible: win.scene === "dock"
            x: Space.sheetInset
            width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            apps: win.apps
        }
        GestureDeck {
            visible: win.scene.startsWith("deck") || win.scene === "desktop-stage"
            x: Space.sheetInset
            width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            opacity: win.scene === "desktop-stage" ? 0.35 : 1
            rise: win.scene === "desktop-stage" ? 40 : 0
            scale: win.scene === "desktop-stage" ? 0.95 : 1
            workspaceName: win.workspaceNames[0]
            apps: win.apps
        }
    }
    Item {
        visible: ["launcher", "spaces", "controls", "layouts"].indexOf(win.scene) >= 0
        y: Space.statusHeight
        width: parent.width
        height: parent.height - Space.statusHeight - Space.edgeHeight
        Launcher {
            visible: win.scene === "launcher"
            x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            apps: [
                { id: "files", name: "Files", icon: "folder", tint: "#D1BAFF", type: "Linux", running: true },
                { id: "terminal", name: "Terminal", icon: "terminal", tint: "#B9DDC4", type: "Linux" },
                { id: "browser", name: "Browser", icon: "globe", tint: "#B8C6FF", type: "Linux", running: true },
                { id: "signal", name: "Signal", icon: "chat", tint: "#B8C6FF", type: "Android", android: true, running: true },
                { id: "notes", name: "Notes", icon: "notes", tint: "#EFB6D2", type: "Linux", running: true },
                { id: "music", name: "Music", icon: "music", tint: "#F6C8AE", type: "Linux" },
                { id: "settings", name: "Settings", icon: "settings", tint: "#D1BAFF", type: "System" },
                { id: "camera", name: "Camera", icon: "camera", tint: "#B9D8D6", type: "Linux", running: true }
            ]
        }
        WorkspaceOverview {
            visible: win.scene === "spaces"
            x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            current: 0
            workspaces: [
                { name: "Personal", lastIcon: "folder", apps: [{ icon: "folder" }, { icon: "chat" }, { icon: "globe" }, { icon: "notes" }, { icon: "camera" }] },
                { name: "Development", lastIcon: "terminal", apps: [{ icon: "terminal" }, { icon: "notes" }] },
                { name: "Media", lastIcon: "music", apps: [{ icon: "music" }] },
                { name: "Android", lastIcon: "chat", apps: [{ icon: "chat" }] }
            ]
            apps: win.apps.slice(0, 4)
        }
        SystemPanel {
            visible: win.scene === "controls"
            x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            wifi: true; bluetooth: false; quiet: false
            brightness: 75; volume: 48
            media: ({ title: "Daydream", artist: "Materiux Sessions", playing: false })
        }
        LayoutPicker {
            visible: win.scene === "layouts"
            x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            available: ["focused", "split", "float"]
        }
    }
    StageChip {
        visible: win.scene === "desktop-stage"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 46
        stage: "desktop"
    }

    EdgeZone {
        anchors.bottom: parent.bottom
        width: parent.width
        screenHeight: win.height
        highlighted: win.scene === "desktop-stage"
    }

    Timer {
        running: win.out !== ""
        interval: 400
        onTriggered: win.contentItem.grabToImage(result => {
            result.saveToFile(win.out)
            Qt.quit()
        })
    }
}
