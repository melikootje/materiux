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
W=(runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=${WD:-wayland-0})   # WD: another display (Sway)
T="python3 -I /root/m4/touch.py"   # tests/m4/touch.py, copied there
pacman -S --needed --noconfirm wf-recorder >/dev/null || { echo "wf-recorder not installed"; exit 1; }
pkill -u meliko -f TypeTest.qml; sleep 1
# QSG_RENDER_LOOP (environment, optional): basic | threaded, to tell a
# client-side render-thread race from a compositor fault.
"${W[@]}" QT_QPA_PLATFORM=wayland WAYLAND_DEBUG=1 ${QSG_RENDER_LOOP:+QSG_RENDER_LOOP=$QSG_RENDER_LOOP} setsid /usr/lib/qt6/bin/qml $M/shell/session/apps/TypeTest.qml \
  > $OUT/typetest-wayland.log 2>&1 < /dev/null &
sleep 3
# Bring Typing test to the front (the session may be on the desktop tag).
SIG=$(ls -t $RUN/mango-*.sock 2>/dev/null | head -1)
if [ -n "$SIG" ]; then
  MM=(runuser -u meliko -- env MANGO_INSTANCE_SIGNATURE=$SIG mmsg)
  id=$("${MM[@]}" get all-clients | python3 -I -c "import json,sys; print([c['id'] for c in json.load(sys.stdin)['clients'] if c['title']=='Typing test'][0])")
  "${MM[@]}" dispatch focusid client,$id >/dev/null
fi   # Sway: the only window is focused already
sleep 1
# The first tap after touch.py creates its device can be lost: warm it up.
$T tap 1400 3000; sleep 1
"${W[@]}" grim $OUT/before.png
"${W[@]}" wf-recorder -y -o DSI-1 -c libx264 -p preset=ultrafast -p crf=18 -F scale=480:-2 -f $OUT/frames.mkv \
  > $OUT/wf-recorder.log 2>&1 &
REC=$!
sleep 2
date +%s.%N > $OUT/t0
for i in 1 2 3; do
  echo "$(date +%s.%N) show $i" >> $OUT/events
  $T tap 720 450; sleep 2.5          # first field: keyboard opens
  [ $i = 1 ] && "${W[@]}" grim $OUT/shown.png
  echo "$(date +%s.%N) hide $i" >> $OUT/events
  $T tap 720 2000; sleep 2.5         # empty area: editing ends, keyboard closes
done
# $REC is runuser; the recorder is its child and needs the SIGINT to
# finish the file.
pkill -INT -u meliko -x wf-recorder
# wf-recorder only acts on the signal when a new frame arrives; on a still
# screen it waits, so fall back to TERM after 5 s.
for _ in 1 2 3 4 5; do pgrep -u meliko -x wf-recorder >/dev/null || break; sleep 1; done
pkill -TERM -u meliko -x wf-recorder 2>/dev/null; wait $REC 2>/dev/null
pkill -u meliko -f TypeTest.qml
chown -R meliko:meliko $OUT
ls -la $OUT
