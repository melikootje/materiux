# Recovery

Status: plan, 2026-12-16. Procedures below are derived from Omamobile's
reinstall runbook and ground rules; **none has been run by this project**.
Before any physical install, each step must be rehearsed and this document
updated with what actually happened.

## 1. Principles

1. Stock Android on slot A is the way back. We never write slot A.
2. We write only `boot_b`, `init_boot_b`, `vendor_boot_b`,
   `vendor_kernel_boot_b`, `dtbo_b` and `userdata`.
3. Never flash `bootloader`, `radio`, `modem_*`, `devinfo`, `persist`,
   `efs`, `efs_backup`, `modem_userdata` or calibration partitions.
4. No flashing without the owner's explicit go-ahead, a verified factory
   image on the host, and the backups in §2.
5. Never raise the AVB rollback index (see
   [DEVICE_BOOT_ARCHITECTURE](DEVICE_BOOT_ARCHITECTURE.md) §1).

## 2. Before the first install

| Step | What | Risk |
| --- | --- | --- |
| R1 | Download Google's factory image for cheetah matching (or newer than) build `CP2A.260705.006`; verify its SHA-256 against Google's published value. Store outside the repository. | none |
| R2 | Confirm bootloader unlocked; record `fastboot getvar all` (contains serials: keep private, never commit). | none |
| R3 | After the first boot of our image, copy `persist`, `modem_a`, `modem_b`, `efs`, `efs_backup`, `modem_userdata` and `devinfo` **read-only** to a private directory with `SHA256SUMS`, verified against the device. These contain the IMEI: never commit, post or attach. | none (read-only) |
| R4 | Keep a second phone for emergencies. | – |

## 3. Recovery paths

### 3.1 Our system fails to boot

ABL falls back to slot A after failed boots of an unmarked slot, or the
owner selects it:

```
fastboot --set-active=a
fastboot reboot
```

Stock Android on slot A should start unchanged. Then reinstall slot B.

### 3.2 Bad kernel update

The boot-update hook keeps the previous image set (`previous/`) and can roll
back to it on the phone; or reflash slot B images from a known-good release
in fastboot.

### 3.3 Full return to stock

Flash the verified factory image with Google's `flash-all` procedure
**after** reviewing what it writes. This wipes userdata. It is the last
resort and the only procedure that touches slot A.

### 3.4 Modem / NV damage

Do not improvise. Stop, keep the phone off the network, and restore only
from the R3 backup following a reviewed procedure; record the incident.

## 4. OS-level rollback (planned)

Because only slot B is ours, rolling back *our* system needs a userspace
mechanism. Candidates for M3/M12: btrfs snapshots on `userdata` before each
`pacman -Syu`, or two root subvolumes with the boot-update hook selecting
one. Decision deferred to M3 with measurements.

## 5. Development images

While no compositor is qualified, a development image may carry an
isolated recovery session (e.g. a plain Catacomb or Phosh session) for
diagnostics. It is never shipped in a release image.
