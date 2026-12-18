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

**The 2 frames at keyboard close (resolved, 2026-12-18).** These were
not a rendering fault. They came from the text-input bug that patch 0002
fixes: the keyboard had not opened on those taps, and was activated and
deactivated at once when the field lost focus. With 0002, the keyboard
opens on every tap. One frame per close still shows the desktop where the
keyboard was: squeekboard destroys its surface, and the app's taller
frame follows a few milliseconds later. MangoWM composites a frame in
that gap because it does not wait for the client (no transactions). That
is one frame at 120 Hz. The owner could not see it by eye, so it is not
pursued. MangoWM's layer close animation would cover it, but needs
`animations=1`, which also turns on window animations and changes frame
scheduling.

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

## 0002: text-input-v3 enable without a commit

**Symptom.** In a Qt app, after the on-screen keyboard closed once,
tapping a text field again did not open it. When the field then lost
focus, the keyboard flashed open and closed.

**Cause.** `zwp_text_input_v3.enable` resets the text input state on the
compositor side, and takes effect only with a `commit`. When focus moved
back into a field of a window that was already entered,
`QWaylandTextInputv3::enableSurface()` sent `enable` but kept the content
type, cursor rectangle and surrounding text it had sent before.
`updateState()` saw nothing new and did not commit. The enable then waited
for the next commit, which was the disable when the field lost focus:

```
10.916 -> text_input.commit(); text_input.enable()     (no commit follows)
15.396 -> commit(); disable(); commit()                field loses focus
15.397    input_method.activate(); deactivate()         both at once
```

The first focus worked because the `enter` path clears that cache.

**Fix.** `enableSurface()` clears what was sent before, as `enter` does
(`resetSentState()`), so everything is sent again after `enable`. Both
enable paths then commit even when `updateState()` has nothing to send
(`updateStateAndCommit()`).

**Result on the phone** (MangoWM, Typing test, three opens and closes, the
patched library bind-mounted for one run):
- before: the input method was activated only on the first open;
- after: activate on every open, deactivate on every close, one shrink and
  one grow each.

Evidence: `docs/evidence/m4-2026-12-18-flicker/textinput-*`. Not tested
on Sway, and not sent upstream yet.

**Installed as 6.12.1-2.2 (2026-12-18).** Full package build on the PC
(makepkg "Finished making: qt6-base 6.12.1-2.2"; the log shows both
patches applied). SHA-256 of `qt6-base-6.12.1-2.2-aarch64.pkg.tar.zst`:
`4a0fe3c72fbbd384ae6edb08ccc9ac53092a8549c3f1ccf91edc3cd266c7619f`, the
same on the PC and in the phone's pacman cache. Installed together with
`quickshell` 0.3.2-1.1 in one `pacman -U` through a temporary private
`pacman.conf` (`LocalFileSigLevel = Optional`), deleted afterwards;
`/etc/pacman.conf` still says `Required`, and `pacman -Qkk` reports no
altered files. ALARM's signed 6.12.1-2 stays in the cache for rollback.
In the restarted attended session, Typing test: enable and one shrink on
each of three opens, disable and one grow on each close, the keyboard
visible on every open in the recording (49 frames). Evidence:
`docs/evidence/m4-2026-12-18-flicker/qt22-installed-*`.

## Development builds

A full package build takes about an hour on the PC under arm64 emulation.
For changes to the patch, use an incremental tree instead: the patched
qtbase in `~/qtdev` on the PC, built in a long-lived builder container
(`docker exec qtdev /w/build.sh`). It rebuilds only `WaylandClient` and
`QWaylandEglClientBufferPlugin`, in under a minute after the first build.
To test the two libraries on the phone, bind-mount them over the installed
ones for the duration of a run, then unmount.
