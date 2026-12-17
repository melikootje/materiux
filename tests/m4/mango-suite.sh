#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# M4 MangoWM qualification suite (docs/M4_COMPOSITOR_QUALIFICATION.md).
# Run as root on the phone, with the files of tests/m4 in /home/meliko/m4:
#   mango-suite.sh <mango binary> <label> [config, default mango/config.conf]
# The compositor and every client run as the owner's user (meliko) through
# seatd; root only starts and stops the unit and reads /proc. Results go to
# /home/meliko/m4/results-<label>/ (log, captures). Nothing here needs a
# person at the phone, so nothing here tests touch or the panel itself.
set -u
BIN=$1 LABEL=$2
M=/home/meliko/m4 R=/home/meliko/m4/results-$LABEL
CONF=${3:-$M/mango/config.conf}
RUN=/run/user/$(id -u meliko)
rm -rf "$R"; install -d -o meliko -g meliko "$R"
exec > >(tee "$R/suite.log") 2>&1
say() { printf '\n== %s\n' "$*"; }
cma() { awk '/CmaFree/{print $2}' /proc/meminfo; }
errs() { grep -c "Cannot allocate memory" "$R/compositor.log"; }

for u in m4-sway m4-mango m4-catacomb m4-phoc; do systemctl stop $u 2>/dev/null; done
pkill -u meliko -f 'qml|qs -p|swaylock' 2>/dev/null; sleep 2
say "build: $($BIN -v 2>&1)  wlroots: $(ldd $BIN | grep -o 'libwlroots[^ ]*')  scenefx: $(ldd $BIN | grep -o 'libscenefx[^ ]*' || echo none)"
say "CmaFree idle (no compositor): $(cma) kB"
before=$(ls $RUN | grep -E '^wayland-[0-9]+$')
systemd-run --unit=m4-mango --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E LIBSEAT_BACKEND=seatd \
  -p StandardOutput=file:$R/compositor.log -p StandardError=file:$R/compositor.log \
  "$BIN" -c "$CONF" >/dev/null
