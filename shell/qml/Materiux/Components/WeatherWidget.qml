// SPDX-License-Identifier: GPL-3.0-or-later
// Weather on the desktop (Revision 3.3 §8): a flat peach block. Values come
// from a weather service through the caller; with none, the widget is not
// shown (never a made-up forecast).
import QtQuick

Block {
    id: root
    property string temperature: ""     // e.g. "8°"; "" = unknown
    property string condition: ""
    property string icon: "cloud"

    visible: temperature !== ""
    tone: "peach"
    Accessible.role: Accessible.StaticText
    Accessible.name: "Weather: " + temperature + (condition ? ", " + condition : "")

    Icon { name: root.icon; size: 28; color: root.contentColor }
    Item { width: 1; height: 10 }
    TypeText { role: "headline"; text: root.temperature; color: root.contentColor }
    Item { width: 1; height: 2 }
    TypeText { width: parent.width; role: "label"; text: root.condition; color: root.contentColor; visible: text !== "" }
}
