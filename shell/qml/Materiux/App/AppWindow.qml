// SPDX-License-Identifier: GPL-3.0-or-later
// The shared frame of every first-party app: a Quickshell FloatingWindow that
// MangoWM tiles like any other window (verified on the phone). A 64 px top
// bar with the back control, the app title and trailing actions; a body
// area (the default content of this component); an optional bottom
// navigation slot; and 16 px kept free at the bottom for the shell's
// gesture edge. The Back/Esc key (the shell's left-edge gesture sends
// Back) raises backRequested(); apps close or go up a level on it.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Materiux.Theme
import Materiux.Components

FloatingWindow {
    id: win
    default property alias content: bodyItem.children

    // Window title (shown by the compositor) and the bar's own title.
    title: appTitle
    property string appTitle: ""
    // Show the bar's back control; false in a root view with nothing above.
    property bool canGoBack: true
    // Trailing bar actions: [{ id, icon, text }].
    property var actions: []
    signal actionClicked(string id)
    signal backRequested()

    // The window's requested size; the compositor's tile sets the real one.
    implicitWidth: 720
    implicitHeight: 1560
    color: Theme.background

    Item {
        id: bar
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: 64
        RoundButton {
            id: backButton
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            visible: win.canGoBack
            icon: "back"
            label: "Back"
            onClicked: win.backRequested()
        }
        TypeText {
            anchors { left: parent.left; leftMargin: win.canGoBack ? 72 : 16; right: actionsRow.left; verticalCenter: parent.verticalCenter }
            role: "appTitle"
            text: win.appTitle
        }
        Row {
            id: actionsRow
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: Space.gap
            Repeater {
                model: win.actions
                delegate: SecondaryActionButton {
                    required property var modelData
                    icon: modelData.icon || ""
                    text: modelData.text || ""
                    onClicked: win.actionClicked(modelData.id)
                }
            }
        }
    }

    // The optional navigation slot (usually a NavBar); empty means no
    // height. One child, which stretches itself across the width; its
    // implicit height sizes the slot.
    Item {
        id: navArea
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        anchors.bottomMargin: 16           // the shell's gesture edge
        onChildrenChanged: navArea.height = navArea.children.length > 0 ? navArea.children[0].implicitHeight : 0
    }
    property alias navigation: navArea.children

    Item {
        id: bodyItem
        anchors { top: bar.bottom; left: parent.left; right: parent.right; bottom: navArea.top }
    }

    Shortcut {
        // The shell's left-edge gesture sends the Back key; Esc covers a
        // hardware keyboard. Both mean "leave this screen".
        sequences: ["Back", "Esc"]
        onActivated: win.backRequested()
    }
}
