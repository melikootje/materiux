#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs on the phone as root. Exercises materiux-compositor-bridged on the session bus.
set -u
B=/home/meliko/m4/bridge/target/release/materiux-compositor-bridged
RUN=/run/user/1000; SIG=$(ls -t $RUN/mango-*.sock | head -1)
U=(runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN DBUS_SESSION_BUS_ADDRESS=unix:path=$RUN/bus WAYLAND_DISPLAY=wayland-0 MANGO_INSTANCE_SIGNATURE=$SIG)
call() { echo "> $*"; "${U[@]}" busctl --user --json=short call org.materiux.Compositor1 /org/materiux/Compositor1 org.materiux.Compositor1 "$@" 2>&1 | cut -c1-400; }
mm() { "${U[@]}" mmsg get all-clients | python3 -I -c "import json,sys; print([(c['id'],c['appid'],c['tags']) for c in json.load(sys.stdin)['clients']])"; }
tags() { "${U[@]}" mmsg get all-tags | python3 -I -c "import json,sys; t=json.load(sys.stdin)['all_tags'][0]['tags']; print('active', [x['index'] for x in t if x['is_active']], 'layout', [x['layout'] for x in t if x['is_active']])"; }

systemctl stop mx-bridge 2>/dev/null
systemd-run --unit=mx-bridge --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E DBUS_SESSION_BUS_ADDRESS=unix:path=$RUN/bus \
  -p StandardOutput=file:/tmp/mx-bridge.log -p StandardError=file:/tmp/mx-bridge.log $B --session --allow-uid 1000 --no-lock-source >/dev/null
sleep 2
"${U[@]}" timeout 40 busctl --user monitor --match "type='signal',interface='org.materiux.Compositor1'" > /tmp/mx-signals.log 2>&1 &
sleep 1
echo "== reads"; call GetCapabilities; call ListWorkspaces; call ListWindows
echo "== start foot"; "${U[@]}" foot -D /home/meliko >/dev/null 2>&1 & sleep 3
mm; call ListWindows
ID=$("${U[@]}" mmsg get all-clients | python3 -I -c "import json,sys; print([c['id'] for c in json.load(sys.stdin)['clients'] if c['appid']=='foot'][0])")
echo "foot id $ID"
echo "== changes"
call Activate s "$ID"
call MoveToWorkspace su "$ID" 2; sleep 0.5; mm
call SwitchWorkspace u 2; sleep 0.5; tags
call SetLayout s split; sleep 0.3; tags
call SetLayout s focused; sleep 0.3; tags
call ShowDesktop; sleep 0.5; tags; call ListWorkspaces
call SwitchWorkspace u 1; sleep 0.5; tags
echo "== refusals"
call SetLayout s float
call SetLayout s "tile"
call SetLayout s $'focused\nquit'
call SwitchWorkspace u 9
call SwitchWorkspace u 0
call Activate s "1,2"
call Activate s "999999"
call Activate s "client,$ID"
echo "== close"; call Close s "$ID"; sleep 1; mm
echo "== caller not allowed"
systemctl stop mx-bridge; sleep 1
systemd-run --unit=mx-bridge --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E DBUS_SESSION_BUS_ADDRESS=unix:path=$RUN/bus \
  -p StandardOutput=append:/tmp/mx-bridge.log -p StandardError=append:/tmp/mx-bridge.log $B --session --allow-uid 1001 --no-lock-source >/dev/null
sleep 2; call ListWindows; call ShowDesktop; tags
systemctl stop mx-bridge
echo "== usage refusals"
$B --session --no-lock-source; echo "rc $?"
$B --session --allow-uid 1000; echo "rc $?"
sleep 1; echo "== signals"; sort /tmp/mx-signals.log | grep -o "Member=[A-Za-z]*" | sort | uniq -c
echo "== log"; cat /tmp/mx-bridge.log
echo bat $(cat /sys/class/power_supply/max170xx_battery/temp)
