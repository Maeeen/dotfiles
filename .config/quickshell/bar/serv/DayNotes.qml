pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Notes for the days of the calendar, from scripts/day-notes.mjs (on a new machine, run `yadm decrypt`)
Singleton {
    id: root

    // "2026-12-26" → {date, color, title, text}; the color is null when the day has no dot
    property var days: ({})
    property bool stale: false

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }

    function on(day) {
        return days[Qt.formatDate(day, "yyyy-MM-dd")] ?? null;
    }

    Process {
        id: proc
        command: ["node", Quickshell.shellDir + "/scripts/day-notes.mjs", "notes"]

        stdout: StdioCollector {
            onStreamFinished: {
                let data;
                try {
                    data = JSON.parse(text);
                } catch (e) {
                    // The reason is on stderr
                    return;
                }
                if (data.error)
                    console.warn("DayNotes: " + data.error);
                root.stale = data.stale;
                const byDate = {};
                for (const d of data.days)
                    byDate[d.date] = d;
                root.days = byDate;
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text)
                    console.warn("DayNotes: " + text.trim());
            }
        }
    }

    Timer {
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
