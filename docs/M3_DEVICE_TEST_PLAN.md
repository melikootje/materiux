# M3 device test plan (Pixel 7 Pro, cheetah)

Status: **plan; nothing here has been run.** Every step that writes to the
phone needs the owner's explicit go-ahead at that time, with the recovery
preparation of §2 done and checked first. A general instruction to "continue"
is not that go-ahead.

## 1. What must exist first (not on the phone)

| Item | State |
| --- | --- |
| Kernel package, release config | built in CI, `stage --verify` passes |
| Boot files (initramfs, dtbo, overlays) | built in CI, `stage-boot-files --check` passes |
| Headless root image + MANIFEST, no Omarchy/Hyprland | built in CI (`tools/build-image`) |
| First-boot service (owner account by SSH key, no password in files) | packaged (`materiux-firstboot`) |
| Slot-B boot images (`boot`, `init_boot`, `vendor_boot`, `vendor_kernel_boot`, `dtbo`) | built in CI (run 49950859681) inside the image root by its own `materiux-boot-update` packer, from the installed packages. Checked off the phone: header v4 boot/vendor_boot, `boot` exactly 64 MiB and `init_boot` 8 MiB with AVB footers as `AVB_FOOTERS` says. **Development**: footers signed with AOSP's public test key |
| Installer writing only slot B + userdata, and `/etc/materiux/firstboot.conf` into a local copy of the image | written: `tools/install-phone` (adapted from Omamobile's, MIT; asks no password). Tested only against a stub fastboot and a fixture image (`tests/install-phone`, CI), and `--verify-only` on each CI-built image. **Never run against a phone** |
| Vendor firmware | extracted on the owner's machine from Google's factory image (`tools/extract-vendor-firmware`), never shipped |

## 2. Recovery preparation (before any write)

1. Back up everything on the phone. Installing **erases userdata**.
2. Download Google's factory image for the build on slot A (Settings →
   About phone → Build number), and check its SHA-256 against Google's page.
   This is the way back in every case.
3. Confirm the bootloader can be unlocked (Developer options → OEM unlocking;
   carrier-locked units often cannot). Unlocking erases the phone.
4. Radio partitions (efs, efs_backup, modem_userdata, persist, modem_a/b,
   devinfo): they hold the IMEI and calibration and cannot be downloaded
   from anywhere. `tools/nv-backup` copies them read-only **over USB SSH
   from the booted phone**, so it cannot run before the first install
   (stock Android gives no root access to them). Nothing in the install
   writes them, and the phone's storage guard opens them read-only; the
   backup is the first thing done after the first boot (§3, before any
   other check), and its copies are kept off the phone.
5. Check `fastboot` sees the phone (`fastboot getvar product` → `cheetah`)
   and that both bootloader slots report the same version.

What is never written, by design: slot A, bootloader, radio, persist, EFS,
modem, devinfo, vbmeta. Going back to Android is `fastboot --set-active=a`
(slot A untouched) or, at worst, Google's factory image with the flash tool.

### 2a. Stock Android on slot A (when the phone runs from slot B)

Read on the test phone on 2026-12-17 (`fastboot getvar all`, read-only):
`current-slot:b`, `slot-unbootable:a:yes`, `slot-successful:b:yes`,
`unlocked:yes`, `version-bootloader:cloudripper-17.0-16466937`, no per-slot
bootloader versions. Slot B's partition sizes match the built images
(`boot_b` 0x4000000 and `init_boot_b` 0x800000, as `AVB_FOOTERS` says;
`vendor_boot_b`/`vendor_kernel_boot_b` 0x4000000, `dtbo_b` 0x1000000;
userdata 0x1b7a615000). Stock Android runs from slot B after a system
update, so installing there would overwrite the only working system;
`tools/install-phone` refuses it. The owner puts the same stock build on
both slots first, with Google's full OTA (no bootloader partition is ever
flashed by hand). Each sideload writes the *other* slot and switches to it;
user data is kept.

1. In Android: Settings → About phone → Build number; write it down.
2. Download the newest full OTA for cheetah (same build or newer) from
   Google's OTA page (developers.google.com/android/ota) and check its
   SHA-256 against the page: `shasum -a 256 FILE.zip`.
3. Sideload 1 (writes slot A): `adb reboot recovery`; at "No command" hold
   Power and press Volume Up once; choose "Apply update from ADB";
   `adb sideload FILE.zip`; then "Reboot system now". Let Android reach the
   home screen (that marks the slot successful).
4. Check: `adb reboot bootloader`, then `fastboot getvar current-slot`
   (expect `a`), `fastboot getvar slot-unbootable:a` (`no`),
   `fastboot getvar version-bootloader` (write it down), `fastboot reboot`.
5. Sideload 2 (writes slot B, the same zip), as in 3; reach the home screen.
6. Check as in 4: current slot `b`, the same `version-bootloader` as in 4.
7. `adb reboot bootloader`, `fastboot --set-active=a`, `fastboot reboot`:
   Android must start from slot A. Back in fastboot, `current-slot` is `a`.
