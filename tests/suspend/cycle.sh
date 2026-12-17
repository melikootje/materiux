#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Repeated s2idle cycles with no graphical session, for the brcmfmac fault
# (docs/M4_COMPOSITOR_QUALIFICATION.md). Run as root on the phone:
#   cycle.sh <cycles> <seconds asleep> <log>
# A cycle counts only if /sys/power/suspend_stats/success went up and the
# kernel logged both "PM: suspend entry" and "PM: suspend exit" for it.
set -u
N=$1 SLEEP=$2 LOG=$3
exec > "$LOG" 2>&1
gw=$(ip -4 route show default dev wlp1s0 | awk '{print $3; exit}')
echo "start $(date -Is) kernel $(uname -r) gateway ${gw:-none}"
pgrep -x 'sway|mango|catacomb|phoc' && echo "WARNING: a compositor is running"
for i in $(seq 1 "$N"); do
  ok0=$(cat /sys/power/suspend_stats/success) f0=$(cat /sys/power/suspend_stats/fail)
  t0=$(date '+%Y-%m-%d %H:%M:%S')
  rtcwake -m freeze -s "$SLEEP" >/dev/null 2>&1; rc=$?
  sleep 2
  ok1=$(cat /sys/power/suspend_stats/success) f1=$(cat /sys/power/suspend_stats/fail)
  k=$(journalctl -k --since "$t0" --no-pager -o cat)
  entry=$(grep -c 'PM: suspend entry' <<<"$k") exit_=$(grep -c 'PM: suspend exit' <<<"$k")
  brcm=$(grep -c 'brcmf.*\(error\|fail\|Failed\)' <<<"$k")
  abort=$(grep -E 'failed to suspend|returns -[0-9]+|early wake' <<<"$k" | head -2 | tr '\n' ' ')
  # network: up to 30 s for NetworkManager to bring Wi-Fi back
  net=down
  for _ in $(seq 1 15); do
    if [ -n "$gw" ] && ping -c1 -W1 -I wlp1s0 "$gw" >/dev/null 2>&1; then net=up; break; fi
    sleep 2
  done
  real=no; [ $((ok1-ok0)) -eq 1 ] && [ "$entry" -ge 1 ] && [ "$exit_" -ge 1 ] && real=yes
  echo "cycle $i: rtcwake=$rc suspended=$real success $ok0->$ok1 fail $f0->$f1 entry=$entry exit=$exit_ brcmf_errors=$brcm wifi=$net ${abort:+abort: $abort}"
  [ "$net" = down ] && { echo "  wifi state: $(nmcli -t -f STATE dev show wlp1s0 2>/dev/null | head -1)"; journalctl -k --since "$t0" --no-pager -o cat | grep brcmf | head -5 | sed 's/^/  /'; }
  sleep 10
done
echo "end $(date -Is)"
