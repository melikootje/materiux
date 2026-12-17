// SPDX-License-Identifier: GPL-3.0-or-later
// Window layouts (spec §11). Focused is the default and always offered;
// split and floating appear only when the qualified compositor reports
// them (`available`), never as a QML imitation.
pragma ComponentBehavior: Bound
import QtQuick

Sheet {
    id: root
    property var available: ["focused"]     // from the compositor bridge's capabilities
    property string current: "focused"
    signal chosen(string layout)

    readonly property var all: [["focused", "max", "Focused"], ["split", "layout", "Split"], ["float", "float", "Floating"]]
    readonly property var offered: all.filter(l => l[0] === "focused" || available.indexOf(l[0]) >= 0)

    SheetHeader {
        width: parent.width
        label: "Window management"
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 5 }
    TypeText { role: "sheetTitle"; text: "Choose a layout" }
    Item { width: 1; height: 10 }
    TypeText { width: parent.width; role: "small"; wrapMode: Text.WordWrap; text: "Focused is the default for native and Android apps." }
    Item { width: 1; height: 11 }
    Grid {
        id: grid
        width: parent.width
        columns: 2
        spacing: 7
        Repeater {
            model: root.offered
            delegate: Tile {
                required property var modelData
                width: (grid.width - grid.spacing) / 2
                icon: modelData[1]
                iconSize: 24
                text: modelData[2]
                checkable: true
                active: root.current === modelData[0]
                onClicked: root.chosen(modelData[0])
            }
        }
    }
    Item { width: 1; height: 11 }
    TypeText {
        width: parent.width
        role: "small"
        wrapMode: Text.WordWrap
        text: root.offered.length < root.all.length
              ? "Split and floating appear when the compositor supports them."
              : "Split and floating are optional; new apps still open focused."
    }
}