sleep 6
WD=$(comm -13 <(echo "$before") <(ls $RUN | grep -E '^wayland-[0-9]+$') | head -1)
SOCK=$(ls -t $RUN/mango-*.sock | head -1)
PID=$(systemctl show -p MainPID --value m4-mango)
say "running: pid $PID, display $WD, ipc $(basename $SOCK); config errors: $(cat $RUN/mango/config-errors.log 2>/dev/null | wc -l)"
U=(runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=$WD QT_QPA_PLATFORM=wayland MANGO_INSTANCE_SIGNATURE=$SOCK)
clients() { "${U[@]}" mmsg get all-clients | python3 -I -c 'import json,sys
for c in json.load(sys.stdin)["clients"]: print("   ", c["id"], c["title"], "tags", c["tags"], "focused", c["is_focused"], "visible", c["is_visible"], c["x"], c["y"], c["width"], "x", c["height"])'; }
unlock() { "${U[@]}" M4_UNLOCK_AFTER=2 timeout 8 qs -p $M/lock/shell.qml 2>&1 | grep -ac 'm4-lock unlocking' | sed 's/^/    recovery unlock seen: /'; }

say "renderer"
grep -oE '/usr/lib/libgallium[^ ]*' /proc/$PID/maps | sort -u
ls -l /proc/$PID/fd | grep -oE '/dev/dri/[a-zA-Z0-9]+' | sort | uniq -c
"${U[@]}" wlr-randr | sed -n '1p;/current/p;/Scale/p;/Transform/p'
say "allocation errors: $(errs) at start"; sleep 60; say "allocation errors: $(errs) after 60 s idle"
say "memory: $(grep VmRSS /proc/$PID/status | tr -s ' '), CmaFree $(cma) kB"

say "two windows, monocle"
"${U[@]}" /usr/lib/qt6/bin/qml $M/app.qml >/dev/null 2>&1 & sleep 3
"${U[@]}" /usr/lib/qt6/bin/qml $M/app2.qml >/dev/null 2>&1 & sleep 3
clients
cid() { "${U[@]}" mmsg get all-clients | python3 -I -c "import json,sys; print([c['id'] for c in json.load(sys.stdin)['clients'] if c['title']=='$1'][0])"; }
A=$(cid m4-app) B=$(cid m4-app2)
timeout 40 "${U[@]}" mmsg watch all-clients > $R/watch.log 2>&1 & W=$!
say "activate m4-app (focusid client,$A)"; "${U[@]}" mmsg dispatch focusid client,$A; sleep 0.5; clients
say "move m4-app2 to tag 2 (tagsilent,2 client,$B)"; "${U[@]}" mmsg dispatch tagsilent,2 client,$B; sleep 0.5; clients
say "switch to tag 2 (view,2)"; "${U[@]}" mmsg dispatch view,2; sleep 0.5; clients
say "desktop: empty tag 4 (view,4)"; "${U[@]}" mmsg dispatch view,4; sleep 0.5; clients; "${U[@]}" grim $R/desktop.png
say "layout tile, then monocle, on tag 1"; "${U[@]}" mmsg dispatch view,1; "${U[@]}" mmsg dispatch setlayout,tile; sleep 0.5; clients; "${U[@]}" mmsg dispatch setlayout,monocle
say "back together on tag 1"; "${U[@]}" mmsg dispatch tagsilent,1 client,$B; "${U[@]}" mmsg dispatch view,1; sleep 0.5; clients
say "tags"; "${U[@]}" mmsg get all-tags | head -c 300; echo

say "edge strip"
"${U[@]}" qs -p $M/edge/shell.qml >/dev/null 2>&1 & E=$!; sleep 4
clients; "${U[@]}" mmsg get all-layers; "${U[@]}" grim $R/edge.png; kill $E

say "lock: ownership, takeover, fail closed, recovery (locktest.sh)"
pkill -u meliko -f 'app2?.qml'; sleep 1
runuser -u meliko -- $M/locktest.sh $WD; cp $M/out-$WD/*.png $R/ 2>/dev/null
pkill -u meliko swaylock

say "lock: one-window capture"
"${U[@]}" /usr/lib/qt6/bin/qml $M/app.qml >/dev/null 2>&1 & sleep 3
T=$("${U[@]}" mmsg get all-clients | grep -oE '"foreign_toplevel_id":"[0-9a-f]+"' | head -1 | cut -d'"' -f4)
"${U[@]}" grim -T $T $R/window-unlocked.png; echo "    unlocked: rc=$? $(stat -c %s $R/window-unlocked.png 2>/dev/null) bytes"
"${U[@]}" qs -p $M/lock/shell.qml > $R/lock-cap.log 2>&1 & L=$!; sleep 4; grep -a secure $R/lock-cap.log
"${U[@]}" grim -T $T $R/window-locked.png; echo "    LOCKED:   rc=$? $(stat -c %s $R/window-locked.png 2>/dev/null) bytes"

say "lock: IPC while locked"
rm -f /tmp/m4-ipc-spawn
"${U[@]}" mmsg dispatch spawn,touch /tmp/m4-ipc-spawn; sleep 1; [ -e /tmp/m4-ipc-spawn ] && echo "    spawn ran while locked" || echo "    spawn did not run"
rm -f /tmp/m4-ipc-spawn
"${U[@]}" grim $R/ipc-locked.png; echo "    output while locked after IPC: $(stat -c %s $R/ipc-locked.png) bytes"

say "lock: suspend and resume"
s0=$(cat /sys/power/suspend_stats/success); timeout 60 rtcwake -m freeze -s 15 >/dev/null 2>&1
echo "    suspend success $s0 -> $(cat /sys/power/suspend_stats/success)"
for i in 0 1 2; do "${U[@]}" grim $R/resume$i.png; echo "    after resume $i: $(stat -c %s $R/resume$i.png) bytes"; sleep 0.3; done
kill $L; sleep 1; unlock

say "end: allocation errors $(errs), $(grep VmRSS /proc/$PID/status | tr -s ' ')"
kill $W 2>/dev/null; echo "    watch events: $(wc -l < $R/watch.log) lines"
pkill -u meliko -f 'qml|qs -p'; systemctl stop m4-mango
chown -R meliko:meliko "$R"
