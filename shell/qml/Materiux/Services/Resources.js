// SPDX-License-Identifier: GPL-3.0-or-later
// Memory and CPU readings from the kernel's /proc text. Pure, so they are
// tested without a running system. A reading that cannot be parsed is
// null, and the desktop leaves its widget out.
.pragma library

// /proc/meminfo → { usedKiB, totalKiB } (used = total − available).
function memory(text) {
    const field = name => {
        const m = new RegExp("^" + name + ":\\s+(\\d+) kB", "m").exec(text || "")
        return m ? parseInt(m[1]) : -1
    }
    const total = field("MemTotal"), available = field("MemAvailable")
    if (total <= 0 || available < 0) return null
    return { usedKiB: total - available, totalKiB: total }
}

// /proc/stat → { busy, total, cores } jiffies of the aggregate cpu line.
function cpuTimes(text) {
    const lines = (text || "").split("\n")
    const first = lines[0] || ""
    if (!/^cpu\s/.test(first)) return null
    const n = first.trim().split(/\s+/).slice(1).map(Number)
    if (n.length < 4 || n.some(isNaN)) return null
    const idle = n[3] + (n[4] || 0)              // idle + iowait
    const total = n.slice(0, 8).reduce((a, b) => a + b, 0)   // up to steal; guest is inside user
    const cores = lines.filter(l => /^cpu\d+\s/.test(l)).length
    return { busy: total - idle, total: total, cores: cores }
}

// Load between two cpuTimes readings, 0..1; null without two readings.
function cpuLoad(before, after) {
    if (!before || !after) return null
    const dt = after.total - before.total
    if (dt <= 0) return null
    return Math.max(0, Math.min(1, (after.busy - before.busy) / dt))
}

// "3.2 GB" from KiB (decimal GB, one decimal; as the prototype writes it).
function gigabytes(kib) {
    return (kib * 1024 / 1e9).toFixed(1) + " GB"
}
