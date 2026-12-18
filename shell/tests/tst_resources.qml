// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Services

TestCase {
    name: "Resources"

    readonly property string meminfo: "MemTotal:       11734528 kB\nMemFree:         7935040 kB\nMemAvailable:    9618432 kB\nBuffers:            1024 kB\n"

    function test_memory() {
        const m = Resources.memory(meminfo)
        compare(m.totalKiB, 11734528)
        compare(m.usedKiB, 11734528 - 9618432)
        compare(Resources.gigabytes(m.usedKiB), "2.2 GB")
        compare(Resources.memory("MemTotal: 5 kB\n"), null)     // no MemAvailable: unknown
        compare(Resources.memory(""), null)
    }

    function test_cpu_load_between_two_readings() {
        const a = Resources.cpuTimes("cpu  100 0 100 700 100 0 0 0 0 0\ncpu0 1 2 3 4\ncpu1 1 2 3 4\nintr 5\n")
        compare(a.cores, 2)
        compare(a.total, 1000)
        compare(a.busy, 200)
        const b = Resources.cpuTimes("cpu  200 0 200 1300 200 0 0 0 0 0\ncpu0 1 2 3 4\ncpu1 1 2 3 4\n")
        fuzzyCompare(Resources.cpuLoad(a, b), 200 / 900, 1e-9)
        compare(Resources.cpuLoad(null, b), null)       // one reading is not a load
        compare(Resources.cpuLoad(b, b), null)          // no time passed
        compare(Resources.cpuTimes("intr 5"), null)
        compare(Resources.cpuTimes("cpu  a b c d"), null)
    }
}
