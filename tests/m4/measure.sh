#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# M4 comparative measurement, MangoWM wl-only against Sway, unplugged.
# Run as root on the phone (systemd-run), files of tests/m4 in /home/meliko/m4:
#   measure.sh <results dir>
# Waits until the phone runs on battery, then for rounds A B A B:
#   settle 60 s, idle 180 s (one static window), active 120 s (anim.qml),
#   20 app switches; then waits for the charger before it exits.
# Same brightness, refresh (120 Hz), Wi-Fi (connected, idle) and apps for
# both. Power is the battery's own current_now x voltage_now (fuel gauge
# averaging, not a shunt): a relative comparison, not an absolute figure.
set -u
OUT=$1; M=/home/meliko/m4; RUN=/run/user/$(id -u meliko)
mkdir -p "$OUT"; exec > >(tee "$OUT/measure.log") 2>&1
BAT=$(for p in /sys/class/power_supply/*; do [ "$(cat $p/type 2>/dev/null)" = Battery ] && echo $p && break; done)
BL=$(ls -d /sys/class/backlight/* | head -1)
say() { echo "$(date +%T) $*"; }
power_uw() { echo $(( $(cat $BAT/current_now) * $(cat $BAT/voltage_now) / 1000000 )); }
# GPU busy ns, summed over every DRM client of Panthor (DRM fdinfo)
gpu_ns() { cat /proc/[0-9]*/fdinfo/* 2>/dev/null | awk '/^drm-driver:/{p=($2=="panthor")} p&&/^drm-engine-/{s+=$2} END{printf "%.0f\n", s}'; }
discharging() { [ "$(cat $BAT/status)" = Discharging ]; }

say "battery $BAT, backlight $BL"
say "waiting for the phone to run on battery (unplug the USB cable)"
until discharging; do sleep 5; done
say "on battery: $(cat $BAT/capacity)%"
# MEASURE_QUICK=1: about 12 min instead of 27 (settle 30 s, idle 60 s,
# active 60 s, 10 switches); noisier, reported as a quick run.
if [ "${MEASURE_QUICK:-0}" = 1 ]; then SETTLE=30 IDLE=60 ACTIVE=60 SWITCHES=10; say "quick run"
else SETTLE=60 IDLE=180 ACTIVE=120 SWITCHES=20; fi
# Panthor reports engine time in DRM fdinfo only with profiling on.
PROF=$(ls /sys/bus/platform/drivers/panthor/*/profiling 2>/dev/null | head -1)
[ -n "$PROF" ] && { PROF0=$(cat $PROF); echo 1 > $PROF; }
BL0=$(cat $BL/brightness); echo $(( $(cat $BL/max_brightness) / 2 )) > $BL/brightness
say "brightness $(cat $BL/brightness)/$(cat $BL/max_brightness) (was $BL0); wifi $(nmcli -t -f GENERAL.STATE dev show wlp1s0 | head -1)"

