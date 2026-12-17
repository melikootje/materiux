# Materiux boot splash — integration overlay

Designed for melikootje/materiux, branch main, with the Pixel 7 Pro's
1440x3120 panel. Uses the supplied reference artwork; only the loading
indicator is replaced with a four-pill indeterminate animation. The artwork
is resized in three vertical regions to preserve the logo proportions.

## Copy into the repository

Extract this archive at the root of your Materiux checkout. It replaces
`distribution/splash/make-splash` and adds assets and a package under the
existing directory layout. Review the diff before committing. Nothing in
this archive flashes or writes phone partitions.

The existing `tools/build-boot-files` calls `make-splash WIDTHxHEIGHT OUT`
and passes the result through `SPLASH_BGRA_GZ`. No changes to the initramfs,
UFS safety code, device descriptor, or boot partition update code are needed.
The native early frame is static, as before; animation begins when the
root filesystem's Plymouth daemon starts. The full image is 1440x3120
BGRA, exactly 17,971,200 decompressed bytes, with a deterministic gzip header.

## Build and enable the animated stage

1. Append `packages/materiux-plymouth-theme` to `distribution/build-list`
   so the normal package build includes the theme. It depends on ALARM's
   `plymouth` package. Build using the normal Materiux builder (from repo root).
2. In your graphical/test image profile, include `materiux-plymouth-theme`.
   If you specifically want animation in the headless image, add it to
   `distribution/image/packages.headless` as an explicit opt-in change.
3. Set `Theme=materiux` in the `[Daemon]` section of the target root's
   `/etc/plymouth/plymouthd.conf` (preserve other settings). On a running
   test system with the package installed, `sudo plymouth-set-default-theme
   materiux` is the equivalent. Do not use `-R`: Materiux's custom initramfs
   isn't managed by the standard mkinitcpio Plymouth hook.
4. Check the target has Plymouth's script plugin and rootfs startup units.
   Verify the unit starts Plymouth in sysinit with `splash` on the kernel
   command line and does not require an already-running initrd daemon.
   If that isn't true, add a rootfs-only, opt-in systemd integration after
   checking the installed vendor units; do not blindly override them.
5. Rebuild through Materiux's normal boot/image pipeline. Keep its stock
   Android recovery path and slot/partition safeguards. Do not flash just
   to preview a theme; qualify the animation in an isolated graphical
   test first. Do not add a boot delay solely to show the full loop.
6. Confirm the daemon quits at the real graphical handoff (including the
   existing device's retained-splash behavior). Remove `splash` for a
   diagnostic boot. Check storage warnings and password prompts still show.

For optional manual preview on a disposable Linux test session, after
installing the theme and selecting it, use the standard Plymouth test flow:
`sudo plymouthd`, `sudo plymouth --show-splash`, then `sudo plymouth --quit`.
Do not run this on a production graphical session or while another daemon
is active. The supplied GIF is only a preview, not required at boot.

## Animation

48 frames, nominal 25 fps (Plymouth refresh callback may run slower),
1.92-second repeat. Each pill smoothly grows and changes colour before
passing emphasis to the next. The indicator is indeterminate: it doesn't
invent a boot completion percentage. Static early splash matches frame 0.
Only a 340x60 overlay changes, rather than decoding full-screen video.

## Rebuild assets

Python + Pillow on a development host only:

```
python3 distribution/splash/render-assets.py
cd packages/materiux-plymouth-theme
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - theme | gzip -n -9 > theme.tar.gz
updpkgsums
```

The normal early-boot build needs only Python's standard library.
The native frame is already generated, and the theme archive is ready for
makepkg. The package does not change the default theme automatically.

## Validation / limits

Generated and checked off-device. Plymouth runtime, framebuffer handoff,
full Materiux package/image builds, and Pixel hardware have not been tested.
The headless profile currently has no Plymouth dependency; adding the
package and selecting the theme are necessary to enable the animation.
The supplied artwork's redistribution licence must be confirmed before a
public release (see ARTWORK-NOTICE). No GitHub files were modified.

## Import integration

The import adds the theme to the package and headless image lists, selects it
inside the image builder and adds wants for the vendor Plymouth start/quit
units. No boot-argument change or phone flashing is performed. Verify the
actual kernel command line contains `splash` and the real-root daemon runs.
The device package release is bumped for the changed initramfs.
