# Device boot architecture: Pixel 7 Pro (cheetah)

Status: Milestone 0, 2026-12-16. Describes the boot chain **as Omamobile
implements and documents it** (`device/cheetah/device.conf`,
`docs/RELEASES.md`, `packages/omamobile-boot-update`, `initramfs/init`).
We have not booted it ourselves. Our plan is to keep this chain unchanged
and swap only names, keys and the root filesystem contents.

## 1. Boot chain

```
Google ABL (unlocked bootloader, stock)  ──  slot A: stock Android (untouched)
        │                                    slot B: ours
        ├─ vbmeta_b (stock; chains boot and init_boot → those need AVB footers)
        ├─ boot_b          kernel Image
        ├─ init_boot_b     generic ramdisk header (OS_VERSION 17.0.0, patch level 2026-07)
        ├─ vendor_boot_b   our initramfs + vendor cmdline (page size 0x800)
        ├─ vendor_kernel_boot_b
        └─ dtbo_b          board overlay (board_id 0x30306, rev 0x10000)
                │
                ▼
   initramfs/init  ── storage guard: every UFS partition read-only except
                │    boot_b, init_boot_b, vendor_boot_b, vendor_kernel_boot_b,
                │    dtbo_b, userdata
                ▼
   Arch Linux ARM root filesystem on `userdata` → systemd
```

Key facts from the descriptor:

- DTB `exynos/google/gs201-cheetah.dtb`, shipped once per SoC revision
  (`b0:0x9855001`, `a0:0x9855000`) in `dtb.img`; bring-up overlays applied
  at image build time.
- Kernel arguments go in the DTB `/chosen/bootargs`; ABL ignores the
  vendor_boot cmdline for them.
- AVB footers on `boot` and `init_boot` with rollback index
  `1783209600` / security patch `2026-07-05`, matching the oldest supported
  stock build `CP2A.260705.006`. **Never raise these**: a higher stored
  rollback index would lock older stock images on slot A out.
- Panel 1440×3120; early splash via simplefb after one DECON trigger write.

## 2. What we reuse, adapt or write

| Piece | Source | Plan |
| --- | --- | --- |
| Device descriptor format (`device.conf`, data-only, no shell) | Omamobile | Reuse format; rename keys' consumers; keep values |
| `bin/omamobile images` (mkbootimg-equivalent, AVB footers, dtb.img) | Omamobile | Import into `tools/` of our image builder |
| `initramfs/init` + storage guard | Omamobile | Keep logic; replace Omarchy splash with ours |
| `omamobile-boot-update` pacman hook (writes slot B on kernel update, reads back, refuses wrong slot) | Omamobile | Keep; rename paths |
| Boot-success marker (`omamobile-bootctl.c`, Apache-2.0) | Google, ported by Omamobile | Keep with notice |
| Root filesystem build (`tools/build-rootfs`, `rootfs/build-inside`) | Omamobile | Adapt: drop `[omarchy]`, our package lists, our keyring |
| Profile composition (`devices/` + `ui/` lists) | Idea from Catacomb's arch-pin64-build | Reimplement in our builder |
| Installer (`tools/install-phone`) | Omamobile | Adapt; keep its "slot B and userdata only" rule |

## 3. Invariants (must hold for every image and tool)

1. Only `*_b` boot images and `userdata` are ever written. Never
   `bootloader`, `radio`, `modem_*`, `devinfo`, `persist`, `efs*`, or
   calibration partitions.
2. Slot A stock Android is never modified.
3. AVB rollback index and security patch level are never raised above the
   oldest supported stock build.
4. The initramfs leaves everything except the allowlist read-only.
5. Modem NV partitions are only read, and their checksums are verified
   before the modem starts (Omamobile's `NV_PARTS`).
6. No proprietary blob enters our repositories or images; extraction
   happens on the user's machine from the user's own factory image.

## 4. Open questions for Milestone 3

- Do we need Omamobile's `dtbo` bring-up overlays long-term, or can they be
  folded into the DTS in our kernel branch?
- Rootfs filesystem: Omamobile uses the `userdata` partition directly
  (ext4, grown at first boot). Evaluate f2fs and LUKS (disk encryption is a
  stated goal; it interacts with the initramfs guard and with fingerprint
  unlock).
- A/B for **our** system: only slot B is ours, so OS rollback needs a
  userspace mechanism (btrfs snapshots or a second root on `userdata`),
  not the Android slot scheme. See [RECOVERY](RECOVERY.md).
