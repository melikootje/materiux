#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# M4 pre-check tool: a virtual multitouch screen (uinput) that replays
# swipes and taps through the real kernel -> libinput -> compositor path,
# so the shell's gesture handling can be checked before a person tests it.
# Root only (/dev/uinput). It does not replace the attended tests: it
# cannot judge feel, and the compositor sees a second touch device.
# Coordinates are panel pixels (1440x3120, portrait).
#   touch.py swipe X0 Y0 X1 Y1 MS [HOLD_MS]   one finger, straight line
#   touch.py path X0 Y0 X1 Y1 X2 Y2 MS        up to X1,Y1 then on to X2,Y2
#   touch.py tap X Y
import fcntl, os, struct, sys, time

W, H = 1440, 3120
EV_SYN, EV_KEY, EV_ABS = 0, 1, 3
SYN_REPORT, BTN_TOUCH = 0, 0x14a
ABS_X, ABS_Y = 0, 1
ABS_MT_SLOT, ABS_MT_POSITION_X, ABS_MT_POSITION_Y, ABS_MT_TRACKING_ID = 0x2f, 0x35, 0x36, 0x39
INPUT_PROP_DIRECT = 1
UI_SET_EVBIT, UI_SET_KEYBIT, UI_SET_ABSBIT, UI_SET_PROPBIT = 0x40045564, 0x40045565, 0x40045567, 0x4004556E
UI_DEV_SETUP, UI_ABS_SETUP, UI_DEV_CREATE, UI_DEV_DESTROY = 0x405C5503, 0x401C5504, 0x5501, 0x5502


def open_device():
    fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
    for ev in (EV_SYN, EV_KEY, EV_ABS):
        fcntl.ioctl(fd, UI_SET_EVBIT, ev)
    fcntl.ioctl(fd, UI_SET_KEYBIT, BTN_TOUCH)
    fcntl.ioctl(fd, UI_SET_PROPBIT, INPUT_PROP_DIRECT)
    for code, hi in ((ABS_X, W - 1), (ABS_Y, H - 1), (ABS_MT_SLOT, 4),
                     (ABS_MT_POSITION_X, W - 1), (ABS_MT_POSITION_Y, H - 1),
                     (ABS_MT_TRACKING_ID, 65535)):
        fcntl.ioctl(fd, UI_SET_ABSBIT, code)
        fcntl.ioctl(fd, UI_ABS_SETUP, struct.pack("HHiiiiii", code, 0, 0, 0, hi, 0, 0, 0))
    name = b"materiux-m4-virtual-touch"
    fcntl.ioctl(fd, UI_DEV_SETUP, struct.pack("HHHH80sI", 0x06, 0x4d58, 0x0001, 1, name, 0))
    fcntl.ioctl(fd, UI_DEV_CREATE)
    time.sleep(1.5)   # let udev and the compositor's libinput add it
    return fd


def emit(fd, typ, code, value):
    now = time.time()
    os.write(fd, struct.pack("qqHHi", int(now), int((now % 1) * 1e6), typ, code, value))


def frame(fd, x=None, y=None, down=None, tid=1):
    emit(fd, EV_ABS, ABS_MT_SLOT, 0)
    if down is True:
        emit(fd, EV_ABS, ABS_MT_TRACKING_ID, tid)
        emit(fd, EV_KEY, BTN_TOUCH, 1)
    if down is False:
        emit(fd, EV_ABS, ABS_MT_TRACKING_ID, -1)
        emit(fd, EV_KEY, BTN_TOUCH, 0)
    if x is not None:
        emit(fd, EV_ABS, ABS_MT_POSITION_X, int(x)); emit(fd, EV_ABS, ABS_X, int(x))
        emit(fd, EV_ABS, ABS_MT_POSITION_Y, int(y)); emit(fd, EV_ABS, ABS_Y, int(y))
    emit(fd, EV_SYN, SYN_REPORT, 0)


def line(fd, pts, ms, hold=0):
    frame(fd, pts[0][0], pts[0][1], down=True)
    steps_per_leg = max(2, int(ms / 8 / (len(pts) - 1)))   # one event per ~8 ms (120 Hz)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for i in range(1, steps_per_leg + 1):
            t = i / steps_per_leg
            frame(fd, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t)
            time.sleep(0.008)
    time.sleep(hold / 1000)
    frame(fd, down=False)


def main(a):
    fd = open_device()
    try:
        if a[0] == "swipe":
            x0, y0, x1, y1, ms = map(float, a[1:6])
            line(fd, [(x0, y0), (x1, y1)], ms, float(a[6]) if len(a) > 6 else 0)
        elif a[0] == "path":
            x0, y0, x1, y1, x2, y2, ms = map(float, a[1:8])
            line(fd, [(x0, y0), (x1, y1), (x2, y2)], ms)
        elif a[0] == "tap":
            x, y = map(float, a[1:3])
            line(fd, [(x, y), (x, y)], 60)
        time.sleep(0.3)
    finally:
        fcntl.ioctl(fd, UI_DEV_DESTROY)
        os.close(fd)


if __name__ == "__main__":
    main(sys.argv[1:])
