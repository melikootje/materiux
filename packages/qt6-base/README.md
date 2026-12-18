# qt6-base (Materiux build)

Arch Linux's `qt6-base` 6.12.1-2 packaging (0BSD), built for aarch64 with
one Materiux patch. Qt itself is LGPL-3.0-only / GPL-3.0-only; the patch is
offered under the same terms as the files it changes.

Other differences from Arch's package:
- `-DFEATURE_sql_ibase=OFF`: ALARM's package has no Firebird driver, because
  ALARM's libfbclient 2.5 lacks `blr_bool`, which Qt 6.12's driver needs.
- `libfbclient` is removed from the dependencies to match.

## 0001: fix resize glitches with fractional scaling

**Symptom.** When the on-screen keyboard opens or closes, the app window is
resized. For a frame or two it was drawn squashed, shifted down by the
height difference (210 logical px), or with its top cut off and the desktop
showing below it. The same happens on MangoWM and on Sway.

The phone runs at scale 3.5, so Qt uses `wp_fractional_scale_v1` with
`wp_viewporter`. Buffers are 1439x3119 for a 411x891 window, and the
viewport destination gives the logical size. There were two causes, both in
the Wayland client's EGL path. Evidence (client Wayland logs, screen
recordings) is in `docs/evidence/m4-2026-12-18-flicker/`.

**1. Destination ahead of its buffer (the squashed frames).**
`QWaylandWindow::updateViewport()` set the new destination on the main
thread as soon as a configure was applied. The render thread could then
commit a frame of the old size under it:

```
18.974  -> wp_viewport.set_destination(411, 681)     main thread
19.018  -> attach(wl_buffer#40); commit               #40 is 1439x3119
```

The compositor correctly scaled the 3119-pixel-high buffer into 681
logical pixels.

Fix: an EGL window marks itself with a QObject dynamic property
(`_q_waylandViewportFromRenderThread`), and `updateViewport()` then leaves
the destination alone. `ensureSize()` caches the logical size next to the
buffer size, under the same lock. Right before `eglSwapBuffers`, the render
thread queries the size of the buffer about to be committed
(`eglQuerySurface`) and sets the destination that belongs to that size. The
destination is double-buffered state, so it reaches the compositor in the
same commit as its buffer.

**2. Resize one frame late (the shifted and cut-off frames).**
`QWaylandGLContext::makeCurrent()` called `eglMakeCurrent` first and only
then `wl_egl_window_resize`. Mesa takes the frame's back buffer in
`eglMakeCurrent`, so the resize applied one frame late. That frame was
drawn at the new size (Qt Quick had the new window size) into a buffer of
the old size. Because GL draws from the bottom left, the content ended up
offset by the height difference. Measured with temporary logging:

```
makeCurrent: target 1439x3119, EGL surface 1750x1750
swap:        EGL surface 1750x1750, GL viewport 1439x3119
```

Fix: `makeCurrent` also resizes the EGL window before `eglMakeCurrent`
(`resizeBeforeMakeCurrent`). The resize after it stays, because Qt's
comment there notes that Nvidia needs the surface to be current. On Mesa
the second call changes nothing.

**Result on the phone** (MangoWM, keyboard opened and closed three times):

| Run | Buffer/viewport mismatches | Glitch frames in the recording |
| --- | --- | --- |
| Before (unpatched Qt) | 5-7 per run | squashed, shifted and missing frames each time |
| Fix 1 only | 0 | shifted and missing frames remained |
| Fixes 1 and 2 | 0 of 51 | none in 47 frames |
| Package 6.12.1-2.1 installed (no bind mounts) | 0 of 49 | no squashed or shifted frames; 2 of 58 frames show the desktop for one frame where the keyboard was, at keyboard close |

**Installed on the phone** (2026-12-18). `pacman -U` was run once with a
private copy of `pacman.conf` that sets `LocalFileSigLevel = Optional`,
because the `[materiux]` repository is not signed yet (docs/SIGNING.md).
The copy was deleted afterwards, and the system `pacman.conf` still
requires signatures. Package SHA-256:
`b18cc3fd2d9cff865662575eb1817dbf1110c7401408c17eea24d2751f745c57`.
Evidence: `docs/evidence/m4-2026-12-18-flicker/installed-*`.

**Still open.** In 2 of the 3 keyboard closes, the composited frame right
after the keyboard disappears shows the desktop in the space it left,
before the app's taller buffer arrives. The buffer and viewport agree in
every commit, so this is not one of the two faults fixed here. The
unpatched MangoWM run showed the same kind of frame once; the earlier
fixed run (47 frames) happened to show none. A likely cause is that the
compositor unmaps the keyboard before the resized app commits (no
synchronised transaction). This has not been investigated yet.

**ABI.** No exported class changes layout or gains virtual functions, so
everything built against the private Wayland headers (Quickshell,
qt6-wayland) keeps working. `QWaylandEglWindow` and `QWaylandGLContext` are
built into the EGL plugin. The viewport request is sent with the libwayland
inline `wp_viewport_set_destination`, because
`QWaylandViewport::setDestination()` is not exported from QtWaylandClient.
Shared-memory windows are unchanged: they attach and commit on the main
thread.

Not tested: Sway with the fix (the unpatched comparison was done on Sway),
and Nvidia. Not sent upstream yet.

## Development builds

A full package build takes about an hour on the PC under arm64 emulation.
For changes to the patch, use an incremental tree instead: the patched
qtbase in `~/qtdev` on the PC, built in a long-lived builder container
(`docker exec qtdev /w/build.sh`). It rebuilds only `WaylandClient` and
`QWaylandEglClientBufferPlugin`, in under a minute after the first build.
To test the two libraries on the phone, bind-mount them over the installed
ones for the duration of a run, then unmount.
