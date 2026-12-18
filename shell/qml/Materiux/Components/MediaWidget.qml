// SPDX-License-Identifier: GPL-3.0-or-later
// Now playing on the desktop (Revision 3.3 §8): a flat sage block with a
// pink scalloped album ornament and a circular play control that morphs to
// a rounded square while playing (Revision 3.3.1: a state morph). Hidden when nothing is playing.
import QtQuick
import Materiux.Theme

Block {
    id: root
    property var media: null            // { title, artist, playing, progress (0-1, optional) }
    signal playPauseRequested()

    visible: media !== null
    tone: "sage"
    radius: Radius.xxl
    padding: 14
    readonly property bool playing: !!(media && media.playing)

    Row {
        width: parent.width
        spacing: 12
        Item {
            width: 60; height: 60
            DecorativeShape { anchors.fill: parent; kind: "cookie9"; color: Theme.accent("pink").fill; spin: root.playing ? 20 : 0 }
            Icon { anchors.centerIn: parent; name: "music"; size: 26; color: Theme.accent("pink").content }
        }
        Column {
            width: parent.width - 60 - 56 - 24
            anchors.verticalCenter: parent.verticalCenter
            TypeText { width: parent.width; role: "title"; text: root.media ? root.media.title : ""; color: root.contentColor }
            TypeText { width: parent.width; role: "label"; font.weight: 400; text: root.media ? root.media.artist : ""; color: root.contentColor }
            Item { width: 1; height: 8; visible: progress.visible }
            Meter {
                id: progress
                visible: !!root.media && root.media.progress !== undefined
                width: parent.width
                value: root.media && root.media.progress !== undefined ? root.media.progress : 0
                fill: root.contentColor
                track: Theme.tone(root.color, Theme.dark ? 0.66 : 0.78, 0.9)
            }
        }
        RoundButton {
            width: 56; height: 56
            anchors.verticalCenter: parent.verticalCenter
            icon: root.playing ? "pause" : "play"
            iconSize: 24
            accent: true
            morphed: root.playing
            label: root.playing ? "Pause" : "Play"
            onClicked: root.playPauseRequested()
        }
    }
}
