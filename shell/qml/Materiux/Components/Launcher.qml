// SPDX-License-Identifier: GPL-3.0-or-later
// The universal launcher (spec §9): native and Android apps in one grid,
// filtered as you type. Opening an app is the caller's job (dismiss sheets,
// retract the dock, focus, maximise).
// apps: [{ id, name, icon, source, tint, android, running, type }]
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var apps: []
    property alias query: input.text
    readonly property var results: filter(apps, query)
    signal appActivated(string appId)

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
    Rectangle {
        width: parent.width
        height: 41
        radius: Radius.search
        color: Theme.surfaceRaised
        Icon {
            x: 13
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 18
            color: Theme.primary
        }
        TextInput {
            id: input
            x: 13 + 18 + 9
            width: parent.width - x - 13
            anchors.verticalCenter: parent.verticalCenter
            font.family: Type.family
            font.pixelSize: 13
            color: Theme.surfaceContent
            selectionColor: Theme.primaryContainer
            clip: true
            Accessible.role: Accessible.EditableText
            Accessible.name: "Search applications"
            TypeText {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === "" && !input.activeFocus
                role: "label"
                font.pixelSize: 13
                muted: true
                text: "Search applications…"
            }
        }
    }
    Item { width: 1; height: 17 }
    Item {
        width: parent.width
        height: 16
        TypeText { x: 2; anchors.verticalCenter: parent.verticalCenter; role: "eyebrow"; text: "Linux + Android" }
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