8. Install with `--bootloader-slots-match <version from 4 and 6>`.

If a sideload is refused (an older build than the phone's, or the same
build where recovery won't take it), stop and record the message. If the
phone no longer starts Android at any point, Google's Android Flash Tool
(flash.android.com) restores it, erasing data.

## 3. First boot: what to look at, in order

Each line is pass/fail; a failure stops the sequence and is debugged
before going on. Evidence is the serial-free path: the initramfs's USB
rescue shell (dropbear on 172.16.42.1) and, once up, SSH.

| # | Check | How |
| --- | --- | --- |
| 1 | Bootloader loads slot B and the kernel starts | the Materiux splash if the command line carries `splash` (where cheetah's gets it is to be confirmed when building the images); otherwise init's status lines on the screen |
| 2 | Initramfs reaches USB recovery | host sees a USB network device; `ssh root@172.16.42.1` into the rescue shell with the owner's key, which `tools/install-phone` appends to a copy of the slot-B ramdisk (the built initramfs has none) |
| 3 | Storage guard: only slot B images and userdata writable | rescue shell: `cat /etc/omamobile-ufs-rw`, `blockdev --getro` on other partitions |
| 4 | Root mounts, systemd reaches multi-user | rescue log, then SSH to the system |
| 5 | First boot ran | `journalctl -u materiux-firstboot`; owner account exists; keyring initialised; host keys new |
| 6 | Owner logs in by key, sets a password | `ssh <owner>@172.16.42.1`; `sudo passwd <owner>`; then `sudo -v` asks for it |
| 7 | Image manifest: no Omarchy, Hyprland, Aquamarine | `/usr/share/materiux/image/MANIFEST`; `pacman -Qq \| grep -E 'omarchy|hypr|aquamarine'` is empty |
| 8 | Kernel and modules match the package | `uname -r` = MANIFEST kernel; `modprobe` of a listed module works |
| 9 | Wi-Fi with extracted firmware | `nmcli dev wifi list` |
| 10 | Reboot into the system again, and back to Android | `reboot`; then `fastboot --set-active=a` boots stock |

Modem, audio, sensors, GNSS, camera and suspend are not M3 acceptance;
their services may start and report missing firmware. **No test calls to
emergency numbers, ever.**

## 4. After the first boot: kernel fragment

The audit K2/K3 groups are one fragment each in `distribution/kernel/hardening/`.
`tools/build-kernel` merges those `ENABLED` names and stops if any of their
options did not take effect (`tools/kernel-hardening check`). Each group is
enabled on its own, booted and checked with the test written in its file,
then the next group. The kernel release string does not change with the
configuration, so the evidence is the running kernel's `/proc/config.gz`
checked with `tools/kernel-hardening check`, plus the group's own test.

## 5. Results

Recorded here per run: date, image MANIFEST commit, kernel release, each
check's result and its evidence (command output). Nothing is recorded as
passed without that evidence.

### Run 1: 2026-12-17, physical Pixel 7 Pro (cheetah)

Image `materiux-cheetah-ci-50007527047` (MANIFEST commit 582b5aca7eee),
kernel `7.3.0-rc6-omamobile-g00860bdedea4`, installed from macOS with
`tools/install-phone --bootloader-slots-match cloudripper-17.0-16466937`
(owner `meliko`, SSH key from the owner's agent). Before it: stock Android
moved to slot A by one full-OTA sideload (CP4A.261205.008.B2, SHA-256
checked); both slots then reported bootloader `cloudripper-17.0-16466937`.

| Check | Result | Evidence |
| --- | --- | --- |
| Install writes only slot B + userdata | pass | installer log: `boot_b init_boot_b vendor_boot_b vendor_kernel_boot_b dtbo_b userdata` OKAY, `--set-active=b`, reboot; nothing else ran |
| Kernel and initramfs start, USB gadget | pass | host saw USB device "Pixel 7 Pro (M1)" and a CDC NCM link; the phone answered IPv6 link-local ping |
| Root system reaches sshd | pass | banner `SSH-2.0-OpenSSH_10.6` (not the initramfs's dropbear) |
| First boot creates the owner from the answers file | pass | `ssh meliko@…` by key; `id`: uid 1000, groups wheel audio video input; journal "owner account meliko"; `/etc/materiux/` empty afterwards (answers shredded) |
| Hostname, kernel release | pass | `materiux`; `7.3.0-rc6-omamobile-g00860bdedea4` |
| Boot marked successful | **fail** | `omamobile-bootctl: devinfo version 3.19 is not the verified 3.15 layout; refusing to write`. The December 2026 bootloader changed devinfo; the tool refuses rather than guess. Until fixed, slot B's retry count runs down on each boot and the bootloader falls back to slot A (stock Android, data erased). Nothing wrote devinfo |
| systemd state | degraded | also failed: `omamobile-aoc` (no `aoc.bin`: vendor firmware not extracted yet), `omamobile-wifi` (no interface after 30 s), `omamobile-bt-addr@hci0`, `systemd-firstboot` (no console for its prompts; the image should mask it, since materiux-firstboot sets hostname, time zone and locale) |
| Radio-partition backup | not run | `tools/nv-backup` logs in as root, which our sshd refuses; needs a sudo path first |

### Run 1, continued: reinstall with `--root-ssh`, backup, firmware

| Check | Result | Evidence |
| --- | --- | --- |
| Reinstall from slot B (`--reinstall --root-ssh`) | pass | same six writes; root logs in by key, `meliko` recreated |
| Radio-partition backup | pass | `tools/nv-backup`: efs, efs_backup, modem_userdata, persist, modem_a, modem_b, devinfo copied and each verified against the phone (USB chunk reads retried, then matched). Kept off the repository, owner-only |
| Vendor files from the factory image (CP4A.261205.008.B2, SHA-256 checked) | pass | `tools/phone-provision --first-install`: firmware 15, sensor registry 9, gnss 244, modem 1342, fingerprint 149 files pushed and verified; modem NV checksums and board id written. Camera data not extracted (needs python unicorn/pyelftools) |
| AoC DSP | pass (service) | `omamobile-aoc` active after the firmware |
| Wi-Fi | pass (scan) | `wlp1s0` up; NetworkManager lists nearby networks. Not yet connected to one |
| Bluetooth | partial | `hci0` exists; `omamobile-bt-addr@hci0` still fails |
| systemd-firstboot | fixed | masked on the phone and in the image build |

**devinfo 3.19 (December 2026 bootloader).** Slot data at 0x30-0x37 decodes
to what fastboot reports for both slots (retry, active, successful,
unbootable), the same layout as 3.15. Comparing the first 128 bytes before
and after one boot of slot B: 0x34 (slot B retry) 02 -> 01, and also
0x6f 00 -> 01 and 0x70 01 -> 10. 0x6f moved by exactly the opposite of the
retry byte, so it may be a checksum the bootloader keeps. Writes stay
refused until that is known; the next step is to read how Google's boot
control HAL for gs201 (in the factory image's vendor partition) writes
devinfo 3.19. Until then slot B is not marked successful: each boot uses a
try, and after the last the bootloader starts stock Android on slot A;
`fastboot --set-active=b` gives slot B its tries back.

**devinfo 3.19: resolved.** The boot control HAL shipped in the same
factory image (`vendor/bin/hw/android.hardware.boot-service.default-pixel`,
built from AOSP `device/google/gs-common/bootctrl/aidl`) was disassembled:
it accepts any devinfo version >= 3.3 (`cmp` against 0x30003), reads 128
bytes, sets the slot flag and writes the same 128 bytes back
(`open(O_WRONLY|O_DSYNC)`, `WriteFully(…, 0x80)`). No checksum is computed
for devinfo; the binary's `crc32` calls are 92-byte GPT headers. So
0x6f/0x70 are bootloader fields that Android carries through unchanged, and
`omamobile-bootctl` does the same (it refuses to change any byte outside
0x30-0x37). 3.19 was added to its verified versions, with a test that a
3.19 write changes only 0x35 and that 3.20 is still refused.

| Check | Result | Evidence |
| --- | --- | --- |
| Dry run on the phone | pass | plans one byte, `0x35: 04 -> 06` |
| `omamobile-boot-success` with the new bootctl | pass | "slot b marked successful"; `cmp` of full-partition copies before and after: one byte at 0x35; partition and disk back to read-only |
| Bootloader accepts it | pass | after a restart: booted `_b`, slot B retry count still 1 (the boot before had taken it from 2 to 1), successful yes |
| Modem RIL (`omamobile-sitd`) | not tested | fails with "no SIM card detected"; no SIM in the phone |

The new bootctl runs on the phone as a static musl build in
`/usr/local/bin` until the image carries `omamobile-device-cheetah`
pkgrel 2; remove it then. Full-partition copies before and after the write
are kept with the radio backup, off the repository.

**Bluetooth: fixed.** `omamobile-bt-addr` failed with "hci0 never finished
its setup" because BlueZ was not in the image at all: Omamobile got
`bluez`/`bluez-utils` through Omarchy's desktop package list, which the
headless M3 image does not install, and the script's `btmgmt` errors went
to /dev/null. `materiux-device-cheetah` now depends on `bluez` and
`bluez-utils`, the script says when `btmgmt` is missing, the package test
fails if either dependency is dropped, and the image enables
`bluetooth.service` (BLUETOOTH-PLAN: on by default).

| Check | Result | Evidence |
| --- | --- | --- |
| BlueZ on the phone | done by hand | `bluez`/`bluez-utils` 5.88-1 from Arch Linux ARM, installed by pacman from its cache (repository signatures checked); the next image carries them through the dependency |
| Controller address | pass | after `omamobile-bt-addr`, `bluetoothctl show` reports the bootloader's `/chosen/config/bt_addr`, not the 43:89 placeholder |
| Scan | pass | powered; a 10 s scan lists 15 nearby devices. Pairing not tested |
| After a restart | pass | `omamobile-bt-addr@hci0` succeeds from udev, `bluetooth` active, address matches; slot B still successful, retry count 1; no failed units except `omamobile-sitd` (no SIM) |

### Run 1, continued: remaining first-boot checks and hardware sweep

| Check | Result | Evidence |
| --- | --- | --- |
| §3 #3 storage guard | pass | writable partitions: exactly `boot_b init_boot_b vendor_boot_b vendor_kernel_boot_b dtbo_b userdata`; disks sdb, sdc, sdd read-only |
| §3 #7 manifest, no Omarchy | pass | MANIFEST version ci-50007527047, commit 582b5aca7eee; `pacman -Qq` matches for omarchy/hypr/aquamarine: 0 |
| §3 #8 kernel and modules | pass | `uname -r` = MANIFEST kernel = the one directory in /usr/lib/modules; 84 modules loaded |
| §3 #6 owner password | not run | the owner sets it (`sudo passwd meliko`) |
| §3 #10 back to Android | not run | not needed yet; slot A is stock and successful |
| Sound card | pass (mics only) | no card at boot: by design the amplifier driver is blacklisted until a speaker service loads it. `omamobile-audio-mics` (both amplifiers muted) brings up `aoc-snd-card`; amplifier Digital PCM Volume 0 |
| Microphones | pass | UCM HiFi, `arecord` 3 s from EP1 capture: 144000 frames per channel, real signal on both (about -57 dBFS in a quiet room); routing reset afterwards |
| Speakers | not run | `omamobile-speaker-protection` stays off: Omamobile enables it only after the attended C8/C9 listening procedure on the phone. Its firmware digest from this factory image (CP4A.261205.008.B2) equals the verified one (`cheetah 5d457a3d…`, reference phone, CP2A) |
| Haptics | pass (driver) | `cs40l26_vibra` advertises FF_RUMBLE; a 300 ms effect uploaded and played without error. Not confirmed by touch |
| Sensors | pass | proxy finds accel, light, proximity, compass, gyro. Raw accelerometer (`omamobile-usf --type 1`) reads about (-0.36, 0.23, 9.80) m/s²: phone flat face-up, so orientation "undefined" is correct; gyroscope 120.5 Hz, interval sd 0.007 ms, 0 dropped. Light 0 lux and proximity far not exercised |
| Battery, charging | pass (read) | `max170xx_battery` 100 % charging, `max77759-charger` online over USB |
| Display | present | DRM `card2-DSI-1`, backlight `1c2c0000.dsi.0`; headless image, nothing drawn yet (M4) |
| GNSS | not run | Location is off by default (the owner's switch, `omamobile-gnss on`); a fix needs open sky |
| Thermal | pass (read) | CPU clusters, GPU, ISP, TPU 47-50 °C idle while charging |

The image now enables `omamobile-audio-mics` too, so the microphones work
at boot with the speakers muted; enabling speaker protection later takes
over from it (its `ConditionPathExists`).

### Kernel hardening, group k2-lsm (2026-12-17)

CI run 50040927987 built the kernel with `ENABLED: k2-lsm` (its log:
"kernel-hardening: enabled groups in effect: k2-lsm"). Installed on the
phone as `linux-omamobile` 7.3.0rc6.r906.g00860bdedea4-2 (SHA-256 69792a1d…)
with `materiux-device-cheetah` 0.1.63-2, then `omamobile-boot-update write`
(boot_b and vendor_kernel_boot_b written and verified; the other three
already matched). The previous slot B kernel images were copied to the
owner's machine first, checksums equal to the partitions.

| Check | Result | Evidence |
| --- | --- | --- |
| Running config | pass | `tools/kernel-hardening check` on the phone's `/proc/config.gz`: k2-lsm in effect (before: all four options missing) |
| LSMs | pass | `/sys/kernel/security/lsm`: `lockdown,capability,landlock,yama` (before: `capability,landlock`) |
| Lockdown mode | pass | `[none] integrity confidentiality` |
| Yama | pass | `ptrace_scope` 1; as `meliko`, PTRACE_ATTACH to another of its processes: "Operation not permitted"; to its own child: allowed |
| Services as before | pass | aoc, wifi, bluetooth, sensor proxy, audio-mics, modem, boot-success, camera all succeed; sound card present; no failed units at the time of reading |
| Packaged bootctl | pass | `materiux-device-cheetah` 0.1.63-2's `omamobile-bootctl` reads 3.19 as verified; the temporary copy in /usr/local/bin was removed. Slot B still successful |

Preparation for later groups (read-only, same boot): no process had
`/dev/mem` open and no image package refers to it (k3a). The only kernel
debugfs reader in the image is `omamobile-sensors`' `usf_backend.py`, and only
with `OMAMOBILE_PANEL_HZ=drm`, which only the Pixel 8 Pro's package sets: on
the 7 Pro it is unset in the running proxy (its environment read on the
phone), which tells the AoC 60 Hz without debugfs. So nothing in the cheetah
image reads kernel debugfs (k3d).

Suspend baseline before k3c (same k2 kernel): `rtcwake -m freeze -s 15`
returned 0, `suspend_stats` success 1 fail 0, SSH back by itself.
`/sys/power/state` offers `freeze mem disk`.

### Kernel hardening, group k3a-devmem (2026-12-17)

CI run 50047597384 ("enabled groups in effect: k2-lsm k3a-devmem");
`linux-omamobile` …-3 (SHA-256 debeb9a6…) installed, `omamobile-boot-update
write` rewrote boot_b only.

| Check | Result | Evidence |
| --- | --- | --- |
| Running config | pass | `tools/kernel-hardening check` on `/proc/config.gz`: k2-lsm k3a-devmem in effect |
| RAM through /dev/mem | pass (refused) | as root, mmap and read of System RAM + 1 MiB through `/dev/mem`: "Operation not permitted". (Before, `STRICT_DEVMEM` was off; access was not tried then) |
| Services as before | pass | aoc, wifi, bluetooth, bt-addr, sensor proxy, audio-mics, modem, boot-success, camera, usb-rescue succeed; sound card present; no failed units at the time of reading |

Before k3c (integrity lockdown), checked on the phone and in the image's
packages: no runtime device-tree overlays (no configfs `device-tree`), no
kexec binary, no `resume=`, no swap; hibernation is already off in
`sleep.conf.d`; no package calls TIOCSSERIAL.

### Kernel hardening, group k3c-lockdown (2026-12-17)

CI run 50066835753 ("enabled groups in effect: k2-lsm k3a-devmem k3c-lockdown");
`linux-omamobile` …-4 (SHA-256 5e9c5b48…) installed, boot_b rewritten.

| Check | Result | Evidence |
| --- | --- | --- |
| Running config | pass | `tools/kernel-hardening check` on `/proc/config.gz`: all three groups in effect |
| Lockdown | pass | `/sys/kernel/security/lockdown`: `none [integrity] confidentiality`; dmesg "hibernation is restricted" |
| Hibernation refused | pass | `/sys/power/state`: `freeze mem` (before: `freeze mem disk`) |
| No kexec | pass | `kexec_load` syscall: "Function not implemented" |
| Suspend and resume | pass, with one refusal | `rtcwake -m freeze -s 15` two minutes after boot: refused by the modem's PCIe ("sleep refused before the freeze: link up", errno -16), the link cycling while the modem searches without a SIM. Three more tries 3-6 minutes after boot: rc 0 each, `suspend_stats` success 3 fail 1; SSH, Wi-Fi, Bluetooth, sensors and modem services up after each. Whether the k2 kernel refuses at two minutes too was not tried (its baseline ran at eleven minutes) |
| Services as before | pass | aoc, wifi, bluetooth, bt-addr, sensor proxy, audio-mics, modem, boot-success, camera, usb-rescue succeed; sound card present |

**Lockdown blocks the initramfs's display-register writes.** dmesg at 1.1 s:
four "Lockdown: devmem: /dev/mem,kmem,port is restricted". The initramfs
writes DECON0's `TRIG_CON` through `/dev/mem` (`SIMPLEFB_TRIG_CON` in
device/cheetah/device.conf, "stopgap until a real DECON/DSI driver") so
the early splash refreshes, and reads watchdog/DPP registers for
`BRINGUP_PROBE=1`. The screen itself is run by `gs-decon` from the root
system (card1, panel on), so only the initramfs splash is affected; not
yet looked at on the screen. To decide: drop the bring-up probe from the
release descriptor, and either load `gs_decon` in the initramfs or accept
no early splash under lockdown.

**k3c and the display: blocked on the kernel.** Under integrity lockdown a
KMS commit does not reach the panel: a minimal legacy-KMS client
(dumb buffer, SETCRTC on `card1`, connector 39, 1440x3120@120) got
"SETCRTC ok", then `gs-decon` logged "flip not taken in 100 ms (no TE?)" and
"no frame done in 50 ms", with 0 frame-start and 0 frame-done interrupts in
4 s. Cause: on gs201 `gs-decon` never unmasks DECON's hardware trigger
itself; it relies on the initramfs's `/dev/mem` write of `TRIG_CON 0x3061`,
which lockdown now refuses. The driver already has the code
(`gs_decon_start_boot_trigger()`, `.start_hw_trigger`, enabled for zuma and
zumapro); `gs201_decon_data` (linux-omamobile `kernel-2026.11.24`,
`drivers/gpu/drm/google/gs-decon.c`) lacks `.start_hw_trigger = true`. With
it, probe would turn ABL's `0x3070` into `0x3061`, the value the initramfs
writes. So k3c's lockdown must not reach a graphical image (M4) until the
kernel carries that line; headless M3 is unaffected.

### Kernel patch 0001: gs-decon starts gs201's trigger (2026-12-17)

Materiux now carries a patch series on the pinned tag
(`distribution/kernel/patches`). Patch 0001 adds `.start_hw_trigger = true`
to `gs201_decon_data`; cheetah's descriptor drops `SIMPLEFB_TRIG_CON` and
`BRINGUP_PROBE`, so the initramfs no longer touches `/dev/mem`. CI run
50080383166 built `linux-omamobile 7.3.0rc6.r907.gd00e6d820900-5` (sha256
`23f5ca31…`) and `materiux-device-cheetah 0.1.63-3` (`52918484…`); the
patched commit `d00e6d820900` is the one the same `git am` gave locally,
twice. Installed on the phone with k1–k3c's hardening unchanged (integrity
lockdown), slot B written, restarted.

| Check | Result | Evidence |
| --- | --- | --- |
| Kernel and provenance | pass | `uname -r` 7.3.0-rc6-omamobile-gd00e6d820900; `/usr/share/omamobile/linux/SOURCE` names tag `kernel-2026.11.24`, base `00860bdedea4`, and patch 0001 with its SHA-256; the patch file ships beside it |
| Lockdown | pass | `none [integrity] confidentiality`; the four "devmem … is restricted" lines are gone (nothing writes `/dev/mem` any more) |
| Frames without a client | pass | `gs-decon-fs`/`-fd` 1093 each about 20 s after boot; 120 frame starts in 2 s (60 Hz). On the k3c kernel: 0 |
| KMS commit | pass | the legacy-KMS client from the k3c check (`SETCRTC` on `card1`, 1440x3120@120): "SETCRTC ok", 478 frame-start and 478 frame-done interrupts in 4 s (120 Hz), no "flip not taken" |
| Boot splash | not yet seen | the order fits: simpledrm's `fb0` at 2.70 s, `/init` writes the splash into it at 2.71 s, gs-decon starts the trigger at probe (4.23 s) while DPP0 still scans that buffer. Nobody looked at the screen during this boot |
| Services, slot | pass | NetworkManager, sshd, bluetooth, audio-mics active; devinfo slot B active and successful, retry 1. `omamobile-sitd` waits 120 s for a USIM and fails as on every earlier boot (no SIM) |

So the k3c display block is lifted: integrity lockdown and a working
display together. Left for the screen: whether the splash shows from
about 4 s (and, earlier, ABL's logo until then).

### Boot animation: Plymouth on gs-decon, kernel patch 0002 (2026-12-17)

The still splash showed, but the pills did not move. That phone was
installed before the animated theme existed; Plymouth 26.134.222-3 (ALARM,
signature-checked; the phone has no network yet, so fetched on the Mac
into its pacman cache) and `materiux-plymouth-theme 0.1.0-1` (CI
50080383166) were installed and `Theme=materiux` selected (no `-R`).

Still no animation. Plymouth's debug log: it opens `card2` (gs-decon),
"Using controller 0 for connector 39", "Could not initialize heads", then
"no displays available". Cause: Plymouth drops DRM master right after
opening the device, and the kernel probes connectors only for the master;
with gs-decon's fbdev off nothing else probed, so connector 39 stayed
"unknown" with no modes (sysfs `status: unknown`). Opened as master, the
same GETCONNECTOR returned connected with both modes. Kernel patch 0002
probes the connector once before `drm_dev_register()`.

| Check | Result | Evidence |
| --- | --- | --- |
| Kernel | pass | CI 50092172083, `linux-omamobile 7.3.0rc6.r908.g13dd9fca2999-6` (sha256 `5082d280…`), the commit the same `git am` gave locally twice; SOURCE lists patches 0001 and 0002 |
| Connector at boot | pass | sysfs `status: connected` with no client having probed |
| Animation | pass (seen) | the owner watched the restart: the pills animate. Plymouth 3.57–7.35 s; gs-decon up at 4.34 s, so about 3 s of animation |
| After Plymouth quits | screen off | `plymouth quit --retain-splash` cannot keep the frame: Plymouth's framebuffer goes when it exits, the CRTC is disabled, gs-decon parks DECON and switches the panel off (`screen_off=2`): 0 frames in 3 s, connector `disabled`, `bl_power` 4. Before Plymouth the still splash stayed on until something drew |
| Services, slot | pass | NetworkManager, sshd, bluetooth, audio-mics active; slot B active and successful, retry 1 |

### k3d-tiocsti (2026-12-17)

CI 50105554770 built the kernel with `k3d-tiocsti` added (patches 0001 and
0002 unchanged): `linux-omamobile 7.3.0rc6.r908.g13dd9fca2999-6`, sha256
`8ef7a1a9…`. That version also names the patch-0002 build (the package
version was not bumped with the configuration); the repository gets the
K3-d kernel as `-7`. debugfs moved to its own group, `k3e-debugfs`, not
enabled: no shipped code reads it, but the bring-up plans do.

| Check | Result | Evidence |
| --- | --- | --- |
| Configuration | pass | `/proc/config.gz`: `# CONFIG_LEGACY_TIOCSTI is not set`; `dev.tty.legacy_tiocsti` 0 (before: 1) |
| TIOCSTI, unprivileged | pass | uid 1000, own controlling terminal (setsid, TIOCSCTTY, raw pty): refused, EIO. Before, on the patch-0002 kernel: allowed, the byte read back |
| TIOCSTI, root | as intended | allowed (`CAP_SYS_ADMIN`), as before |
| Everything else | pass | lockdown integrity; debugfs present (60 entries); display connector connected; NetworkManager, sshd, bluetooth, audio-mics active; slot B active and successful, retry 1 |

Incremental kernel builds: the build tree is 8458 MiB, more than GitHub's
10 GB cache can hold beside the others, so CI builds clean;
`MATERIUX_KERNEL_KEEP=1` is for a local build host.

### Local kernel builds against CI (2026-12-17)

Commit `1398404`, the same kernel inputs on both sides: CI run
50115644908 and the owner's x86_64 PC (CachyOS, i7-12700) through
`tools/build-kernel-container` (digest-pinned Ubuntu 24.04 at CI's path).
Off the phone; nothing installed from it yet.

| Check | Result |
| --- | --- |
| PC clean build | `BUILD-EXIT 0` after 582 s (CI's kernel job: about 30 min); 1828 modules, 10 DTBs |
| Host leaks into the config | gone: `CONFIG_RUSTC_VERSION=0`, `CONFIG_PAHOLE_VERSION=0` on both; the embedded configs (IKCONFIG) are identical |
| Image, PC against CI | same size (43125248 bytes); 1082 bytes differ (before the fix about 94,662). 1062 of them are the X.509 certificate of the module-signing key, which the build generates at random each time (`CONFIG_MODULE_SIG_KEY="certs/signing_key.pem"`); the other 20 are the GNU build-id, derived from the contents. Banner identical |
| `tools/pack-kernel` on the PC | 9 s; `linux-omamobile 7.3.0rc6.r908.g13dd9fca2999-8`, aarch64; the package's tests pass (makepkg check skipped there) |

So the builds match apart from the per-build signing key. Images become
byte-identical only with one fixed signing key, which is K3-b's key
ceremony (`distribution/kernel/hardening/k3b-modsig.config`); until then
the modules of two builds are signed by different keys and only load
with their own image.

### Root size, GPU firmware and firewall (2026-12-17)

Found while preparing M4: the root file system was the image's own size
(3.1 GiB, 90 % full) on a 110 GiB userdata partition, and Panthor failed
to probe at every boot (`mali_csffw.bin` missing, error -2), so there was
no GPU. Fixed on the phone by hand first, then in the image and
`materiux-base` 0.2.0, built on the owner's PC (pinned x86_64 Arch
container; the package is `any`) and installed from there.

| Check | Result | Evidence |
| --- | --- | --- |
| Root grows online | pass | `resize2fs /dev/sda31` mounted: 819200 → 28812821 blocks, `df /` 109G, 106G free |
| Grow at boot (image: `/etc/fstab` `LABEL=materiux-root / ext4 rw,relatime,x-systemd.growfs 0 0`) | pass, as a no-op | `systemd-growfs-root.service` active after a reboot, exit 0; the growth itself checked on a mounted 64 MiB ext4 loop device: `systemd-growfs` took it to 256 MiB. A fresh install growing from 3.1 GiB is not tested yet |
| GPU firmware (`linux-firmware-other` 20261124-1, signature checked; now in `packages.headless`, and `build-inside` refuses an image without it) | pass | Panthor: "CSF FW using interface v1.5.0", "Initialized panthor 1.9.0"; `/dev/dri/renderD128`; devfreq 151 MHz; present again after a reboot. No rendering tested (M4) |
| Firewall (`materiux-firewall.service`, table `inet materiux`, input and forward drop) | pass | applied by hand first behind a 3-minute rollback timer; SSH over USB (IPv6 link-local) still works; LLMNR (5355, listening on all addresses) refused from the host; after `pacman -U` and a reboot the service starts before the network, only its own table loaded |
| Not covered | — | IPv4 over USB (the host had no 172.16.42.x address); Wi-Fi (no network configured); DHCP replies |

The same reboot showed `omamobile-modem` failed: its guard refused
because an earlier boot (19:08–19:17, before this work) ended with a short
power-key press and no clean modem stop, and its one automatic retry had
gone on the next boot. Not caused by the firewall. My mistake on the way:
`omamobile-modem-start --retry` clears the markers and then starts the
modem itself (the unit is `Type=notify`, the script is its main process),
so it ran under the SSH session, and the profile allows one start per
boot. Stopped with the unit's own stop steps (`modem stop`, `--stopped`)
and rebooted: `omamobile-modem` active at boot, no failed units,
`materiux-firewall` and `systemd-growfs-root` active. The right order is
`--retry` only to clear, inside the unit: `rm` the markers as the
refusal message says, then `systemctl start omamobile-modem`.

### Owner password and Wi-Fi (2026-12-17)

| Check | Result | Evidence |
| --- | --- | --- |
| §3 #6 owner password | **fail, fixed**, then pass | `sudo passwd meliko` asked for a password: sudo takes the last matching line and first boot wrote `%wheel ALL` after the password-free `passwd` line. Reordered on the phone; `materiux-firstboot` 0.1.0-3 writes it in the right order and its test checks the order. The owner then set the password (`passwd -S`: P) |
| sudo lockout | as configured | the earlier failed prompts counted towards `pam_faillock` (3 tries, 10 minutes), so the correct password was refused until `faillock --reset` |
| Wi-Fi (owner, `nmcli --ask`) | pass | 5660 MHz, −68 dBm, 275 Mbit/s; DHCP address and default route (metric 600, ahead of USB's 2000) through the firewall; HTTPS to archlinuxarm.org 200; `pacman -Sy` direct, nothing to upgrade; clock synchronised |
| SSH over Wi-Fi refused | not shown | the host on the same subnet could not reach the phone at all, not even ICMP echo, which the firewall accepts: the network isolates its clients. Needs a network without client isolation |

### Speakers, attended (2026-12-17)

The owner listened at the phone; the procedure is AOC-PLAN's C8a-C8c and
"C9 for every phone with verified firmware" (a fresh install: the stage
line and the first-stream check are the whole check). Firmware from this
phone's factory image (CP4A.261205.008.B2), digest `cheetah 5d457a3d…`, in
the package's verified list. No music was downloaded: a generated 10 s
chord sequence stood in for it.

| Check | Result | Evidence |
| --- | --- | --- |
| C8a read-only | pass | the three protection firmware files; `speaker.cal` 48 bytes in persist; driver already loaded by `omamobile-audio-mics` (both muted) |
| C8b protection by hand, stage c8 (set in `speaker.conf` for this step) | pass | "factory calibration read from persist (read-only): both records valid", "calibration written to both DSPs and read back", Top and Bottom 657/6 through the DSP, each its own tuning (`-top.bin`, `-bottom.bin`), calibration in the DSP matches persist; no amplifier errors |
| C8c 1 kHz, −20 dBFS, 2 s, each speaker alone | pass | owner: "top, then bottom, clean". During each tone both amplifiers: state running, errorno 0, cal 2, coil 25.00 °C on both; peak excursion 0.094 mm top / 0.027 mm bottom on the left tone, bottom up to 0.126 mm on the right tone |
| Stage auto | pass | "stage c9 chosen by the verified firmware list"; Top 817/11, Bottom 817/14 (the list's music-verified cap), boost converter on |
| First-stream check, 10 s chords, −12 dBFS peaks, both speakers | pass | owner: "clean, both speakers". Watchdog: "first-stream check passed … CSPL_ENABLE 1, the model on the calibration from persist, heartbeat moving, coils Top 33.6 C, Bottom 31.0 C"; during playback coils up to 35.7 / 33.1 °C, excursion 0.26 / 0.42 mm, over-temperature, over-excursion and abnormal-mute counts 0; no mute; battery 29 °C |
| Observed, not judged | — | `vmon low` 1 on both amplifiers at c8 (boost off) and at c9 (boost on) |
| At boot | pass | `omamobile-speaker-protection` enabled **on this phone**; after a reboot active at c9 from the list, `omamobile-audio-mics` skipped by its condition, capture devices present, no failed units |

The image still enables only `omamobile-audio-mics`: speaker protection
needs the owner's extracted vendor firmware, and with it enabled but the
firmware missing, the microphones service would be skipped too. Enabling it
is a per-phone step after this check.

### GNSS, indoors only (2026-12-17)

| Check | Result | Evidence |
| --- | --- | --- |
| Location switch | pass | `omamobile-gnss on` enables the NMEA socket, the orbit-prediction timer and the GeoClue agent; `off` removes all three; status back to "location: off, receiver running: no, chip powered: no" |
| Receiver and plumbing, forced, indoors | pass | chip powered, `/run/omamobile-gnss/nmea-tty` and `nmea.sock` present, NMEA flowing within seconds (`$GPGGA`, `$PGLOR` status, power and satellite-config lines); orbit predictions (LTO) downloaded over Wi-Fi, 0 h old |
| Position fix outdoors | **not tested on this phone** | the owner could not take it outside. A 20-minute unattended run was prepared and stopped before it went out. The only fix evidence is Omamobile's, on its reference 7 Pro with its own kernel (GNSS-PLAN G4b, 2026-10-13: first fix within 148.5 s, GPS and Galileo used, HDOP 0.4). That is inherited evidence, not a result for this build |

M3 is therefore not fully closed: an outdoor fix on this phone stays open
and goes in the M11 hardware qualification if it is not done before.
