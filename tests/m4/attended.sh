#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# M4 attended test session on the phone, so the tester only touches the
# phone. Run as root, detached (it outlives the SSH connection):
#   systemd-run --unit=m4-attended --collect /home/meliko/m4/attended.sh
# Starts, as meliko: MangoWM wl-only, the Materiux development session
# (shell/session), squeekboard, the Waydroid session and the test guide
# (guide/shell.qml). Then follows the guide's log and does the only two
# things that need root, each a fixed action with no parameters:
#   suspend: one s2idle cycle, woken by the RTC after 15 s, checked as in
#            tests/suspend/cycle.sh (aborted attempts are not counted);
#   measure: stops the session and runs measure.sh (waits for unplug).
# Results: $M/attended/<time>/ (guide.log, suspend.log, the session logs).
#   attended.sh --follow <dir>: only follow an already running session's
#   guide (after this script was updated mid-session).
#   M4_START_WAYDROID=1: include Waydroid for a controlled Android test.
#   It stays off by default after a high-CPU thermal run on 2026-12-18.
set -u
M=/home/meliko/m4; RUN=/run/user/1000
FOLLOW=; [ "${1:-}" = --follow ] && FOLLOW=$2
OUT=${FOLLOW:-$M/attended/$(date +%Y%m%d-%H%M%S)}; mkdir -p $OUT; chown -R meliko:meliko $M/attended
exec > >(tee -a $OUT/attended.log) 2>&1
say() { echo "$(date +%T) $*"; }
U() { local unit=$1; shift
  systemd-run --unit=$unit --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E WAYLAND_DISPLAY=$WD \
    -E QT_QPA_PLATFORM=wayland -E DBUS_SESSION_BUS_ADDRESS=unix:path=$RUN/bus -E MANGO_INSTANCE_SIGNATURE=$SIG \
    -E QML_IMPORT_PATH=$M/shell/qml -E M4=$M -E GTK_THEME=Adwaita:dark -E M4_GUIDE_START=${M4_GUIDE_START:-1} -p StandardOutput=append:$OUT/$unit.log -p StandardError=append:$OUT/$unit.log \
    "$@" >/dev/null; }

if [ -n "$FOLLOW" ]; then
  WD=wayland-0; SIG=$(ls -t $RUN/mango-*.sock | head -1)
  say "following the running session in $OUT"
else
for u in m4-guide m4-shell m4-osk m4-waydroid m4-mango m4-sway; do systemctl stop $u 2>/dev/null; done
systemctl start seatd
if [ "${M4_START_WAYDROID:-0}" = 1 ]; then
  systemctl start waydroid-container
else
  systemctl stop waydroid-container 2>/dev/null
fi
before=$(ls $RUN | grep -E '^wayland-[0-9]+$')
systemd-run --unit=m4-mango --collect --uid=meliko -E XDG_RUNTIME_DIR=$RUN -E LIBSEAT_BACKEND=seatd \
  -p StandardOutput=append:$OUT/m4-mango.log -p StandardError=append:$OUT/m4-mango.log \
  /opt/mangowm-wlonly/bin/mango -c $M/mango/config.conf >/dev/null
