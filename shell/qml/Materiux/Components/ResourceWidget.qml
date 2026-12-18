// SPDX-License-Identifier: GPL-3.0-or-later
// A system resource on the desktop (Revision 3.3 §8): a flat periwinkle
// block with the value in display type and a flat meter. Hidden when the
// caller has no reading.
import QtQuick
import Materiux.Theme

Block {
    id: root
    property string value: ""           // e.g. "3.2 GB"; "" = unknown
    property real fraction: -1          // 0 to 1; -1 hides the meter
    property string label: ""
    property string icon: "cpu"

    visible: value !== ""
    tone: "periwinkle"
    Accessible.role: Accessible.StaticText
    Accessible.name: label + ": " + value

    Icon { name: root.icon; size: 28; color: root.contentColor }
    Item { width: 1; height: 10 }
    TypeText { role: "headline"; text: root.value; color: root.contentColor }
    Item { width: 1; height: 8; visible: meter.visible }
    Meter {
        id: meter
        visible: root.fraction >= 0
        width: parent.width
        value: root.fraction
        fill: root.contentColor
        track: Theme.tone(root.color, Theme.dark ? 0.68 : 0.8, 0.9)
    }
    Item { width: 1; height: 8 }
    TypeText { width: parent.width; role: "label"; text: root.label; color: root.contentColor }
}
