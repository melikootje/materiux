// SPDX-License-Identifier: GPL-3.0-or-later
// Line icons for the first-party apps, drawn by hand in the prototype's
// style (24x24, round caps and joins, stroke 1.7; see Icons.js for the
// groups). Icon.qml looks here after the generated prototype set.
.pragma library
var icons = {
    phone: { stroke: "M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2Z" },
    person: { stroke: "M8 7A4 4 0 1 0 16 7A4 4 0 1 0 8 7ZM4 21v-2a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v2" },
    calculator: { stroke: "M7 2H17A2 2 0 0 1 19 4V20A2 2 0 0 1 17 22H7A2 2 0 0 1 5 20V4A2 2 0 0 1 7 2ZM8 6h8v4H8ZM8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01M16 18h.01" },
    clock: { stroke: "M3 12A9 9 0 1 0 21 12A9 9 0 1 0 3 12ZM12 7v5l3 3" },
    alarm: { stroke: "M5 13A7 7 0 1 0 19 13A7 7 0 1 0 5 13ZM12 10v3l2 2M5 3 2 6M19 3l3 3" },
    timer: { stroke: "M5 13A7 7 0 1 0 19 13A7 7 0 1 0 5 13ZM12 13V9M10 2h4M18.5 5.5l1.5-1.5" },
    calendar: { stroke: "M6 4H18A2 2 0 0 1 20 6V19A2 2 0 0 1 18 21H6A2 2 0 0 1 4 19V6A2 2 0 0 1 6 4ZM4 10h16M8 2v4M16 2v4" },
    image: { stroke: "M5 3H19A2 2 0 0 1 21 5V19A2 2 0 0 1 19 21H5A2 2 0 0 1 3 19V5A2 2 0 0 1 5 3ZM7 9.5A1.5 1.5 0 1 0 10 9.5A1.5 1.5 0 1 0 7 9.5ZM21 15l-5-5L5 21" },
    video: { stroke: "M4 6H14A2 2 0 0 1 16 8V16A2 2 0 0 1 14 18H4A2 2 0 0 1 2 16V8A2 2 0 0 1 4 6ZM16 10l6-3v10l-6-3" },
    mic: { stroke: "M9 5a3 3 0 0 1 6 0v6a3 3 0 0 1-6 0ZM5 11a7 7 0 0 0 14 0M12 18v3" },
    plus: { stroke: "M12 5v14M5 12h14" },
    minus: { stroke: "M5 12h14" },
    backspace: { stroke: "M21 5H9l-6 7 6 7h12a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1ZM12 9l6 6m0-6-6 6" },
    trash: { stroke: "M3 6h18M8 6V4h8v2M6 6l1 14a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-14M10 11v6M14 11v6" },
    edit: { stroke: "M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16v4ZM13.5 6.5l4 4" },
    send: { stroke: "M22 2 11 13M22 2l-7 20-4-9-9-4Z" },
    refresh: { stroke: "M20 11A8 8 0 0 0 5.6 6.6L3 9M3 4v5h5M4 13a8 8 0 0 0 14.4 4.4L21 15M21 20v-5h-5" },
    stop: { fill: "M7 7h10v10H7Z" },
    record: { fill: "M7 12A5 5 0 1 0 17 12A5 5 0 1 0 7 12Z" },
    next: { stroke: "M5 5l10 7-10 7ZM19 5v14" },
    previous: { stroke: "M19 5 9 12l10 7ZM5 5v14" },
    file: { stroke: "M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8ZM14 3v5h5" },
    sim: { stroke: "M8 3h6l5 5v11a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2ZM9 12h6v5H9Z" },
    location: { stroke: "M12 21s-7-6.5-7-12a7 7 0 0 1 14 0c0 5.5-7 12-7 12ZM9.5 9A2.5 2.5 0 1 0 14.5 9A2.5 2.5 0 1 0 9.5 9Z" },
    rain: { stroke: "M7 15a4 4 0 0 1 .5-8 5.5 5.5 0 0 1 10.5 2 3.5 3.5 0 0 1 0 6ZM8 18l-1 3M12 18l-1 3M16 18l-1 3" },
    download: { stroke: "M12 3v12m-5-5 5 5 5-5M5 21h14" },
    up: { stroke: "M12 19V5M5 12l7-7 7 7" },
    star: { stroke: "M12 3l2.8 5.7 6.2.9-4.5 4.4 1 6.2-5.5-2.9-5.5 2.9 1-6.2L3 9.6l6.2-.9Z" },
    flash: { stroke: "M13 2 4 14h7l-1 8 9-12h-7Z" },
    lock: { stroke: "M6 11H18A1 1 0 0 1 19 12V20A1 1 0 0 1 18 21H6A1 1 0 0 1 5 20V12A1 1 0 0 1 6 11ZM8 11V7a4 4 0 0 1 8 0v4" },
    info: { stroke: "M3 12A9 9 0 1 0 21 12A9 9 0 1 0 3 12ZM12 16v-5M12 8h.01" },
    message: { stroke: "M4 4H20A2 2 0 0 1 22 6V16A2 2 0 0 1 20 18H8L3 22V6A2 2 0 0 1 4 4ZM7 9h10M7 13h6" }
}
