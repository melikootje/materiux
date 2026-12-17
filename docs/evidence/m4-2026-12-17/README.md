# M4 evidence, 2026-12-17 (Pixel 7 Pro, our Mesa 1:26.3.2-1.1)

- `mango-*-suite.log`: full output of `tests/m4/mango-suite.sh` for the
  wl-only build, the 0.19.17 SceneFX control and ALARM's 0.19.15. The
  suspend lines in the control and ALARM logs (and the wl-only rerun kept
  here) record a suspend that did **not** happen: brcmfmac blocked it after
  the Wi-Fi fault described in the qualification document.
- `mango-wlonly-window-capture-while-locked.png`: `grim -T <toplevel>` taken
  by the owner's user while the session was locked (scaled to 720 px).
- `mango-0.19.15-monocle-tab-bar.png` / `-tabs-off.png`: two windows in
  monocle with the default `monocle_tab_mode=1` (tab bar, windows 858 high)
  and with `monocle_tab_mode=0` (891, unchanged).
- `suspend-1.log`, `suspend-2-mango.log`, `suspend-3-boot.log`: `tests/suspend/cycle.sh` runs (no compositor; MangoWM wl-only; fresh boot). `attended-dryrun-suspend.log`: the guide's suspend action in the dry run.
