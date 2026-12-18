// SPDX-License-Identifier: GPL-3.0-or-later
// WindowManager backend for MangoWM through its documented JSON IPC, mmsg
// (needs MANGO_INSTANCE_SIGNATURE in the environment, which mango sets for
// what it starts). Development only: in production the shell reaches the
// compositor through the shell control broker, not a user-reachable IPC
// socket (docs/M4_COMPOSITOR_QUALIFICATION.md, privileges by function).
//
// Workspaces are Mango tags 1..workspaceCount, one tag at a time.
// "Desktop" shows desktopTag, kept empty: the windows stay on their
// workspaces and nothing in front of the wallpaper (spec §6 Desktop).
import QtQuick
import Quickshell
import Quickshell.Io

WindowManager {
    id: root
    property int workspaceCount: 4
    property int desktopTag: 9

    backendName: "mango"
    capabilities: ({
        enumerate: true, activate: true, close: true, desktop: true,
        workspaces: true, moveToWorkspace: true, layouts: true, events: true
    })

    function dispatch(args) {
        Quickshell.execDetached(["mmsg", "dispatch"].concat(args))
    }
    activate: function (id) { root.dispatch(["focusid", "client," + id]) }
    close: function (id) { root.dispatch(["killclient", "client," + id]) }
    showDesktop: function () { root.dispatch(["view," + root.desktopTag]) }
    switchWorkspace: function (index) { root.dispatch(["view," + index]) }
    moveToWorkspace: function (id, index) { root.dispatch(["tagsilent," + index, "client," + id]) }
    setLayout: function (name) { root.dispatch(["setlayout," + name]) }

    function readClients(line) {
        var d
        try { d = JSON.parse(line) } catch (e) { return }
        if (!d.clients) return
        root.windows = d.clients.map(function (c) {
            return {
                id: String(c.id), appId: c.appid, title: c.title,
                workspace: c.tags.length ? c.tags[0] : 0,
                focused: c.is_focused, visible: c.is_visible
            }
        })
    }
    function readTags(line) {
        var d
        try { d = JSON.parse(line) } catch (e) { return }
        if (!d.all_tags || !d.all_tags.length) return
        var tags = d.all_tags[0].tags
        var ws = []
        var active = 0
        for (let i = 0; i < tags.length; i++) {
            if (tags[i].is_active) active = tags[i].index
            if (tags[i].index <= root.workspaceCount)
                ws.push({ index: tags[i].index, windows: tags[i].client_count, active: tags[i].is_active })
        }
        root.workspaces = ws
        root.desktopShown = active === root.desktopTag
        // On the desktop, activeWorkspace keeps the one the user came from
        // (workspace 1 if the session started on the desktop).
        root.activeWorkspace = root.desktopShown ? Math.max(1, root.activeWorkspace) : active
    }

    property Process clientWatch: Process {
        command: ["mmsg", "watch", "all-clients"]
        running: true
        stdout: SplitParser { onRead: line => root.readClients(line) }
        onExited: {
            root.windows = []
            root.restart.start()
        }
    }
    property Process tagWatch: Process {
        command: ["mmsg", "watch", "all-tags"]
        running: true
        stdout: SplitParser { onRead: line => root.readTags(line) }
        onExited: {
            root.workspaces = []
            root.activeWorkspace = 0
            root.desktopShown = false
            root.restart.start()
        }
    }
    // A watcher ends if mango restarts; try again rather than show stale state.
    property Timer restart: Timer {
        interval: 1000
        onTriggered: { root.clientWatch.running = true; root.tagWatch.running = true }
    }
}
