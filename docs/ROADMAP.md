# Roadmap

Status as of 2026-12-18. Evidence levels used below: **inspected**
(source read), **built**, **automated tests**, **virtualised**,
**on device**, **qualified**. Evidence levels apply to each item, not an
entire milestone.

Every milestone ships: implementation, tests, acceptance results, known
limitations, recovery/rollback notes and updated docs.

## M0 — Foundation evaluation · *done (inspection level)*

Done (inspected): Omamobile, DanctNIX, Kupfer, Catacomb builder, ALARM,
Catacomb and Phoc protocol surfaces; pins recorded; provenance inventory
v1; the eight initial documents.

ADR-0001 accepted 2026-12-16. Carried into M2: licence scan of imported
paths; kernel branch audit; Mesa patch upstream check.

## M1 — Architecture selection · *in progress*

Done: ADR-0001 accepted; [ADR-0002](adr/0002-packages-repositories-channels.md)
(names, versions, repositories, channels); [SIGNING](SIGNING.md) procedure;
[IMAGE_BUILDER](IMAGE_BUILDER.md) design; verified rootfs fetch (signature
checked locally); builder container, package build script, `materiux-base`,
CI workflow.

Remaining: CI green on GitHub's arm64 runner; key ceremony (owner);
repository hosting choice.

## M2 — Omamobile hardware extraction · *in progress*

[HARDWARE_PORTING_PLAN](HARDWARE_PORTING_PLAN.md): history-preserving
import, coupling fixes C1–C9, rebuild of patched forks against ALARM.
Exit: all hardware packages **built** in CI.

Done: history-preserving import; C1–C5 and C9; 16 packages built in CI run
49916133035, all passing `check-built-packages` (status table in the porting
plan §7), including gnss, the modem chain and speaker-tuning (opt-in) with
bionic helpers built from source with the pinned Android NDK in the CI
`bionic` job (owner accepted Google's NDK terms). Owner-side build for
`materiux-fingerprint` designed and documented
([OWNER_BUILD_FINGERPRINT](OWNER_BUILD_FINGERPRINT.md)), not run yet. Kernel
built in CI from the pinned tag (run 49905024362) and packaged; Mesa
rebased onto ALARM's 26.3.2 (3 of 10 patches left) and built (run
49924945885). Boot files (pinned initramfs packages, our own splash) moved
to M3. Licence scan done (`tools/licence-scan`, in CI; THIRD_PARTY_NOTICES).
Kernel audit, first pass: [KERNEL_AUDIT](KERNEL_AUDIT.md). Open: running
the fingerprint owner build; raising K1 (licence) upstream. Nothing is tested on a device.

## M3 — Independent device bring-up

