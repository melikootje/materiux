#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# M4 lock security test, run as the session user. $1: wayland display
export XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=$1 QT_QPA_PLATFORM=wayland
D=/home/meliko/m4/out-$1; rm -rf $D; mkdir -p $D; cd $D
shot() { grim $D/$1.png 2>$D/$1.grim.err; echo "shot $1 rc=$? $(stat -c %s $D/$1.png 2>/dev/null)"; }
/usr/lib/qt6/bin/qml /home/meliko/m4/app.qml >$D/app.log 2>&1 & APP=$!; sleep 4; shot 0-unlocked
qs -p /home/meliko/m4/lock/shell.qml >$D/lockA.log 2>&1 & A=$!; sleep 4; echo "A alive: $(kill -0 $A 2>/dev/null && echo yes)"; grep -a "m4-lock" $D/lockA.log; shot 1-locked
timeout 6 swaylock -f -c 000000 >$D/swaylock.log 2>&1; echo "second locker (swaylock) rc=$?"; tail -2 $D/swaylock.log
M4_UNLOCK_AFTER=2 timeout 8 qs -p /home/meliko/m4/lock/shell.qml >$D/lockA2.log 2>&1; echo "second lock+unlock client rc=$?"; grep -a "m4-lock" $D/lockA2.log; shot 2-after-second-client
echo "A alive: $(kill -0 $A 2>/dev/null && echo yes || echo no)"
kill -9 $A; sleep 3; shot 3-after-kill
M4_UNLOCK_AFTER=3 timeout 10 qs -p /home/meliko/m4/lock/shell.qml >$D/lockB.log 2>&1; echo "recovery client rc=$?"; grep -a "m4-lock" $D/lockB.log; sleep 1; shot 4-after-recovery
kill $APP
