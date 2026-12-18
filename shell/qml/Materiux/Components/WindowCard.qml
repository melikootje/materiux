// SPDX-License-Identifier: GPL-3.0-or-later
// An open window on the desktop (Revision 3.3 §8): a flat block in the
// app's accent with its icon and title, or the compositor's preview image
// when it gives one. No thumbnail frame or sketch inside a card.
import QtQuick
import Materiux.Theme

Block {
    id: root
    property string title: ""
    property string icon: "grid"
    property url preview: ""
    signal activated()

    tone: Theme.toneFor(title)
    radius: Radius.xl
    padding: 14
    implicitHeight: 104
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.onPressAction: root.activated()
    Keys.onReturnPressed: root.activated()

    Image {
        width: parent.width
        height: 44
        visible: root.preview.toString() !== ""
        source: root.preview
        fillMode: Image.PreserveAspectCrop
    }
    Icon { visible: root.preview.toString() === ""; name: root.icon; size: 30; color: root.contentColor }
    Item { width: 1; height: root.preview.toString() === "" ? 18 : 6 }
    TypeText { width: parent.width; role: "title"; text: root.title; color: root.contentColor }

    TapHandler { onTapped: root.activated() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