sleep 6
WD=$(comm -13 <(echo "$before") <(ls $RUN | grep -E '^wayland-[0-9]+$') | head -1)
SIG=$(ls -t $RUN/mango-*.sock | head -1)
say "mango wl-only on $WD ($SIG)"
U m4-shell qs -p $M/shell/session/shell.qml
# The keyboard in the shell's theme: squeekboard is GTK 3, and the user's
# gtk.css overrides its built-in style (shell/session/osk/gtk.css).
install -d -o meliko -g meliko /home/meliko/.config/gtk-3.0
ln -sfn $M/shell/session/osk/gtk.css /home/meliko/.config/gtk-3.0/gtk.css
chown -h meliko:meliko /home/meliko/.config/gtk-3.0/gtk.css
U m4-osk squeekboard
# Brightness from the quick settings: the video group may write the level.
install -Dm644 $M/shell/session/udev/90-materiux-backlight.rules /etc/udev/rules.d/90-materiux-backlight.rules
udevadm control --reload; udevadm trigger --subsystem-match=backlight --action=add
if [ "${M4_START_WAYDROID:-0}" = 1 ]; then U m4-waydroid waydroid session start; fi
sleep 3
# The M4 test guide is finished; it covered the status area, so it runs
# only when asked for (M4_START_GUIDE=1).
if [ "${M4_START_GUIDE:-0}" = 1 ]; then U m4-guide qs -p $M/guide/shell.qml; fi
say "session and keyboard started (guide ${M4_START_GUIDE:-0}, Waydroid ${M4_START_WAYDROID:-0})"
fi
# Touchscreen (synaptics-tcm on spi0.0): a wake source by default. A phone
# with its display off should wake on the power key, not on a touch.
TOUCH=/sys/bus/spi/devices/spi0.0/power/wakeup

suspend_once() {
  local s0 f0 e0 x0 s1 f1 e1 x1 rc ok
  s0=$(cat /sys/power/suspend_stats/success); f0=$(cat /sys/power/suspend_stats/fail)
  e0=$(journalctl -k -b --no-pager | grep -c 'PM: suspend entry'); x0=$(journalctl -k -b --no-pager | grep -c 'PM: suspend exit')
  local tw; tw=$(cat $TOUCH 2>/dev/null)
  # The panel stays on: switching it off first (wlopm) left gs-decon
  # unable to turn it back on after resume (wlroots: "Failed to disable
  # CRTC", "Basic output test failed"), and MangoWM disabled the output.
  [ -n "$tw" ] && echo disabled > $TOUCH
  sleep 1
  rtcwake -m freeze -s 15 >/dev/null 2>&1; rc=$?
  [ -n "$tw" ] && echo $tw > $TOUCH
  sleep 3
  s1=$(cat /sys/power/suspend_stats/success); f1=$(cat /sys/power/suspend_stats/fail)
  e1=$(journalctl -k -b --no-pager | grep -c 'PM: suspend entry'); x1=$(journalctl -k -b --no-pager | grep -c 'PM: suspend exit')
  ok=no; [ $s1 -eq $((s0+1)) ] && [ $e1 -gt $e0 ] && [ $x1 -gt $x0 ] && ok=yes
  echo "$(date +%T) rtcwake=$rc suspended=$ok success $s0->$s1 fail $f0->$f1 wake_irq=$(cat /sys/power/pm_wakeup_irq 2>/dev/null) brcmf_errors=$(journalctl -k -b --no-pager --since '-1min' | grep -ciE 'brcmf.*(error|fail)')" | tee -a $OUT/suspend.log
}

# Following a running session: only new lines (no replay of old requests).
FROM=+1; [ -n "$FOLLOW" ] && FROM=0
tail -n $FROM -F $OUT/m4-guide.log 2>/dev/null | while read -r line; do
  case "$line" in
    *"m4-guide result"*) echo "$line" | sed 's/.*m4-guide /guide /' >> $OUT/results.txt; say "${line##*m4-guide }" ;;
    *"m4-guide request suspend"*) say "suspend requested"; suspend_once ;;
    *"m4-guide request measure"*)
      say "measurement requested: stopping the session"
      runuser -u meliko -- env XDG_RUNTIME_DIR=$RUN waydroid session stop >/dev/null 2>&1
      for u in m4-guide m4-shell m4-osk m4-waydroid; do systemctl stop $u 2>/dev/null; done
      systemctl stop waydroid-container
      $M/measure.sh $OUT/measure
      say "measurement finished"; break ;;
    *"m4-guide done"*) say "guide finished"; break ;;
  esac
done
say "attended session ends; logs in $OUT"
