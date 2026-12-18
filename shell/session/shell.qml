// SPDX-License-Identifier: GPL-3.0-or-later
// Materiux development session for Quickshell (M4 attended qualification).
// Revision 3.2 navigation on a real compositor: the bottom-edge strip, the
// contextual dock, the Gesture Deck, the workspace overview, the launcher
// and the desktop, driven through Materiux.Wm (MangoWM backend for now).
// Not the production shell: no lock screen here (the lock gates are open),
// no status bar or system panel yet, and the backend uses the compositor
// IPC directly. Run as the session user:
//   QML_IMPORT_PATH=<repo>/shell/qml qs -p <repo>/shell/session/shell.qml
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Materiux.Theme
import Materiux.Components
import Materiux.Wm

ShellRoot {
    id: shell
    readonly property string appDir: Qt.resolvedUrl("apps/").toString().replace("file://", "")
    // Test apps the launcher and desktop dock offer.
    readonly property var launchable: [
        { id: "scroll", name: "Scroll test", icon: "layout", file: "ScrollTest.qml" },
        { id: "type", name: "Typing test", icon: "notes", file: "TypeTest.qml" },
        { id: "touch", name: "Touch test", icon: "float", file: "TouchTest.qml" },
        // Waydroid's own window (needs the waydroid container running).
        { id: "android", name: "Android", icon: "globe", command: ["waydroid", "show-full-ui"] }
    ]
    property string sheet: ""          // "", dock, deck, overview, launcher
    property string preview: ""        // the stage a release would commit

    MangoBackend { id: wm }

    function iconFor(title) {
        for (let i = 0; i < launchable.length; i++)
            if (launchable[i].name === title) return launchable[i].icon
        return title === "Waydroid" ? "globe" : "grid"
    }
    function appsOf(list) {
        return list.map(w => ({ id: w.id, name: w.title, icon: iconFor(w.title),
                                focused: w.focused, running: true }))
    }
    readonly property var workspaceApps: appsOf(wm.windows.filter(w => w.workspace === wm.activeWorkspace))
    readonly property var allApps: appsOf(wm.windows)

    function launch(id) {
        // The desktop tag stays empty: an app started from the desktop opens
        // on the workspace the user came from (spec §6 Desktop).
        if (wm.desktopShown) wm.switchWorkspace(wm.activeWorkspace)
        for (let i = 0; i < launchable.length; i++)
            if (launchable[i].id === id)
                Quickshell.execDetached(launchable[i].command
                                        || ["/usr/lib/qt6/bin/qml", appDir + launchable[i].file])
        sheet = ""
    }
    function activate(id) { wm.activate(id); sheet = "" }
    function commit(stage) {
        console.log("materiux-session commit", stage)
        if (stage === "desktop") { wm.showDesktop(); sheet = "" }
        else sheet = stage
    }

    // The desktop: beneath every window, so it shows when no window covers
    // it (the desktop tag or an empty workspace). It takes no layout space.
    // Every layer surface is made per screen and remade when a screen
    // (re)appears: after a resume MangoWM tears the output down and
    // creates it again, which closes all layer surfaces.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "materiux-desktop"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: Theme.background
            Wallpaper { anchors.fill: parent }
            // Desktop widgets that need no service beyond the clock
            // (Revision 3.3); weather, resources and media join with theirs.
            Column {
                x: 12
                y: 48
                width: parent.width - 24
                spacing: 6
                ClockCard { width: parent.width }
                CalendarWidget {
                    id: week
                    width: parent.width
                    Timer {
                        interval: 60000
                        repeat: true
                        running: true
                        onTriggered: week.date = new Date()
                    }
                }
            }
            DesktopDock {
                x: 10
                width: parent.width - 20
                y: parent.height - 20 - height
                pinned: shell.launchable.map(a => ({ id: a.id, name: a.name, icon: a.icon }))
                onAppActivated: appId => shell.launch(appId)
                onLauncherRequested: shell.sheet = "launcher"
                onOverviewRequested: shell.sheet = "overview"
            }
        }
    }

    // Stage preview while the finger is down: drawn above everything,
    // takes no input at all.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: shell.preview !== ""
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "materiux-preview"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            mask: Region {}
            StageChip {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.4
                stage: shell.preview
            }
        }
    }

    // Sheets: modal while open, everywhere except the edge strip, so the
    // edge gesture keeps working on top of a sheet. While open they take the
    // keyboard (exclusive), so an app's text field loses focus and the
    // on-screen keyboard closes. They keep clear of space other surfaces
    // reserve (the on-screen keyboard), so the launcher's search field
    // stays above the keyboard it opens.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            id: sheets
            visible: shell.sheet !== ""
            // Top, not Overlay: the on-screen keyboard is a top-layer surface,
            // and MangoWM stacks and arranges overlay surfaces before it, so an
            // overlay sheet would cover the keyboard and never see its zone.
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "materiux-sheets"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Normal
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            mask: Region { item: inputArea }
            Item {
                id: inputArea
                anchors { fill: parent; bottomMargin: Space.edgeHeight }
            }
            Scrim {
                anchors.fill: parent
                strength: shell.sheet === "dock" ? Theme.scrimDockOpacity : 1
                onDismissRequested: shell.sheet = ""
            }
            ContextualDock {
                visible: shell.sheet === "dock"
                x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                apps: shell.workspaceApps
                onDesktopRequested: shell.commit("desktop")
                onDeckRequested: shell.sheet = "deck"
                onAppActivated: appId => shell.activate(appId)
                onDismissRequested: shell.sheet = ""
            }
            GestureDeck {
                visible: shell.sheet === "deck"
                x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                workspaceName: wm.desktopShown ? "Desktop" : "Workspace " + wm.activeWorkspace
                apps: shell.allApps
                layoutsAvailable: false        // layouts come with M5 (spec §11)
                onDesktopRequested: shell.commit("desktop")
                onOverviewRequested: shell.sheet = "overview"
                onLauncherRequested: shell.sheet = "launcher"
                onControlsRequested: console.warn("materiux-session: controls not in this session")
                onAppActivated: appId => shell.activate(appId)
                onDismissRequested: shell.sheet = ""
            }
            WorkspaceOverview {
                visible: shell.sheet === "overview"
                x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                workspaces: wm.workspaces.map(w => {
                    var apps = shell.appsOf(wm.windows.filter(x => x.workspace === w.index))
                    return { name: "Workspace " + w.index, lastIcon: apps.length ? apps[0].icon : "grid", apps: apps }
                })
                current: wm.activeWorkspace - 1
                apps: shell.workspaceApps
                onWorkspaceSelected: index => { wm.switchWorkspace(index + 1); shell.sheet = "" }
                onDesktopRequested: shell.commit("desktop")
                onAppActivated: appId => shell.activate(appId)
                onDismissRequested: shell.sheet = ""
            }
            Launcher {
                visible: shell.sheet === "launcher"
                x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                apps: shell.launchable
                onAppActivated: appId => shell.launch(appId)
                onDismissRequested: shell.sheet = ""
            }
        }
    }

    // The bottom-edge strip: input only here, no layout space taken. It
    // ignores space other surfaces reserve: with exclusiveZone 0 the
    // compositor moved it above the on-screen keyboard, away from the edge.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "materiux-edge"
            exclusionMode: ExclusionMode.Ignore
            anchors { left: true; right: true; bottom: true }
            implicitHeight: Space.edgeHeight
            color: "transparent"
            EdgeZone {
                anchors.fill: parent
                screenHeight: Screen.height
                sheetOpen: shell.sheet !== ""
                onStagePreviewed: stage => { shell.preview = stage; console.log("materiux-session preview", stage) }
                onCommitted: stage => { shell.preview = ""; shell.commit(stage) }
                onCancelled: { shell.preview = ""; console.log("materiux-session cancelled") }
                onDismissRequested: { shell.preview = ""; shell.sheet = "" }
            }
        }
    }
}
