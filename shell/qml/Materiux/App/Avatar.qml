// SPDX-License-Identifier: GPL-3.0-or-later
// A person's or thing's avatar: a flat circle in a stable accent family
// (Theme.toneFor(name)) carrying the first letter. Used by Contacts,
// Messages and Phone lists; the same name always gets the same tone.
import QtQuick
import Materiux.Theme
import Materiux.Components

Rectangle {
    id: root
    property string name: ""
    property real diameter: 44

    implicitWidth: root.diameter
    implicitHeight: root.diameter
    radius: width / 2
    Accessible.ignored: true

    TypeText {
        id: letter
        anchors.centerIn: parent
        role: "title"
        muted: false
        // The name's own colour: fill and content come from its tone.
        color: Theme.accent(Theme.toneFor(root.name)).content
        text: root.name.length > 0 ? root.name.charAt(0).toUpperCase() : ""
    }
}
