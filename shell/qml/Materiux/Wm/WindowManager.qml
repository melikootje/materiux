// SPDX-License-Identifier: GPL-3.0-or-later
// The Materiux window-management interface (docs/M4_COMPOSITOR_QUALIFICATION.md,
// "Window management Materiux needs"). The shell talks only to this object;
// a backend fills it in for one compositor and says what it can do through
// `capabilities`, so the shell hides what is missing instead of faking it
// (SHELL_UX_SPEC §11). No compositor internals reach QML outside a backend.
//
// windows: [{ id, appId, title, workspace, focused, visible }]
// workspaces: [{ index, windows, active }]   index counts from 1
import QtQuick

QtObject {
    id: root
    // What the running backend supports. Every key is always present.
    property var capabilities: ({
        enumerate: false,       // windows above is filled and kept current
        activate: false,        // activate(id) works
        close: false,
        desktop: false,         // showDesktop() works
        workspaces: false,      // workspaces, switchWorkspace(i)
        moveToWorkspace: false,
        layouts: false,         // setLayout(name)
        events: false           // updates arrive without polling
    })
    property string backendName: "none"
    property var windows: []
    property var workspaces: []
    property int activeWorkspace: 0
    property bool desktopShown: false

    // Requests. A backend replaces these; the defaults do nothing and log, so
    // a missing capability is visible in the session log, never silent.
    property var activate: function (id) { console.warn("wm: activate unsupported") }
    property var close: function (id) { console.warn("wm: close unsupported") }
    property var showDesktop: function () { console.warn("wm: desktop unsupported") }
    property var switchWorkspace: function (index) { console.warn("wm: workspaces unsupported") }
    property var moveToWorkspace: function (id, index) { console.warn("wm: move unsupported") }
    property var setLayout: function (name) { console.warn("wm: layouts unsupported") }
}
