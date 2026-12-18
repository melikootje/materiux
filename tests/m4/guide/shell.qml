// SPDX-License-Identifier: GPL-3.0-or-later
// M4 attended test guide: a small card at the top of the screen that walks
// the tester through the eleven checks, offers the few actions a check
// needs (rotate, lock, suspend) and records Pass / Fail / Skip. Test tool
// only, never part of the shell. Results and requests go to stdout:
//   m4-guide result <n> <id> <pass|fail|skip>
//   m4-guide request <suspend|measure>   (attended.sh, as root, acts on these)
// Run by tests/m4/attended.sh; M4 = the folder holding tests/m4 on the phone.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: guide
    readonly property string m4: Quickshell.env("M4") || "/home/meliko/m4"
    // M4_GUIDE_START=<n>: begin at test n (to redo a test after a fix).
    property int step: Math.max(0, (parseInt(Quickshell.env("M4_GUIDE_START")) || 1) - 1)
    property bool open: true
    property var results: []

    readonly property var steps: [
        { id: "scroll", title: "Scrolling",
          text: "On the desktop, tap the first dock button (the grid) to see the apps, and open Scroll test. Scroll the rows up and down, then swipe the coloured strip sideways just above the bottom edge.\nPass: both scroll smoothly and the strip never opens the dock." },
        { id: "edge", title: "Edge activation",
          text: "In the app, put your finger on the very bottom edge and swipe up a little, then let go. The dock opens; tap above it to close.\nPass: it opens every time from the edge, and never from ordinary scrolling." },
        { id: "stages", title: "Dock, deck, desktop",
          text: "Swipe up from the edge and keep going: the chip in the middle shows Dock, then Deck, then Desktop. Let go once at each stage.\nPass: each release opens the stage the chip showed." },
        { id: "cancel", title: "Cancel and reverse",
          text: "Swipe up past Deck, then slide back down to the edge before letting go: nothing opens. Then go up to Desktop, back down to Dock, and let go.\nPass: going back down cancels or steps back." },
        { id: "apps", title: "App switching",
          text: "Open Typing test and Touch test (from the desktop dock's grid button, or the deck's search field). Switch between the apps from the dock and the deck.\nPass: the app you tap comes to the front, full size." },
        { id: "workspaces", title: "Workspace switching",
          text: "Deck, then Workspaces: pick workspace 2 and open an app there. Switch back to workspace 1, then use Return to desktop.\nPass: each workspace shows only its own apps; the overview matches." },
        { id: "keyboard", title: "Keyboards",
          text: "Open Typing test and tap a field: the on-screen keyboard appears; type a few words. If you have a USB or Bluetooth keyboard, try it too.\nPass: the text appears and the field stays visible above the keyboard." },
        { id: "rotation", title: "Rotation and touch",
          text: "Open Touch test, then tap Rotate below. Touch near each corner: a dot must appear right under your finger. Then tap Upright and check again.\nPass: dots land under the finger both ways.",
          actions: ["rotate", "upright"] },
        { id: "lock", title: "Locked isolation",
          text: "Tap Lock now. A plain test lock screen covers everything for 30 s (no PIN: it is not the real lock). While it is up, try the edge swipe, tapping and typing. It unlocks by itself.\nPass: nothing behind it shows or reacts, not even this card.",
          actions: ["lock"] },
        { id: "suspend", title: "Suspend and resume",
          text: "Tap Suspend 15 s. The screen goes off; after about 15 s the phone wakes by itself.\nPass: the picture comes back correctly and touch works straight away.",
          actions: ["suspend"] },
        { id: "android", title: "Android apps",
          text: "Only test this in a session explicitly started with Waydroid; otherwise mark Skip. Open Android from the app list. The Android home screen appears (drawn in software for now, so it is slow). Open Settings, scroll, use Android's back button, then switch away with the edge and come back.\nPass: it opens, takes touch and switches like the other apps." },
        { id: "measure", title: "Last: power measurement",
          text: "Tap Start measuring: this card and the session close, and a plain test window appears. Unplug the USB cable then. For about 25 minutes the phone switches between two compositors by itself; please do not touch it. Plug it back in afterwards.",
          actions: ["measure"] }
    ]

    function record(result) {
        const s = steps[step]
        console.log("m4-guide result", step + 1, s.id, result)
        results = results.concat([result])
        if (step + 1 < steps.length) step++
        else { console.log("m4-guide done"); open = false }
    }
    function act(action) {
        console.log("m4-guide action", action)
        if (action === "rotate" || action === "upright")
            Quickshell.execDetached(["wlr-randr", "--output", "DSI-1", "--transform", action === "rotate" ? "90" : "normal"])
        else if (action === "lock")
            Quickshell.execDetached(["env", "M4_UNLOCK_AFTER=30", "qs", "-p", m4 + "/lock/shell.qml"])
        else
            console.log("m4-guide request", action)
    }
    readonly property var labels: ({ rotate: "Rotate", upright: "Upright", lock: "Lock now",
                                     suspend: "Suspend 15 s", measure: "Start measuring" })

    // Every layer surface is made per screen and remade when a screen
    // (re)appears: after a resume MangoWM tears the output down and
    // creates it again, which closes all layer surfaces.
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "materiux-m4-guide"
            exclusiveZone: 0
            anchors { top: true; left: true; right: true }
            margins { top: 6; left: 8; right: 8 }
            implicitHeight: guide.open ? card.implicitHeight : 34
            color: "transparent"

            Rectangle {
                id: card
                anchors.fill: parent
                implicitHeight: body.implicitHeight + 20
                radius: 16
                color: "#2b2532"
                border.color: "#4a4058"

                Text {
                    visible: !guide.open
                    anchors.centerIn: parent
                    color: "#d1baff"; font.pixelSize: 13
                    text: guide.step < guide.steps.length && guide.results.length < guide.steps.length
                          ? "Test " + (guide.step + 1) + " of " + guide.steps.length + " · tap to show"
                          : "All tests done · thank you"
                }
                MouseArea {
                    visible: !guide.open
                    anchors.fill: parent
                    onClicked: guide.open = true
                }

                Column {
                    id: body
                    visible: guide.open
                    x: 12; y: 10; width: parent.width - 24
                    spacing: 8
                    Row {
                        width: parent.width
                        Text {
                            width: parent.width - 60
                            color: "#d1baff"; font.pixelSize: 12; font.letterSpacing: 1
                            text: "TEST " + (guide.step + 1) + " OF " + guide.steps.length
                        }
                        Text {
                            width: 60; horizontalAlignment: Text.AlignRight
                            color: "#cbc3d4"; font.pixelSize: 12
                            text: "Hide"
                            MouseArea { anchors.fill: parent; anchors.margins: -10; onClicked: guide.open = false }
                        }
                    }
                    Text {
                        width: parent.width
                        color: "#f0e9f7"; font.pixelSize: 18; font.weight: Font.Medium
                        text: guide.steps[guide.step].title
                    }
                    Text {
                        width: parent.width
                        color: "#cbc3d4"; font.pixelSize: 14; wrapMode: Text.Wrap; lineHeight: 1.15
                        text: guide.steps[guide.step].text
                    }
                    Row {
                        spacing: 8
                        visible: (guide.steps[guide.step].actions || []).length > 0
                        Repeater {
                            model: guide.steps[guide.step].actions || []
                            delegate: Rectangle {
                                id: actionButton
                                required property string modelData
                                width: actionLabel.implicitWidth + 28; height: 40; radius: 20
                                color: "#4f378b"
                                Text {
                                    id: actionLabel
                                    anchors.centerIn: parent
                                    color: "#eaddff"; font.pixelSize: 14
                                    text: guide.labels[actionButton.modelData]
                                }
                                MouseArea { anchors.fill: parent; onClicked: guide.act(actionButton.modelData) }
                            }
                        }
                    }
                    Row {
                        spacing: 8
                        Repeater {
                            model: [["pass", "Pass", "#3b6939"], ["fail", "Fail", "#8c1d18"], ["skip", "Skip", "#49454f"]]
                            delegate: Rectangle {
                                id: resultButton
                                required property var modelData
                                width: 88; height: 40; radius: 20
                                color: resultButton.modelData[2]
                                Text {
                                    anchors.centerIn: parent
                                    color: "white"; font.pixelSize: 14
                                    text: resultButton.modelData[1]
                                }
                                MouseArea { anchors.fill: parent; onClicked: guide.record(resultButton.modelData[0]) }
                            }
                        }
                    }
                }
            }
        }
    }
}
