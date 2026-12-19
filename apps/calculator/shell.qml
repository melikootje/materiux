// SPDX-License-Identifier: GPL-3.0-or-later
// Calculator (apps/calculator): the reference app of the first-party set.
// A keypad types an expression into a Field; the parser in Calculator.js
// (never eval) computes it. No services, no store: everything lives in
// the running window. Back (the shell's left-edge gesture or Esc) closes.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Materiux.Theme
import Materiux.Components
import Materiux.App
import "Calculator.js" as Calc

ShellRoot {
    Store {
        id: store
        name: "calculator"
        onValueChanged: {
            if (store.value && Array.isArray(store.value.history)) win.history = store.value.history
        }
    }
    AppWindow {
        id: win
        appTitle: "Calculator"
        actions: [
            { id: "open", icon: "", text: "( )" },
            { id: "history", icon: "clock", text: "" },
            { id: "clear", icon: "trash", text: "" }
        ]

        // The expression being typed (two-way with the field), its result
        // and the last error, one screen of state.
        property alias expr: entry.text
        property string result: ""
        property string error: ""
        property var history: []
        property bool showingHistory: false

        function insert(ch) {
            if (win.expr.length >= 200) return
            win.expr = win.expr + ch
            win.result = ""
            win.error = ""
        }
        function backspace() {
            win.expr = win.expr.slice(0, -1)
            win.result = ""
            win.error = ""
        }
        function equals() {
            if (win.expr === "") return
            const r = Calc.evaluate(win.expr)
            if (r.ok) {
                win.result = Calc.format(r.value)
                win.error = ""
                win.history = Calc.addHistory(win.history, win.expr, win.result, Date.now())
                store.save({ version: 1, history: win.history })
                resultPulse.restart()
            } else {
                win.result = ""
                win.error = r.error
            }
        }
        function clearAll() {
            win.expr = ""
            win.result = ""
            win.error = ""
        }

        onActionClicked: id => {
            if (id === "clear") win.clearAll()
            else if (id === "open") win.insert("()")
            else if (id === "history") win.showingHistory = !win.showingHistory
        }
        onBackRequested: Qt.quit()

        // --- result display ------------------------------------------------
        TypeText {
            id: outLine
            anchors { top: parent.top; topMargin: 24; left: parent.left; leftMargin: 24; right: parent.right }
            // Shrink when a long value or expression will not fit at display.
            role: (win.result !== "" ? win.result : win.expr).length > 8 ? "value" : "display"
            text: win.result !== "" ? win.result : win.expr
            transformOrigin: Item.Center
            SequentialAnimation {
                id: resultPulse
                NumberAnimation { target: outLine; property: "scale"; to: 1.06; duration: Motion.ms(Motion.pop / 2); easing.type: Easing.OutCubic }
                NumberAnimation { target: outLine; property: "scale"; to: 1; duration: Motion.ms(Motion.pop / 2); easing.type: Easing.InOutCubic }
            }
        }
        TypeText {
            id: echoLine
            anchors { top: outLine.bottom; left: parent.left; leftMargin: 26 }
            role: "body"
            text: win.result !== "" ? win.expr : ""
        }
        TypeText {
            id: errLine
            anchors { top: outLine.bottom; left: parent.left; leftMargin: 26 }
            role: "body"
            visible: win.error !== ""
            text: win.error
        }

        // --- the editable expression line -----------------------------------
        Field {
            id: entry
            anchors { top: echoLine.bottom; topMargin: 8; left: parent.left; leftMargin: 24; right: parent.right; rightMargin: 24 }
            placeholder: "Type or press keys…"
            text: ""
            readOnly: true
            onAccepted: win.equals()
        }

        Rectangle {
            id: historyPanel
            anchors { top: parent.top; left: parent.left; right: parent.right; bottom: pad.top; margins: 16 }
            visible: win.showingHistory
            opacity: visible ? 1 : 0
            radius: Radius.l
            color: Theme.surface
            clip: true
            Behavior on opacity { NumberAnimation { duration: Motion.ms(Motion.morph) } }
            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                Item {
                    width: parent.width
                    height: 40
                    TypeText { role: "title"; text: "Calculation history"; anchors.verticalCenter: parent.verticalCenter }
                    SecondaryActionButton {
                        anchors.right: parent.right
                        text: "Clear history"
                        onClicked: {
                            win.history = []
                            store.save({ version: 1, history: [] })
                        }
                    }
                }
                Flickable {
                    width: parent.width
                    height: parent.height - 46
                    contentHeight: historyList.implicitHeight
                    clip: true
                    Column {
                        id: historyList
                        width: parent.width
                        Repeater {
                            model: win.history
                            delegate: ListRow {
                                required property var modelData
                                width: historyList.width
                                icon: "clock"
                                title: modelData.expression
                                subtitle: "= " + modelData.result
                                onClicked: {
                                    win.expr = modelData.expression
                                    win.result = modelData.result
                                    win.showingHistory = false
                                }
                            }
                        }
                        TypeText {
                            visible: win.history.length === 0
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            role: "small"
                            text: "Your calculations will appear here"
                        }
                    }
                }
            }
        }

        // --- keypad ----------------------------------------------------------
        Item {
            id: pad
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 8 }
            property real gap: 8
            property real kw: (win.width - 48 - 3 * gap) / 4
            property real kh: 56
            height: 5 * kh + 4 * gap

            Repeater {
                model: [
                    ["7", "num"], ["8", "num"], ["9", "num"], ["←", "back"],
                    ["4", "num"], ["5", "num"], ["6", "num"], ["÷", "op"],
                    ["1", "num"], ["2", "num"], ["3", "num"], ["×", "op"],
                    [".", "num"], ["0", "num"], ["=", "eq"], ["−", "op"],
                    ["(", "num"], [")", "num"], ["C", "clear"], ["+", "op"]
                ]
                delegate: Rectangle {
                    id: key
                    required property var modelData
                    required property int index
                    readonly property int col: index % 4
                    readonly property int row: Math.floor(index / 4)
                    x: 24 + col * (pad.kw + pad.gap)
                    y: row * (pad.kh + pad.gap)
                    width: pad.kw
                    height: pad.kh
                    radius: keyTap.pressed ? Radius.m : Radius.l
                    color: modelData[1] === "eq" ? Theme.primary
                         : modelData[1] === "clear" ? Theme.accent("pink").fill : Theme.tonal
                    Behavior on radius {
                        NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
                    }
                    TypeText {
                        anchors.centerIn: parent
                        role: "value"
                        horizontalAlignment: Text.AlignHCenter
                        color: key.modelData[1] === "eq" ? Theme.primaryContent
                            : key.modelData[1] === "clear" ? Theme.accent("pink").content : Theme.tonalContent
                        text: key.modelData[0]
                    }
                    TapHandler {
                        id: keyTap
                        onTapped: {
                            if (key.modelData[1] === "eq") win.equals()
                            else if (key.modelData[1] === "clear") win.clearAll()
                            else if (key.modelData[1] === "back") win.backspace()
                            else win.insert(key.modelData[0])
                        }
                    }
                }
            }
        }
    }
}
