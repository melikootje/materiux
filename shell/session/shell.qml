// SPDX-License-Identifier: GPL-3.0-or-later
// Materiux development session for Quickshell (M4 attended qualification).
// Revision 3.2 navigation on a real compositor: the bottom-edge strip, the
// contextual dock, the Gesture Deck, the workspace overview, the launcher
// and the desktop, driven through Materiux.Wm (MangoWM backend for now).
// The top shade (§7d): notifications, and pulled further the quick
// settings, from the status area. Not the production shell: no lock screen
// here (the lock gates are open), and the backend uses the compositor IPC
// directly. Run as the session user:
//   QML_IMPORT_PATH=<repo>/shell/qml qs -p <repo>/shell/session/shell.qml
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import Materiux.Theme
import Materiux.Components
import Materiux.Services
import Materiux.Wm
import Materiux.Gesture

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
    // DesktopEntries scans XDG application directories asynchronously. Its
    // values property changes when the scan completes; keep the launcher
    // bound to it rather than taking an empty startup snapshot. Waydroid is
    // offered by the development session above until M8 integrates it.
    readonly property var nativeApps: DesktopApps.toLauncher(
        DesktopEntries.applications.values,
        name => Quickshell.iconPath(name, true), ["Waydroid"])
    readonly property var launcherApps: launchable.concat(nativeApps)
    property string sheet: ""          // "", dock, deck, overview, launcher
    property string preview: ""        // the stage a release would commit
    // Edge gestures of the 2026-12-18 amendment (SHELL_UX_SPEC §7c), on by
    // the owner's request; either can be turned off here.
    property bool sideEdgeGestures: true      // left: back, right: forward
    property bool bottomEdgeSwitching: true   // sideways along the bottom edge: previous/next app
    // The side-edge gesture in progress (for its indicator).
    property string sideActive: ""     // "", left, right
    property real sideProgress: 0
    property bool sideArmed: false
    property real sideY: 0
    property string lastFocusedWindow: ""
    property var backHistory: []
    property string backTarget: ""
    // The sheet on screen: it stays a moment after `sheet` clears, while
    // it leaves (falls and fades, Motion.sheetLeave).
    property string shownSheet: ""
    property bool leaving: false
    signal expandFromDock()            // the compact dock is becoming the deck

    function show(next) {
        if (next === "deck" && sheet === "dock") expandFromDock()
        sheet = next
    }
    onSheetChanged: {
        if (sheet !== "") { leaveTimer.stop(); leaving = false; shownSheet = sheet }
        else if (shownSheet !== "" && !Motion.reduced) { leaving = true; leaveTimer.restart() }
        else shownSheet = ""
    }
    Timer {
        id: leaveTimer
        interval: Motion.sheetLeave
        onTriggered: { shell.leaving = false; shell.shownSheet = "" }
    }

    MangoBackend { id: wm }
    StatusData { id: statusData }

    function rememberFocus() {
        if (wm.desktopShown) return
        const focused = wm.windows.find(w => w.focused)
        const id = focused ? focused.id : ""
        if (id !== "" && id === backTarget) {
            backTarget = ""
            backTargetTimeout.stop()
        } else if (id !== "" && lastFocusedWindow !== "" && id !== lastFocusedWindow && backTarget === "") {
            backHistory = backHistory.filter(oldId => oldId !== id)
            backHistory = backHistory.concat([lastFocusedWindow])
        }
        lastFocusedWindow = id
        backHistory = backHistory.filter(oldId => wm.windows.some(w => w.id === oldId))
    }
    Connections {
        target: wm
        function onWindowsChanged() { shell.rememberFocus() }
        function onDesktopShownChanged() {
            if (wm.desktopShown) {
                shell.backHistory = []
                shell.lastFocusedWindow = ""
                shell.backTarget = ""
                backTargetTimeout.stop()
            }
        }
    }
    Timer { id: backTargetTimeout; interval: 1500; onTriggered: shell.backTarget = "" }
    SystemControls { id: controls }
    // Read only while the desktop is what the user sees.
    ResourceData { id: resourceData; active: wm.desktopShown || !wm.windows.some(w => w.visible) }

    // The session's notification server (org.freedesktop.Notifications):
    // the shade lists what it receives, newest first, until dismissed.
    NotificationServer {
        id: notificationServer
        keepOnReload: true
        bodySupported: true
        onNotification: n => n.tracked = true
    }
    readonly property var notificationList: Models.values(notificationServer.trackedNotifications).slice().reverse()
        .map(n => ({ id: n.id, app: n.appName || "Notification", title: n.summary, body: n.body || "" }))
    function dismissNotification(id) {
        const list = Models.values(notificationServer.trackedNotifications).filter(n => n.id === id)
        for (const n of list) n.dismiss()
    }
    function clearNotifications() {
        for (const n of Models.values(notificationServer.trackedNotifications).slice()) n.dismiss()
    }

    // The top shade: committed stage, and the pull in progress (-1: none).
    property string shadeStage: ""       // "", notifications, controls
    property real shadePull: -1
    property string shadePreview: ""
    function openShade(stage) {
        sheet = ""
        if (shadeStage === "") controls.refresh()
        shadeStage = stage
    }
    function closeShade() { shadePull = -1; shadeStage = "" }
    function pullShade(distance, screenHeight) {
        if (shadePull < 0) { sheet = ""; controls.refresh() }
        shadePull = distance
        shadePreview = TopGesture.release(distance, screenHeight, shadeStage)
    }
    function releaseShade(distance, screenHeight) {
        shadePull = -1
        const s = TopGesture.release(distance, screenHeight, shadeStage)
        console.log("materiux-session shade", s === "" ? "cancelled" : s)
        shadeStage = s
    }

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
        if (id.startsWith("desktop:")) {
            const entry = DesktopEntries.byId(id.slice(8))
            if (entry) Quickshell.execDetached(DesktopApps.launchContext(entry, Quickshell.env("HOME"), Date.now()))
            else console.warn("materiux-session: desktop entry disappeared", id)
            sheet = ""
            return
        }
        for (let i = 0; i < launchable.length; i++)
            if (launchable[i].id === id)
                Quickshell.execDetached(DesktopApps.scoped(launchable[i].command
                                        || ["/usr/lib/qt6/bin/qml", appDir + launchable[i].file], launchable[i].id, Date.now()))
        sheet = ""
    }
    function activate(id) { wm.activate(id); sheet = "" }

    // Left Back dismisses Squeekboard before navigating. If no keyboard is
    // visible, return through recently focused windows, then show desktop.
    // Right Forward remains an application action.
    function edgeNavigate(side) {
        if (shadeStage !== "") { if (side === "left") closeShade(); return }
        if (sheet !== "") { if (side === "left") sheet = ""; return }
        if (side === "left") { keyboardProbe.running = true; return }
        if (wm.desktopShown || !wm.windows.some(w => w.focused)) return
        Quickshell.execDetached(["wtype", "-k", "XF86Forward"])
    }
    function finishBack(keyboardVisible) {
        if (keyboardVisible) {
            Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "sm.puri.OSK0",
                                     "--object-path", "/sm/puri/OSK0", "--method",
                                     "sm.puri.OSK0.SetVisible", "false"])
            return
        }
        if (backHistory.length) {
            const previous = backHistory[backHistory.length - 1]
            backHistory = backHistory.slice(0, -1)
            backTarget = previous
            backTargetTimeout.restart()
            wm.activate(previous)
        } else if (!wm.desktopShown) {
            wm.showDesktop()
        }
    }
    property bool keyboardVisibleResult: false
    property Process keyboardProbe: Process {
        command: ["gdbus", "call", "--session", "--dest", "sm.puri.OSK0",
                  "--object-path", "/sm/puri/OSK0", "--method",
                  "org.freedesktop.DBus.Properties.Get", "sm.puri.OSK0", "Visible"]
        running: false
        stdout: SplitParser {
            onRead: line => shell.keyboardVisibleResult = line.indexOf("true") >= 0
        }
        onExited: shell.finishBack(shell.keyboardVisibleResult)
    }
    // Sideways along the bottom edge: the previous or next app of this
    // workspace, in the compositor's order; nothing past either end.
    function switchApp(step) {
        if (!bottomEdgeSwitching) return
        const list = wm.windows.filter(w => w.workspace === wm.activeWorkspace)
        let i = list.findIndex(w => w.focused)
        if (wm.desktopShown || i < 0) return
        i += step
        if (i < 0 || i >= list.length) return
        console.log("materiux-session switch", step)
        wm.activate(list[i].id)
    }
    function commit(stage) {
        console.log("materiux-session commit", stage)
        closeShade()
        if (stage === "desktop") { wm.showDesktop(); sheet = "" }
        else show(stage)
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
            id: desktopWindow
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "materiux-desktop"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: Theme.background
            Wallpaper { anchors.fill: parent }
            // Desktop widgets that need no service beyond the clock
            // (Revision 3.3); weather, resources and media join with theirs.
            // Arriving on the desktop (Revision 3.3.1 §6): the widgets and
            // the dock rise in one after another, the floral clock blooms and
            // today's marker unfolds. Only when the desktop is shown, never
            // while an app covers it.
            function arrive() {
                arrival.play(arrival.children(widgets).concat([desktopDock]))
                clockCard.bloom()
                week.bloom()
            }
            Stagger { id: arrival; initialDelay: 40; interval: 50; duration: Motion.bloom; distance: 18 }
            Connections {
                target: wm
                function onDesktopShownChanged() { if (wm.desktopShown) desktopWindow.arrive() }
            }
            Component.onCompleted: arrive()
            // Workspace dots (prototype .dots), centred just below the status
            // area: inside it they covered the Pixel 7 Pro's camera hole
            // (owner, 2026-12-18).
            WorkspaceDots {
                id: desktopDots
                anchors.horizontalCenter: parent.horizontalCenter
                y: Space.statusHeight + 2
                visible: wm.workspaces.length > 0
                count: wm.workspaces.length
                current: wm.activeWorkspace - 1
                names: wm.workspaces.map(w => "Workspace " + w.index)
                onSelected: index => wm.switchWorkspace(index + 1)
            }
            // The widgets scroll when they need more room than there is
            // above the dock.
            Flickable {
                id: widgetArea
                x: 12
                y: desktopDots.y + desktopDots.height + 8
                width: parent.width - 24
                height: desktopDock.y - y - 8
                contentHeight: widgets.implicitHeight
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                Column {
                    id: widgets
                    width: widgetArea.width
                    spacing: 6
                    ClockCard { id: clockCard; width: parent.width }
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
                    // The spec's two-column system-monitoring pair. Weather
                    // would take the first column; with no weather service
                    // it is left out, never invented.
                    Row {
                        width: parent.width
                        spacing: 6
                        // On the readings, not the children's visibility: a
                        // child of a hidden row reads as hidden itself.
                        visible: resourceData.memoryValue !== "" || resourceData.cpuValue !== ""
                        ResourceWidget {
                            id: memoryWidget
                            width: (parent.width - 6) / 2
                            icon: "cpu"
                            value: resourceData.memoryValue
                            fraction: resourceData.memoryFraction
                            label: resourceData.memoryLabel
                        }
                        ResourceWidget {
                            id: cpuWidget
                            width: (parent.width - 6) / 2
                            icon: "layers"
                            value: resourceData.cpuValue
                            fraction: resourceData.cpuFraction
                            label: resourceData.cpuLabel
                        }
                    }
                    MediaWidget {
                        width: parent.width
                        media: controls.media
                        onPlayPauseRequested: controls.playPause()
                    }
                    NotificationsWidget {
                        width: parent.width
                        notifications: shell.notificationList
                    }
                }
            }
            DesktopDock {
                id: desktopDock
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

    // The status area: time, Wi-Fi and
    // battery from their services; its button opens the quick settings,
    // and a drag down from it pulls the shade. The centre stays clear of
    // the Pixel 7 Pro's camera cutout. It takes the touches of its 39 px
    // and reserves them: the compositor places windows below it, so an
    // app never draws under the bar.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: statusWindow
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "materiux-status"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: Space.statusHeight
            anchors { top: true; left: true; right: true }
            implicitHeight: Space.statusHeight
            color: "transparent"
            StatusBar {
                anchors.fill: parent
                time: statusData.time
                battery: statusData.battery
                wifi: statusData.wifiConnected
                desktop: false              // the dots are on the desktop, below the camera hole
                solid: !wm.desktopShown && wm.windows.some(w => w.visible)
                controlsEnabled: true
                onControlsRequested: shell.openShade("controls")
                onPullMoved: distance => shell.pullShade(distance, statusWindow.modelData.height)
                onPullReleased: distance => shell.releaseShade(distance, statusWindow.modelData.height)
                onPullCancelled: shell.shadePull = -1
            }
        }
    }

    // The top shade, above the status area while it is out.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: shell.shadeStage !== "" || shell.shadePull >= 0 || shade.shown
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "materiux-shade"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            NotificationShade {
                id: shade
                anchors.fill: parent
                stage: shell.shadePull >= 0 ? (shell.shadePreview || "notifications") : shell.shadeStage
                pull: shell.shadePull
                notifications: shell.notificationList
                wifi: controls.wifi
                wifiConnected: statusData.wifiConnected
                bluetooth: controls.bluetooth
                brightness: controls.brightness
                volume: controls.volume
                media: controls.media
                battery: statusData.battery
                charging: statusData.battery >= 0 && !statusData.batteryDischarging
                onDismissRequested: shell.closeShade()
                onExpandRequested: shell.openShade("controls")
                onNotificationDismissed: id => shell.dismissNotification(id)
                onClearAllRequested: shell.clearNotifications()
                onToggled: control => {
                    if (control === "wifi") controls.toggleWifi()
                    else if (control === "bluetooth") controls.toggleBluetooth()
                }
                onAppearanceRequested: Theme.variant = Theme.dark ? "light" : "dark"
                onBrightnessMoved: value => controls.setBrightness(value)
                onVolumeMoved: value => controls.setVolume(value)
                onPlayPauseRequested: controls.playPause()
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
            visible: shell.preview !== "" || shell.sideActive !== ""
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "materiux-preview"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            mask: Region {}
            onVisibleChanged: if (visible) chip.appear()
            BackIndicator {
                side: shell.sideActive === "" ? "left" : shell.sideActive
                active: shell.sideActive !== ""
                progress: shell.sideProgress
                armed: shell.sideArmed
                fingerY: shell.sideY
            }
            StageChip {
                id: chip
                visible: shell.preview !== ""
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
            visible: shell.shownSheet !== ""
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
            onVisibleChanged: if (visible) scrim.appear()
            Connections {
                target: shell
                function onExpandFromDock() { deck.enterFrom = { height: dock.height, radius: dock.radius } }
            }
            // Everything on the sheet layer leaves together: the scrim and
            // the sheet fade while the sheet falls (no animation on return).
            Item {
                id: stack
                anchors.fill: parent
                property real drop: 0          // the sheets fall; the scrim only fades
                states: State {
                    name: "leaving"
                    when: shell.leaving
                    PropertyChanges { stack.opacity: 0; stack.drop: Motion.sheetLeaveDistance }
                }
                transitions: Transition {
                    to: "leaving"
                    NumberAnimation {
                        properties: "opacity,drop"
                        duration: Motion.ms(Motion.sheetLeave)
                        easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedAccelerate
                    }
                }
                Scrim {
                    id: scrim
                    anchors.fill: parent
                    strength: shell.shownSheet === "dock" ? Theme.scrimDockOpacity : 1
                    onDismissRequested: shell.sheet = ""
                }
                ContextualDock {
                    id: dock
                    visible: shell.shownSheet === "dock"
                    rise: stack.drop
                    x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                    y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                    apps: shell.workspaceApps
                    onDesktopRequested: shell.commit("desktop")
                    onDeckRequested: shell.show("deck")
                    onAppActivated: appId => shell.activate(appId)
                    onDismissRequested: shell.sheet = ""
                }
                GestureDeck {
                    id: deck
                    visible: shell.shownSheet === "deck"
                    rise: stack.drop
                    x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                    y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                    workspaceName: wm.desktopShown ? "Desktop" : "Workspace " + wm.activeWorkspace
                    apps: shell.allApps
                    layoutsAvailable: false        // layouts come with M5 (spec §11)
                    onDesktopRequested: shell.commit("desktop")
                    onOverviewRequested: shell.sheet = "overview"
                    onLauncherRequested: shell.sheet = "launcher"
                    onControlsRequested: shell.openShade("controls")
                    onAppActivated: appId => shell.activate(appId)
                    onDismissRequested: shell.sheet = ""
                }
                WorkspaceOverview {
                    visible: shell.shownSheet === "overview"
                    rise: stack.drop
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
                    visible: shell.shownSheet === "launcher"
                    rise: stack.drop
                    x: Space.sheetInset; width: parent.width - 2 * Space.sheetInset
                    y: parent.height - Space.edgeHeight - Space.sheetInsetBottom - height
                    apps: shell.launcherApps
                    onAppActivated: appId => shell.launch(appId)
                    onDismissRequested: shell.sheet = ""
                }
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
                onAppSwitchRequested: step => shell.switchApp(step)
            }
        }
    }

    // The side edges: narrow strips that take input only there. They keep
    // clear of space other surfaces reserve, so they stop above the
    // on-screen keyboard and never take its edge keys, and they end above
    // the bottom-edge strip.
    Variants {
        model: {
            const list = []
            for (let i = 0; i < Quickshell.screens.length; i++)
                for (const side of ["left", "right"]) list.push({ screen: Quickshell.screens[i], side: side })
            return list
        }
        PanelWindow {
            id: sideWindow
            required property var modelData
            visible: shell.sideEdgeGestures
            screen: modelData.screen
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "materiux-side-" + modelData.side
            exclusionMode: ExclusionMode.Normal
            anchors { top: true; bottom: true; left: modelData.side === "left"; right: modelData.side === "right" }
            implicitWidth: Space.sideEdgeWidth
            color: "transparent"
            mask: Region { item: sideStrip }
            SideEdge {
                id: sideStrip
                anchors { fill: parent; bottomMargin: Space.edgeHeight }
                side: sideWindow.modelData.side
                onProgressed: (progress, armed, y) => {
                    shell.sideActive = side; shell.sideProgress = progress; shell.sideArmed = armed; shell.sideY = y
                }
                onCommitted: { shell.sideActive = ""; shell.edgeNavigate(side) }
                onCancelled: shell.sideActive = ""
            }
        }
    }
}
