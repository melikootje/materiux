// SPDX-License-Identifier: GPL-3.0-or-later
// A four-column grid of applications, as in the launcher and
// the workspace overview.
// model: [{ id, name, icon, source, tone, android, running, focused, type }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Grid {
    id: root
    property var model: []
    property bool showType: false
    signal activated(string appId)

    columns: 4
    columnSpacing: 4
    rowSpacing: 14
    Accessible.role: Accessible.List

    Repeater {
        model: root.model
        delegate: AppIcon {
            required property var modelData
            width: (root.width - 3 * root.columnSpacing) / 4
            name: modelData.name
            icon: modelData.icon || "grid"
            source: modelData.source || ""
            tone: modelData.tone || Theme.toneFor(modelData.name)
            android: !!modelData.android
            running: !!modelData.running
            focused: !!modelData.focused
            typeLabel: root.showType ? (modelData.type || "") : ""
            onClicked: root.activated(modelData.id)
        }
    }
}
