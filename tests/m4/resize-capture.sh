#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# M4: evidence for the flicker when the on-screen keyboard opens/closes.
# Run as root on the phone while the attended session (MangoWM wl-only,
# squeekboard) is up:  resize-capture.sh <outdir>
# Records every frame the compositor composites (wf-recorder, screencopy,
# damage-driven, so each new frame is a video frame with its timestamp)
# while touch.py opens and closes the keyboard three times in Typing test,
# which runs with WAYLAND_DEBUG=1 (configure, ack_configure, attach with
# buffer sizes, commit). Compare the two by time: a composited frame whose
# window content does not match the client's last committed size points at
# the compositor; a client commit of the wrong size points at the client.
set -u
OUT=$1; M=/home/meliko/m4; RUN=/run/user/1000
mkdir -p $OUT; chown meliko:meliko $OUT
W=(runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=wayland-0)
T="python3 -I /root/m4/touch.py"   # tests/m4/touch.py, copied there
pacman -S --needed --noconfirm wf-recorder >/dev/null || { echo "wf-recorder not installed"; exit 1; }
pkill -u meliko -f TypeTest.qml; sleep 1
"${W[@]}" QT_QPA_PLATFORM=wayland WAYLAND_DEBUG=1 setsid /usr/lib/qt6/bin/qml $M/shell/session/apps/TypeTest.qml \
  > $OUT/typetest-wayland.log 2>&1 < /dev/null &
sleep 3
"${W[@]}" wf-recorder -y -o DSI-1 -c libx264 -p preset=ultrafast -p crf=18 -F scale=480:-2 -f $OUT/frames.mkv \
  > $OUT/wf-recorder.log 2>&1 &
REC=$!
sleep 2
date +%s.%N > $OUT/t0
for i in 1 2 3; do
  echo "$(date +%s.%N) show $i" >> $OUT/events
  $T tap 720 450; sleep 2.5          # first field: keyboard opens
  echo "$(date +%s.%N) hide $i" >> $OUT/events
  $T tap 720 2000; sleep 2.5         # empty area: editing ends, keyboard closes
done
kill -INT $REC; wait $REC 2>/dev/null
pkill -u meliko -f TypeTest.qml
chown -R meliko:meliko $OUT
ls -la $OUT
