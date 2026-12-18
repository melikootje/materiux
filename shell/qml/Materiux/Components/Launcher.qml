// SPDX-License-Identifier: GPL-3.0-or-later
// The universal launcher (spec §9): native and Android apps in one grid,
// filtered as you type. Opening an app is the caller's job (dismiss sheets,
// retract the dock, focus, maximise).
// apps: [{ id, name, icon, source, tone, android, running, type }]
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var apps: []
    property alias query: input.text
    readonly property var results: filter(apps, query)
    signal appActivated(string appId)

    // The search field gives up the keyboard focus when the launcher
    // closes. Otherwise it keeps it while hidden, and every later sheet
    // (the dock, the deck) asks for the on-screen keyboard as soon as the
    // sheet window takes the keyboard.
    onVisibleChanged: if (!visible) input.focus = false

    // Case-insensitive match on the name. Files, commands and actions join
    // as their providers arrive (spec §9).
    function filter(list, q) {
        const needle = q.trim().toLowerCase()
        if (needle === "") return list
        return list.filter(a => a.name.toLowerCase().indexOf(needle) >= 0)
    }

    SheetHeader {
        width: parent.width
        label: "Universal launcher"
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 5 }
    TypeText { role: "sheetTitle"; text: "Applications" }
    Item { width: 1; height: 15 }
    Rectangle {   // a flat tonal pill (Revision 3.3)
        width: parent.width
        height: 52
        radius: height / 2
        color: Theme.tonal
        Icon {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 20
            color: Theme.tonalContent
        }
        TextInput {
            id: input
            x: 18 + 20 + 10
            width: parent.width - x - 18
            anchors.verticalCenter: parent.verticalCenter
            font.family: Type.family
            font.pixelSize: 14
            color: Theme.surfaceContent
            selectionColor: Theme.primaryContainer
            clip: true
            Accessible.role: Accessible.EditableText
            Accessible.name: "Search applications"
            TypeText {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === "" && !input.activeFocus
                role: "body"
                muted: true
                text: "Search applications…"
            }
        }
    }
    Item { width: 1; height: 17 }
    Item {
        width: parent.width
        height: 16
        TypeText { anchors.verticalCenter: parent.verticalCenter; role: "eyebrow"; text: "Linux + Android" }
        TypeText { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; role: "small"; text: "Unified apps" }
    }
    Item { width: 1; height: 12 }
    AppGrid {
        width: parent.width
        model: root.results
        showType: true
        onActivated: appId => root.appActivated(appId)
    }
    TypeText {
        visible: root.results.length === 0
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        role: "small"
        text: "No applications match “" + root.query + "”"
    }
}
