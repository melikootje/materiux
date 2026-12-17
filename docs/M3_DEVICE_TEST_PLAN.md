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

`distribution/kernel/release-hardening.config` (audit K2/K3) is staged, not
built. Each group is enabled on its own, booted and checked with the test
written next to it, then the next group.

## 5. Results

Recorded here per run: date, image MANIFEST commit, kernel release, each
check's result and its evidence (command output). Nothing is recorded as
passed without that evidence.
