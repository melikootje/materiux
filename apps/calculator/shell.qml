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
    AppWindow {
        id: win
        appTitle: "Calculator"
        actions: [
            { id: "open", icon: "", text: "( )" },
            { id: "clear", icon: "trash", text: "Clear" }
        ]

        // The expression being typed (two-way with the field), its result
        // and the last error, one screen of state.
        property alias expr: entry.text
        property string result: ""
        property string error: ""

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
        }
        onBackRequested: Qt.quit()

        // --- result display ------------------------------------------------
        TypeText {
            id: outLine
            anchors { top: parent.top; topMargin: 24; left: parent.left; leftMargin: 24; right: parent.right }
            // Shrink when a long value or expression will not fit at display.
            role: (win.result !== "" ? win.result : win.expr).length > 8 ? "value" : "display"
            text: win.result !== "" ? win.result : win.expr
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
            onAccepted: win.equals()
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
