// SPDX-License-Identifier: GPL-3.0-or-later
// Development preview, not part of the shell and never installed: renders
// the components in the prototype's phone frame with SAMPLE DATA, to
// compare against design/prototype/materiux-prototype.html. The "app" here
// is a drawing standing in for a Wayland client.
//
//   qml -I shell/qml shell/preview/Preview.qml -- --scene deck --out deck.png
// scenes: desktop, dock, deck, deck-one (one running app), desktop-stage,
// launcher, spaces, controls,
// layouts; add -light to any of them for the light theme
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
    // "<scene>-light" renders <scene> in the light theme.
    readonly property string sceneArg: arg("--scene", "desktop")
    readonly property bool light: sceneArg.endsWith("-light")
    readonly property string scene: light ? sceneArg.slice(0, -6) : sceneArg
    readonly property string out: arg("--out", "")
    readonly property bool appMode: scene !== "desktop"
    Component.onCompleted: {
        Theme.variant = light ? "light" : "dark"
        Theme.subdued = arg("--subdued", "") === "1"
        Motion.reduced = out !== ""      // render the end state, not mid-animation
    }

    // SAMPLE DATA (preview only)
    readonly property date sampleTime: new Date(2026, 11, 17, 14, 28)
    readonly property var workspaceNames: ["Personal", "Development", "Media", "Android"]
    readonly property var apps: [
        { id: "files", name: "Files", icon: "folder", tone: "lavender", running: true },
        { id: "signal", name: "Signal", icon: "chat", tone: "periwinkle", android: true, running: true, focused: true },
        { id: "browser", name: "Browser", icon: "globe", tone: "periwinkle", running: true },
        { id: "notes", name: "Notes", icon: "notes", tone: "pink", running: true },
        { id: "camera", name: "Camera", icon: "camera", tone: "sage", running: true }
    ]
    readonly property var pinned: [
        { id: "files", name: "Files", icon: "folder", tone: "lavender", running: true },
        { id: "terminal", name: "Terminal", icon: "terminal", tone: "sage", running: false },
        { id: "browser", name: "Browser", icon: "globe", tone: "periwinkle", running: true },
        { id: "signal", name: "Signal", icon: "chat", tone: "periwinkle", running: true }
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
                spacing: 6
                WeatherWidget {
                    width: (parent.width - 6) / 2
                    height: Math.max(implicitHeight, memory.implicitHeight)
                    tight: ["topRight", "bottomRight"]
                    temperature: "8°"
                    condition: "Partly cloudy"
                }
                ResourceWidget {
                    id: memory
                    width: (parent.width - 6) / 2
                    tight: ["topLeft", "bottomLeft"]
                    value: "3.2 GB"
                    fraction: 0.27
                    label: "Memory · 12 GB"
                }
            }
            MediaWidget {
                width: parent.width
                media: ({ title: "Daydream", artist: "Materiux Sessions", playing: false, progress: 0.38 })
            }
            CalendarWidget {
                width: parent.width
                date: win.sampleTime
            }
            NotificationsWidget {
                width: parent.width
                notifications: [
                    { app: "Signal", icon: "chat", tone: "periwinkle", title: "Alex", body: "Sample message" },
                    { app: "Notes", icon: "notes", tone: "pink", title: "Shopping list", body: "Sample reminder" }
                ]
            }
            Item {
                width: parent.width
                height: 34
                TypeText { anchors.bottom: parent.bottom; anchors.bottomMargin: 2; role: "eyebrow"; text: "Active windows" }
                Icon { anchors.right: parent.right; anchors.bottom: parent.bottom; name: "arrow"; size: 18; color: Theme.surfaceContent }
            }
            Grid {
                width: parent.width
                columns: 2
                spacing: 6
                Repeater {
                    model: win.apps.slice(0, 4)
                    delegate: WindowCard {
                        required property var modelData
                        width: (desk.width - 6) / 2
                        title: modelData.name
                        icon: modelData.icon
                        tone: modelData.tone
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
                        color: Theme.accent(Theme.toneNames[chat.index % 5]).fill
                        Text { anchors.centerIn: parent; text: chat.modelData[0]; font.pixelSize: 18; color: Theme.accent(Theme.toneNames[chat.index % 5]).content }
                    }
                    Column {
                        x: 55; anchors.verticalCenter: parent.verticalCenter
                        TypeText { role: "label"; font.weight: Font.Bold; text: chat.modelData }
                        TypeText { role: "small"; text: "Sample message" }
                    }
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
            visible: win.scene === "deck" || win.scene === "deck-one" || win.scene === "desktop-stage"
            x: Space.sheetInset
            width: parent.width - 2 * Space.sheetInset
            y: parent.height - Space.sheetInsetBottom - height
            opacity: win.scene === "desktop-stage" ? 0.35 : 1
            rise: win.scene === "desktop-stage" ? 40 : 0
            scale: win.scene === "desktop-stage" ? 0.95 : 1
            workspaceName: win.workspaceNames[0]
            apps: win.scene === "deck-one" ? win.apps.filter(a => a.focused) : win.apps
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
                { id: "files", name: "Files", icon: "folder", tone: "lavender", type: "Linux", running: true },
                { id: "terminal", name: "Terminal", icon: "terminal", tone: "sage", type: "Linux" },
                { id: "browser", name: "Browser", icon: "globe", tone: "periwinkle", type: "Linux", running: true },
                { id: "signal", name: "Signal", icon: "chat", tone: "periwinkle", type: "Android", android: true, running: true },
                { id: "notes", name: "Notes", icon: "notes", tone: "pink", type: "Linux", running: true },
                { id: "music", name: "Music", icon: "music", tone: "peach", type: "Linux" },
                { id: "settings", name: "Settings", icon: "settings", tone: "lavender", type: "System" },
                { id: "camera", name: "Camera", icon: "camera", tone: "sage", type: "Linux", running: true }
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