start() { # name
  for u in m4-mango m4-sway; do systemctl stop $u 2>/dev/null; done; sleep 2
  before=$(ls $RUN | grep -E '^wayland-[0-9]+$')
  if [ $1 = mango ]; then
    systemd-run --unit=m4-mango --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E LIBSEAT_BACKEND=seatd -p StandardOutput=null \
      /opt/mangowm-wlonly/bin/mango -c $M/mango/config.conf >/dev/null
  else
    systemd-run --unit=m4-sway --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E LIBSEAT_BACKEND=seatd -p StandardOutput=null \
      sway -c $M/sway/config >/dev/null
  fi
  sleep 6
  WD=$(comm -13 <(echo "$before") <(ls $RUN | grep -E '^wayland-[0-9]+$') | head -1)
  # QT_FORCE_STDERR_LOGGING: without a terminal Qt logs to the journal,
  # and the per-client logs below would stay empty.
  U=(runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=$WD QT_QPA_PLATFORM=wayland QT_FORCE_STDERR_LOGGING=1
     MANGO_INSTANCE_SIGNATURE=$(ls -t $RUN/mango-*.sock 2>/dev/null | head -1) SWAYSOCK=$(ls -t $RUN/sway-ipc.*.sock 2>/dev/null | head -1))
  CPID=$(systemctl show -p MainPID --value m4-$1)
}
sample() { # label seconds -> mean power (uW), gpu busy %, n
  local n=0 sum=0 g0 g1
  g0=$(gpu_ns)
  for _ in $(seq 1 $2); do sum=$(( sum + $(power_uw) )); n=$((n+1)); sleep 1; done
  g1=$(gpu_ns)
  echo "$1 power_mW $(( sum / n / 1000 )) gpu_busy_pct $(awk -v a=$g0 -v b=$g1 -v s=$2 'BEGIN{printf "%.2f", (b-a)/(s*1e9)*100}') samples $n"
}
round() { # name
  start $1; say "== $1 round $2 (pid $CPID, display $WD)"
  "${U[@]}" /usr/lib/qt6/bin/qml $M/app.qml >/dev/null 2>&1 & sleep $SETTLE
  echo "$1 $2 $(sample idle $IDLE) rss_kB $(awk '/VmRSS/{print $2}' /proc/$CPID/status)"
  pkill -u meliko -f app.qml; sleep 2
  "${U[@]}" /usr/lib/qt6/bin/qml $M/anim.qml -- $((ACTIVE + 5)) > $OUT/anim-$1-$2.log 2>&1 & A=$!
  sleep 3; echo "$1 $2 $(sample active $ACTIVE) rss_kB $(awk '/VmRSS/{print $2}' /proc/$CPID/status)"
  wait $A; echo "$1 $2 $(grep -a 'm4-anim frames' $OUT/anim-$1-$2.log | sed 's/.*m4-anim //')"
  "${U[@]}" /usr/lib/qt6/bin/qml $M/switch.qml -- m4-switch-a > $OUT/sw-$1-$2-a.log 2>&1 &
  sleep 2
  "${U[@]}" /usr/lib/qt6/bin/qml $M/switch.qml -- m4-switch-b > $OUT/sw-$1-$2-b.log 2>&1 &
  sleep 3; : > $OUT/sw-$1-$2-cmd.log
  # Window ids are looked up once, before timing: the clock covers the one
  # IPC command for both compositors (runuser + mmsg / swaymsg + activation).
  if [ $1 = mango ]; then
    ids=$("${U[@]}" mmsg get all-clients | python3 -I -c "import json,sys; d={c['title']:c['id'] for c in json.load(sys.stdin)['clients']}; print(d['m4-switch-a'], d['m4-switch-b'])")
    ida=${ids% *}; idb=${ids#* }
  fi
  for i in $(seq 1 $SWITCHES); do
    t=m4-switch-a; id=$ida; [ $((i % 2)) = 0 ] && { t=m4-switch-b; id=$idb; }
    echo "$t $(date +%s%3N)" >> $OUT/sw-$1-$2-cmd.log
    if [ $1 = mango ]; then
      "${U[@]}" mmsg dispatch focusid client,$id >/dev/null
    else
      "${U[@]}" swaymsg "[title=\"^$t\$\"] focus" >/dev/null
    fi
    sleep 1.5
  done
  echo "$1 $2 switch_ms $(python3 -I - $OUT/sw-$1-$2-cmd.log $OUT/sw-$1-$2-a.log $OUT/sw-$1-$2-b.log <<'PY'
import sys, re, statistics
cmds = [l.split() for l in open(sys.argv[1])]
act = []
for f in sys.argv[2:]:
    for l in open(f, errors="ignore"):
        m = re.search(r"m4-switch active (\S+) (\d+)", l)
        if m: act.append((m.group(1), int(m.group(2))))
lat = []
for t, c in cmds:
    c = int(c); later = [a for n, a in act if n == t and a >= c]
    if later: lat.append(min(later) - c)
print(f"n {len(lat)}/{len(cmds)} median {statistics.median(lat) if lat else 'na'} max {max(lat) if lat else 'na'}")
PY
)"
  pkill -u meliko -f 'switch.qml'; sleep 1
}
for r in 1 2; do round mango $r; round sway $r; done
for u in m4-mango m4-sway; do systemctl stop $u 2>/dev/null; done
echo $BL0 > $BL/brightness
[ -n "$PROF" ] && echo $PROF0 > $PROF
say "done at $(cat $BAT/capacity)%; plug the phone back in"
# Tell the tester on screen; the measurement compositors are stopped, so
# show it on a plain MangoWM with one window.
before=$(ls $RUN | grep -E '^wayland-[0-9]+$')
systemd-run --unit=m4-mango --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E LIBSEAT_BACKEND=seatd -p StandardOutput=null \
  /opt/mangowm-wlonly/bin/mango -c $M/mango/config.conf >/dev/null; sleep 6
WD=$(comm -13 <(echo "$before") <(ls $RUN | grep -E '^wayland-[0-9]+$') | head -1)
runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=$WD QT_QPA_PLATFORM=wayland /usr/lib/qt6/bin/qml $M/done.qml >/dev/null 2>&1 &
until ! discharging; do sleep 5; done
say "charging again"
pkill -u meliko -f done.qml; systemctl stop m4-mango