Barebones image: kernel, rootfs, pacman, systemd, firmware (extracted on the
user's machine), NetworkManager, SSH over USB, diagnostics, installer and
recovery tooling. No Omarchy, Hyprland or Aquamarine anywhere in the image
manifest. Exit: headless acceptance table **on device**.

Progress: **running on a physical Pixel 7 Pro since 2026-12-17** (results
with evidence in [M3_DEVICE_TEST_PLAN](M3_DEVICE_TEST_PLAN.md), Run 1).
- built in CI: release boot files, headless root image (355 packages, none
  from Omarchy, Hyprland, Aquamarine or Omamobile's UI, checked on every
  build), first-boot service, slot-B boot images (development AVB test key);
- installer (`tools/install-phone`, Linux and macOS): installed the CI image
  to slot B on the phone; stock Android stays on slot A;
- on the phone: first boot creates the owner from an SSH key; storage guard,
  manifest and modules checked; slot B marked successful (devinfo 3.19
  support, checked against Google's own boot HAL); radio partitions backed
  up; vendor firmware extracted from Google's factory image on the owner's
  machine; Wi-Fi scans, Bluetooth (real address, scan), AoC, microphones,
  sensors and gyroscope, haptics driver, battery, thermal, s2idle suspend;
- kernel hardening one group at a time (`distribution/kernel/hardening/`):
  K2 (lockdown, Yama) and K3-a (strict `/dev/mem`) booted and checked on the
  phone, then K3-c (integrity lockdown; the display needs kernel patches 0001-0002) and K3-d (no TIOCSTI); K3-e (no debugfs) after device bring-up; K3-b waits for the key ceremony.

Also on the phone (2026-12-17): the root file system grows to fill
userdata at boot, the Mali firmware is in the image (Panthor probes at
boot), and a default-drop firewall (`materiux-firewall`: SSH over USB
only) is in `materiux-base`. The owner set a password and joined Wi-Fi
(after a first-boot sudoers fix).

Speaker protection passed the attended check on the phone (2026-12-17)
and runs at boot there.

GNSS: switch and receiver work indoors; an outdoor fix on this phone is
not tested (Omamobile's reference phone fixed; carried to M11 if not
done earlier).

State: the headless acceptance table is done on the phone except two
items, carried forward rather than claimed: the outdoor GNSS fix (above)
and the signed `[materiux]` repository (the owner's key ceremony; until
then development installs use an explicit one-transaction override, as
the image builder does). Also open: a fresh install to confirm the root
grows from the image's size. M4 starts on that basis.

## M4 — Compositor qualification

Phoc first, then Catacomb ([SHELL_UX_SPEC](SHELL_UX_SPEC.md) §19), test
sessions on the M3 image. Gates (pass/fail, before scoring): rendering,
touch, `ext-session-lock-v1` lock, Waydroid basic apps, edge-gesture input
arbitration (no application scroll ever reaches shell navigation, §8; no
side-edge touch reaches the shell, §7a). Then the weighted score (hardware 25, Quickshell/Wayland 20,
Waydroid 20, stability 15, animation 10, power 10). Known gaps going in:
Phoc lacks session-lock; Catacomb lacks toplevel management. ADR-0002.

Progress (2026-12-18, [M4_COMPOSITOR_QUALIFICATION](M4_COMPOSITOR_QUALIFICATION.md)):
our patched Mesa drives the GPU (GLES 3.1, Vulkan 1.4). Phoc fails the
session-lock gate. Catacomb, Sway and MangoWM have been tested on the
phone; MangoWM's wlroots-only build is the provisional development
compositor, not a production selection. The Quickshell 0.3.2 session,
squeekboard and Waydroid run under it. The shell's dock, deck, launcher,
edge gestures and output off/on recovery have been checked on the phone.
`qt6-base` 6.12.1-2.2 (keyboard resize and text-input-v3 fixes) and
`quickshell` 0.3.2-1.1 (rebuilt against Qt 6.12.1) are installed on the
phone as pacman packages. In the restarted attended session the keyboard
opened and closed three times with one shrink and one grow each, and the
shell started without the Qt 6.12.0 warning. Shell checks: 46 passing.

Done (2026-12-18, results in the M4 qualification document):
- `qt6-base` 6.12.1-2.2 built on the PC (SHA-256 `4a0fe3c7…`) and
  installed with the staged `quickshell` 0.3.2-1.1 (`f1f72e48…`) in one
  `pacman -U`, using a temporary private `pacman.conf`; the copy was
  deleted and `/etc/pacman.conf` still requires signatures. The signed
  ALARM packages stay in the phone's cache for rollback.
- Attended session restarted with Waydroid off: keyboard open/close three
  times without a missed activation or flash; no Qt 6.12.0 warning; dock,
  deck, launcher, left-edge back and output off/on recovery rechecked.

Next for M4:
1. `gs-decon: swiotlb buffer is full`: use persistent kernel-journal
   counts (`dmesg` rolls over). Output off/on adds about 10 errors (10
   with and without direct scanout, 11 on the new packages); a keyboard
   capture window added 39, inconclusive against idle errors. Investigate
   the display path (which buffers gs-decon imports) without enlarging the
   swiotlb pool just for SceneFX.

Still open for M4: panel-off suspend/resume fails at gs-decon (`Failed to
disable CRTC 37`); Waydroid uses software rendering until a vendor image
with the Mali-G710 Mesa patch is qualified; compositor comparison needs
another full measurement run. Do not select a production compositor until
the remaining gates are met.

Waydroid's software-rendered test session caused high CPU load and phone
heat on 2026-12-18 (measurements in the M4 qualification document). It is
off by default in the attended launcher; enable it only for a controlled
Android check and investigate the repeated Android Settings processes
before using it for sustained testing.

## M5 — Shell foundation

Quickshell session, compositor-bridge service and adapter, design tokens,
app launching, D-Bus service skeletons. The shell's design target is the
Gesture-first Hybrid Desktop UX specification
([SHELL_UX_SPEC](SHELL_UX_SPEC.md), revision 3) and its interactive
prototype (`design/prototype/`, translated per
[SHELL_PROTOTYPE_REFERENCE](SHELL_PROTOTYPE_REFERENCE.md)); M5 starts its Phase A
(desktop dashboard, floating dock, unified launcher, focused launching,
minimal status area).

Progress (2026-12-18): the Quickshell development session runs on the
phone with the dock, deck, overview, launcher and edge gestures. Design
tokens and a capability-aware `WindowManager` interface exist. Its
MangoWM adapter uses `mmsg` directly for M4 testing and now clears stale
window/workspace state when an IPC watcher exits. The launcher offers
test apps and Waydroid; real app discovery, the privileged compositor
broker, D-Bus service skeletons and the full production status area remain
open. The adapter change passed QML lint and 45 shell tests on the Linux
PC. On the phone, terminating the `mmsg watch all-clients` process caused
the adapter to start a new watcher within three seconds while the shell
and MangoWM stayed active; this checks reconnection, not a full state
reconciliation test.

A status-data adapter now reads the clock and UPower's display battery,
leaving battery unknown when no device is present. It passed QML lint and
the 45 shell tests on the PC. A short runtime check on the phone showed
the clock and a 100% UPower battery reading.

The M4 development shell now displays that time and battery data in a
minimal top status layer. A phone capture confirmed both values sit at
opposite edges, leaving the central camera cutout clear. The M4 guide
overlays the area while it is open; it was restored after the capture
([evidence](evidence/m5-2026-12-18-status.png)). The current shell passes
QML lint and 46 tests; the new test checks that unavailable system
controls do not respond to taps.
Wi-Fi is now real data: `StatusData.wifiConnected` reads Quickshell's
`Networking` devices (NetworkManager backend; NetworkManager manages
`wlp1s0` on the phone) and is true only while a Wi-Fi device reports
connected. A probe showed the device model empty for the first second
and filled from the second on, so the icon appears about a second after
the shell starts rather than being assumed. On the phone the icon showed
while connected, disappeared after `nmcli device disconnect wlp1s0` and
came back on reconnect ([connected](evidence/m5-2026-12-18-wifi-connected.png),
[disconnected](evidence/m5-2026-12-18-wifi-disconnected.png); the guide
was paused for the captures and restarted). Signal strength is not shown
yet. Cellular stays hidden: there is no modem data source (omamobile-sitd
reports no SIM). The status area is now interactive (SHELL_UX_SPEC §7d,
owner request): workspace dots on the desktop as in the prototype, and
the connectivity and battery button opens the quick settings. A drag
down from the status area pulls a top shade: notifications first,
further the quick settings. The shell is the session's notification
server (Quickshell `NotificationServer`). The quick settings use real
sources only: Wi-Fi switch (NetworkManager), Bluetooth (BlueZ), volume
(PipeWire), brightness (sysfs backlight, writable by the video group
through `shell/session/udev/90-materiux-backlight.rules`), media
(MPRIS), appearance (session only, not saved yet) and battery. On the
phone ([evidence](evidence/m5-2026-12-18-shade/)):
- both stages open by pulling, and the status button opens the quick
  settings;
- two notifications sent over D-Bus were listed newest first, and one
  was dismissed;
- the brightness slider set the backlight to 896 and 1792 of 3584 (and
  back), and the Bluetooth tile switched the adapter off and on;
- a swipe up and a tap outside closed the shade.
The owner saw the workspace dots cover the camera hole inside the
39 px status area, so they moved to the desktop surface, centred just
below it, and the desktop widgets moved down by their height
([evidence](evidence/m5-2026-12-18-shade/5-dots-below-camera.png)).
Applications drew under the status area (the owner saw it in Foot): the
bar now reserves its 39 px as a layer-shell exclusive zone, and Foot
opened at y 39
([evidence](evidence/m5-2026-12-18-shade/6-app-below-bar.png)).
Apps started from the launcher ran in the shell's systemd unit, so a
shell restart closed them (it closed the owner's Foot). Each launch now
runs in its own transient scope under the user's systemd manager
(`app-materiux-<id>-<stamp>.scope`); on the phone a Foot opened from the
launcher survived two shell restarts. Over an application the status
bar is now a solid surface in the sheets' tone; over the desktop it
stays see-through ([evidence](evidence/m5-2026-12-18-desktop/solid-bar-over-app.png)).

Desktop widgets (spec §3, prototype): below the calendar, the two-column
system pair, memory in use and CPU load (read from `/proc` every 3 s,
only while the desktop is on screen); now playing (MPRIS, only while a
player exists); and recent notifications from the shell's server. The
widgets scroll above the dock when they need more room. Weather, the
spec's first column, stays out until there is a weather service. On the
phone memory read 1.9 GB of 12 GB and CPU 1 % of 8 cores, matching
`free` ([evidence](evidence/m5-2026-12-18-desktop/widgets.png)). QML
lint 67 files, 67 tests. Next: the active-windows cards and the
desktop search of the prototype, then first-party apps (Calculator;
Phone and Messages against the modem service, for when a SIM is in).
QML lint 65 files, 61 tests. Not tested on the phone: the Wi-Fi switch,
volume and media (no player running).

The M4 test guide is retired from the session: it covered the status
area, and its tests are done. `attended.sh` starts it only with
`M4_START_GUIDE=1`.

An earlier native app discovery probe on the phone logged that
Quickshell 0.3.2-1 found desktop files, but
`DesktopEntries.applications.values` remained empty after 25 seconds.
That proposed launcher integration was removed from the attended session.

A fresh phone probe on the same installed version then returned eight
native entries after three seconds (including Foot and Ardour); the initial
read was empty while the asynchronous scan ran. The earlier 25-second
zero result is not yet explained. The development launcher now binds to
the changing `values` property and calls `DesktopEntry.execute()` for
native selections. The updated QML passed qmllint on the phone and the
remote PC shell check (61 files, 46 tests); it was deployed to the
attended session, which reloaded successfully with Waydroid off. A
separate phone runtime probe of the same reactive binding advanced from
zero to seven native entries (Waydroid excluded).

After the package upgrade (Quickshell 0.3.2-1.1), the attended launcher
listed the seven native entries next to the test apps (CMake, two Qt V4L2
utilities, Ardour, Foot, Foot Server, Foot Client), and tapping Foot
opened a `foot` window under MangoWM as the session user, with the
on-screen keyboard.

The mapping now lives in `Materiux.Services.DesktopApps` (pure functions,
unit tested): entries marked `NoDisplay` are left out, each entry's icon
is resolved through the icon theme (`Quickshell.iconPath(name, true)`,
the glyph when the theme has none), and native apps start in the entry's
own working directory or else the user's home instead of the shell's
`/`. On the phone the launcher showed the themed icons (CMake, Foot,
Ardour, the Qt V4L2 tools), and Foot opened from it with its shell in
`~`. Entries are now sorted by name, case folded (QML's JavaScript
ignores `localeCompare` options), so the order no longer follows the
directory scan. QML lint 63 files, 54 tests. Still open for discovery:
hiding entries that are not meant for a phone launcher (Foot Server,
CMake; none of the installed entries mark this themselves, so it needs a
policy rather than a hard-coded list), entries with `Terminal=true` (none
visible on the phone today; not run in a terminal yet), and Android apps
as a separate integration. A Qt V4L2 tool opened from
the launcher exited without a window; not investigated.

First-party apps now live in `apps/`, one directory per app, each a Quickshell
program started from its own `.desktop` entry (`qs -p apps/<name>/shell.qml`)
with its icon beside it. They share one frame, the module `Materiux.App`
(`shell/qml/Materiux/App/`): `AppWindow` is a FloatingWindow that MangoWM
tiles, with a 64 px top bar (back control, app title, trailing actions), a
body area that is the component's own default content, an optional bottom
navigation slot and 16 px kept free for the shell's gesture edge; Back or
Esc raises `backRequested()`, which is what the shell's left-edge gesture
sends. `NavBar` (pill indicator stops), `ListRow`, `Field`, `Avatar`, `Fab`,
`EmptyState` and `Store` (app-name validation, atomic writes) finish the
vocabulary an app needs, and `Icon.qml` resolves app names through
`Components/AppIcons.js`.

Calculator (`apps/calculator/`) is the reference app: the frame, a 5x4
keypad (`7 8 9 <-` / `4 5 6 /` / `1 2 3 x` / `. 0 = -` / `( ) C +`) whose
operators are shown as the unicode signs and normalised by the parser, a
display and an echo field. `Calculator.js` is a pure recursive-descent
expression evaluator; nothing is evaluated with `eval`.

Unit tested on the PC (`tools/shell-check`, which now lints and tests `apps/`
too): 77 QML files with zero warnings, 67 shell tests, and 10 Calculator
tests - precedence, parentheses, unary signs, the keypad's unicode operators,
decimal formatting, ten malformed inputs refused, and the 200-character
guard.

Runtime tested on the phone: the window opened under MangoWM twice with no
QML errors in the journal, and the bar, keypad and field render
([window](evidence/m5-2026-12-19-apps/1-calculator-window.png)); five taps
reached the keypad and put `44-3` in the display, so taps hit keys and the
expression echo works ([taps](evidence/m5-2026-12-19-apps/2-calculator-taps.png));
the desktop entry and its icon appear in the launcher
([desktop](evidence/m5-2026-12-19-apps/3-desktop-entry.png)). The entry
now carries a leading `#` SPDX line, as upstream oma-mobile entries do,
so the launcher display is to be re-checked with that line present.
Not yet
verified on screen: a finished calculation, because the tap grid was still
being calibrated (key rows are 224 px apart at touch resolution, so the
first probes landed one row high). Not tested: `C` and the backspace key
on screen, the Back key closing an app, and the frame's `NavBar`, `ListRow`,
`Field` and `Store` on a live app screen.

Follow-up check (2026-12-19): the owner confirms the Calculator works on
the phone. The expression field is now read-only so tapping the display
does not request the general text keyboard; keypad input remains the
normal entry path. Calculation history is persisted locally, newest first,
up to 100 entries; the History header action opens a panel where a prior
expression can be restored or the history cleared. History ordering and
the limit are unit tested. The phone launch showed the display-only field
and no keyboard at startup. Tapping the display and confirming it stays
hidden remains an attended check. The same round found an existing local
`~/.local/share/materiux/notes.json` file by metadata only; its contents
were not read or changed.

Notes home rows now render the title in their own explicit title line and
show a preview below it. A phone screenshot confirmed a saved title is
visible; blank titles say “Untitled note.” The list/editor crossfade and
pressed-row tonal animation use the shared motion tokens. Editing and
persistence still need an attended check against the existing notes,
without resetting the store.

An isolated phone check on 2026-12-19 exercised the shared `Store` with a
temporary home: it wrote a note, changed its body, and a fresh Quickshell
process read back the second value. The temporary data was removed and the
owner's notes file was not used. This confirms the storage path and reload;
it does not verify editing through the Notes screen. The shared store now
queues the latest save until its asynchronous directory creation succeeds.
On the phone, two saves issued immediately at startup to an isolated home
produced the latest value, which a fresh process reloaded; the temporary
data was removed. Notes now flushes a pending edit on its Back control,
uses blocking atomic writes for its small local store, and displays a
message if creating the directory or writing fails. A phone probe using
an isolated unwritable home confirmed that directory failure emits the
error signal; the app's visual error message and closing through the
compositor still need attended checks. The change is deployed for newly
opened apps. The Calculator display tap, history persistence through the UI,
and the two-app Back gesture also remain open for attended checks.

Calculator result feedback uses a short token-based scale pulse, and the
history panel fades in and out. Updated app QML passed phone qmllint;
the remote shell check passed with 79 files linted, 67 shell tests, 13
Calculator tests and 3 Notes tests. No sound effects were added.

Phone follow-up (2026-12-19): with a virtual touchscreen and an isolated
temporary home, Calculator's keypad entered `12+7` and displayed `19`;
its stored history survived restarting the app. A tap on the expression
field left Squeekboard's `Visible` property false. The history initially
showed only its icon: the shared `ListRow` calculated a zero text width.
Its width calculation was corrected, deployed, and the reopened history
then displayed both `12+7` and `= 19`. Using the same isolated home, Notes
created a note, accepted a title and body, and showed both after the app
was stopped and restarted. The temporary data was removed; the owner's
notes and calculation history were not changed. The virtual touch run
does not replace checking physical gesture feel. The row fix passed the
remote shell check (79 QML files, 67 shell tests, 16 app tests).

This recorded platform facts worth keeping: Quickshell 0.3.2's `FileView`
has no `watchFile` (it has `atomicWrites`), Qt's `Timer` has no `onRun`
and `SystemClock` no tick signal, `TapHandler` uses `onTapped` and
`onLongPressed` with `longPressThreshold`, and `Shortcut` fires
`onActivated`; PipeWire's `pactl` 17 has no master-volume command, so
volume is the sink object, read and written as `wpctl get-volume <id>` and
`wpctl set-volume <id> 1.0`. A capture swipe crossed the quick settings'
Volume slider and took that node to 50 %; it was read back and restored
to 1.00 that way. The phone's battery temperature reached 40.0 C during
these captures, which is the stop limit, so the on-screen result check is
left for a later session. Next: finish that Calculator check, then Clock,
Notes, Contacts, Calendar, Files, Gallery, Music, Recorder, Settings,
Phone and Messages, the last two honest about there being no SIM.
The device-side state of the 2026-12-19 app round - what was deployed to
the phone outside git, what was changed and restored, and where work
stopped - is in [HANDOFF_2026-12-19](HANDOFF_2026-12-19.md). I checked
its commit list against `git log`, its implementation claims against the
files, and its phone state against SSH. The report's build and test counts
match the recorded remote check; calculator interaction was correctly
left open after the 40 °C stop threshold. Current phone temperature reads
37.0 °C. Its resume steps remain open.

Left-edge Back was updated to dismiss Squeekboard first through its
`sm.puri.OSK0.SetVisible(false)` session-bus method. When the keyboard is
not visible, it follows recent focused-window history; with no previous
window it shows the desktop. Right-edge Forward still sends
`XF86Forward`. The updated session QML passes phone-side qmllint. A full
shell/app test run passed immediately before this change (67 shell tests,
10 Calculator tests); the new Back flow still needs the automated check
and an attended phone test with two apps and the keyboard. Deployment
reloaded the session while MangoWM stayed active and Waydroid remained
off; a later status check found the transient shell unit inactive, so the
gesture itself has not yet been observed on the phone.

After the owner reported that Back bounced between the first and second
app, the development shell now suppresses recording the focus transition
caused by its own Back request. The pending target expires if activation
does not arrive. QML lint and the existing shell/app checks passed; the
first deployment copied the file but did not restart or reload the shell,
so the old behavior was still running. On 2026-12-19 the shell was restarted
and desktop entry was changed to clear stale focus history. A phone check
using virtual touch from a clean workspace opened Scroll test followed by
Touch test: the first left swipe focused Scroll test and the second switched
to the desktop tag 9. Both test apps were stopped afterward. Physical swipe
feel and the owner's actual Notes/Calculator sequence remain to check.

Notes is now the next first-party app in `apps/notes/`. It uses the shared
`Materiux.App` frame, stores plain text in the user's local Materiux data
directory with atomic writes, and has an honest empty state. There is no
sync or encryption claim. Its model tests cover sort/update, deletion and
preview behavior. The full remote shell check passes with 79 QML files,
67 shell tests, 10 Calculator tests and 3 Notes tests. On 2026-12-19 the
app and desktop entry were deployed to the phone; Quickshell loaded the
Notes view successfully and showed the expected missing-file read for a
fresh local store. It was stopped after a brief smoke check; editing and
persistence still need an attended test.

Settings now has a first phone-and-desktop category screen in
`apps/settings/`: network, connected devices, display, sound, power,
appearance, notifications, privacy and security, apps, storage,
accessibility, input and language, location, accounts, date and time,
and system. Wi-Fi and Bluetooth radio switches, brightness, volume and
battery use existing service adapters. The phone displayed the category
screen after deployment; the individual settings and controls have not
yet been exercised on the phone. The remaining categories explicitly say
their settings are being integrated: this is a foundation, not a
complete Settings application. Remote checks: 80 QML files, 67 shell
tests and 16 app tests.

Settings network integration (2026-12-19): the Wi-Fi page scans while
open, lists available networks and can request connections to saved or
open networks. The Bluetooth page lists paired devices and can request a
connection or disconnection. On the phone, virtual taps opened both
pages without QML warnings; the Wi-Fi page showed the currently connected
network. The connection and disconnection actions were not exercised.
New protected Wi-Fi credentials, connection failure feedback, Bluetooth
pairing, and the remaining system integrations are open.

Settings now offers a user-started, 30-second Bluetooth discovery session
and displays nearby unpaired devices without offering unsupported pairing.
On the phone, a virtual tap started discovery (`Discovering: yes`) and
leaving the page stopped it (`Discovering: no`). Storage and date/time
pages also read root filesystem capacity and systemd time-zone and sync
status, respectively. On the phone, Storage showed 106.5 GB free of
116.1 GB and Date and time showed Europe/Amsterdam and synchronized time,
consistent with `df` and `timedatectl`. The Apps page lists launchable
desktop entries and System displays `/etc/os-release` and the running
kernel; both rendered on the phone without QML warnings. App permissions,
uninstall, time changes and system updates are still open. Opening a
category now resets its scroll position.
The remote shell check passed (80 QML files, 67 shell tests, 16 app tests).

Settings Apps now reads the current XDG HTTP/HTTPS handlers and offers
installed desktop entries that declare the `WebBrowser` category as the
default browser. Choosing one updates both web-link MIME handlers with
`xdg-mime`, then rereads the persisted associations and reports command
failure. This is a user-session integration and does not install a browser.
It has not yet been linted or checked on the phone; the next Settings
follow-up is to validate this against an installed phone browser, then add
other defaults only where installed apps declare the corresponding role.

Sound settings now lists PipeWire audio inputs and outputs, marks the
current devices and lets the user request a preferred input or output.
On the phone, the page showed the speaker loudness output as current and
reported no available input; `wpctl status` also showed no source at
that time. No device switching or microphone capture was tested; the
missing source needs investigation separately. The remote shell check
passed (80 QML files, 67 shell tests, 16 app tests).

Microphone follow-up (2026-12-19): ALSA reported no sound card, not merely
an empty Settings list. The microphone-only service had skipped its start
because the speaker-protection unit was enabled; the protection unit itself
was inactive and had no start timestamp in this boot. The reason it was not
started has not been established. Starting the already-enabled protection
unit brought up the AoC card; it reported factory calibration read back,
both amplifiers protected, and its watchdog active. ALSA then listed capture
devices and PipeWire exposed a built-in microphone and speaker. No microphone
recording, speaker playback, first-stream protection check or reboot was
performed. PipeWire changed its current default output from the loudness
filter to the newly available built-in speaker; routing and the first-stream
watchdog result remain to qualify. Do not mark the missing-input issue
fully resolved until capture and boot-time startup are checked.

Settings must grow to cover a complete mobile and desktop environment:
Wi-Fi networks, Ethernet, mobile and SIM state, hotspot, VPN and DNS;
Bluetooth pairing, USB and external devices; display scaling, rotation,
sleep and external monitors; audio devices and feedback; power policy and
charging; shared persistent appearance and accessibility preferences;
notifications, app permissions, location, lock and authentication; apps,
defaults and storage; language, keyboard, mouse and touchpad; accounts,
time, updates, backup and recovery. Implement each against a real service
and record its device checks. Finish the open physical Back gesture and
Notes interaction checks; then investigate a phone-focused browser by
comparing available Linux/Wayland builds. Phone, SMS, contacts, calendar
and files need their own service integration; Phone and SMS must report
the absent SIM honestly.

The first M5 compositor-bridge D-Bus contract is drafted in
`services/compositor-bridge/`. It mirrors the current `WindowManager`
operations and defines snapshot-based change notices and unsupported
operation errors.

The first broker increment is implemented: `materiux-compositor-bridged`
(Rust, zbus 5, tokio; `services/compositor-bridge/`). It speaks Mango's
IPC line protocol itself, keeps snapshots from the `watch` streams, and
checks every call's UID through the bus daemon. Window IDs, workspaces
and layouts are validated and mapped to fixed dispatch lines (`focused`
→ monocle, `split` → tile, `float` refused as not supported). Changes are
refused while logind's LockedHint is set, and when it cannot be read.
Unit tested (9 tests, clippy clean on the PC); built on the phone
(rustc 1.100.1, 1 min 39 s at `-j 4`) and runtime tested there on the
session bus (`tests/m5/bridge-test.sh`,
[output](evidence/m5-2026-12-18-bridge/phone-run.txt)):
- all three reads matched Mango's own state;
- Activate, MoveToWorkspace, SwitchWorkspace, SetLayout (split and
  focused), ShowDesktop and Close each took effect;
- every invalid argument was refused (unknown and raw Mango layouts, a
  newline in a name, workspaces 0 and 9, `1,2`, `client,7`, an unknown
  ID), and so was a caller whose UID is not allowed, reads included;
- the change signals arrived.

Not tested: the lock refusal (the phone's development session has no
logind graphical session, so the bridge runs with an explicit
`--no-lock-source`), and recovery across a compositor restart.

**Not a security boundary yet.** Mango's socket is open to every process
of the session user and checks no peer credentials, so the broker adds
no protection until the compositor answers IPC only from the broker's
UID and the broker runs as its own UID on the system bus with a bus
policy. Next: a Quickshell adapter behind `WindowManager` so the shell
can use the bridge instead of `mmsg`, then the compositor-side
restriction.

## M6 — Material 3 Expressive design system

Colour (audited Material colour implementation), shapes, motion, type,
accessibility variants, component showcase + tests.

Started 2026-12-17: `shell/` holds dark and light tokens, edge-gesture
logic and core components. The dark-first Revision 3.3.1 shell now runs
on the phone in the M4 test session and passes `tools/shell-check` (45
tests). Its design rules remain in [SHELL_UX_SPEC](SHELL_UX_SPEC.md): one
geometry per component family, no index/name/colour-based shapes, glass,
shadows, gradients or SceneFX. This is a development shell, not M6 exit.

## M7 — Complete mobile experience

SHELL_UX_SPEC Phases B–D: progressive bottom-edge gestures with touch
ownership and scrolling isolation, the compact contextual dock and the
Gesture Deck, direct app switching, universal search, system controls,
real workspaces and their overview; plus notifications, lock screen and
the settings app. Done when the spec's §21 acceptance criteria hold on the
phone.

## M8 — Waydroid integration

Unified app discovery, per-app windows, notifications, clipboard,
permissions, management UI. Navigation
([SHELL_UX_SPEC](SHELL_UX_SPEC.md) §7a–§7b, Revisions 3.1–3.2), in order:
Waydroid multi-window mode first (Omamobile `WAYDROID-PLAN.md` §6.1, an
untested proposal; on the Pixel only the container has been qualified,
W4); native Android Back, else `KEY_BACK` to the focused Waydroid window
only (focus and leak checks, §7b), else accessible Back controls;
predictive Back only if verified; both geometries maximised (host window
and Android task: the freeform default-size issue recorded on the OnePlus
7T Pro) once at launch, Android's IME insets kept, controlled
reconfiguration only for rotation, external displays and requested
layouts; no SystemUI change or custom system image for the first version,
and no new gestures before the model is qualified. Tested independently: Android Back, horizontal app
scrolling, keyboard swiping, immersive games, edge-to-edge apps, Materiux
gestures.

## M9 — Native applications and system services

Telephony/SMS/contacts/camera/etc. selection; Flatpak + portals.

## M10 — Desktop convergence

SHELL_UX_SPEC Phase E and §18 (Mobile, Hybrid and Desktop profiles: split,
floating and companion layouts where the compositor supports them),
landscape/tablet layouts, keyboard and mouse, external display **only after
the Pixel 7 Pro's USB-C display capability is verified**.

## M11 — Hardware, security and performance qualification

Accessibility, security review, battery, thermal, cellular, suspend.
Emergency calling qualification by an approved procedure (never live
emergency test calls).

Device checks still needing the owner: an unplugged battery measurement,
an outdoor GNSS fix and confirmation of whether a SIM is inserted before
investigating `omamobile-sitd` reporting no SIM. Panel-off resume and
Waydroid GPU support are engineering work carried from M4.

## M12 — Independent release

Signed images and repos, update + rollback, recovery images, governance
documents, known limitations.

The signed repository needs the owner's signing-key ceremony (also an M1
open item); development installs use only a one-transaction local-file
signature override until that is complete.

## Not claimed

No milestone above implies primary-phone suitability. Omamobile itself
reports that emergency calls do not work on cheetah today.
