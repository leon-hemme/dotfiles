#!/usr/bin/env python3
"""Waybar module: notification bell for swaync.

Prints one JSON line per change:
  no notifications       -> class "none"                  (bell only)
  notifications waiting  -> class "notification"          (waiting state, bell + count)
  a critical one waiting -> class "notification critical" (critical state, bell + count)

The count comes from `swaync-client -swb`. swaync doesn't report urgency, so
critical notifications are tracked by ID only (never content):
  - swaync runs ~/.config/swaync/scripts/critical-add.sh for each critical one,
    which appends $SWAYNC_ID to $XDG_RUNTIME_DIR/swaync-critical-ids (RAM, cleared at logout)
  - this script removes IDs when the NotificationClosed D-Bus signal arrives
  - when the count drops to 0 the file is emptied (also covers swaync restarts)
"""

import json
import os
import subprocess
import threading
import time

ICON_BELL = "\U000f009a"  # nf-md-bell
HINT = "\n\n<small>click: open notifications</small>"

RUNTIME = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
IDS_FILE = os.path.join(RUNTIME, "swaync-critical-ids")

lock = threading.Lock()
count = 0
last_line = None


WITH_PARENT = ["setpriv", "--pdeathsig", "TERM", "--"]  # children exit with this script


def read_ids():
    try:
        with open(IDS_FILE) as f:
            return {line.strip() for line in f if line.strip()}
    except FileNotFoundError:
        return set()


def write_ids(ids):
    tmp = IDS_FILE + ".tmp"
    with open(tmp, "w") as f:
        f.writelines(f"{i}\n" for i in sorted(ids))
    os.replace(tmp, IDS_FILE)


def emit():
    global last_line
    with lock:
        ids = read_ids()
        if count == 0 and ids:
            write_ids(set())
            ids = set()
        if count == 0:
            out = {
                "text": ICON_BELL,
                "alt": "none",
                "class": "none",
                "tooltip": "No notifications" + HINT,
            }
        else:
            critical = bool(ids)
            out = {
                "text": f"{ICON_BELL}  {count}",
                "alt": "critical" if critical else "notification",
                "class": ["notification", "critical"] if critical else ["notification"],
                "tooltip": f"Notifications: {count}"
                + (f" ({min(len(ids), count)} critical)" if critical else "")
                + HINT,
            }
        line = json.dumps(out)
        if line != last_line:
            print(line, flush=True)
            last_line = line


def follow_swaync():
    """Notification count from swaync; restarts the client if swaync restarts."""
    global count
    while True:
        try:
            p = subprocess.Popen(
                [*WITH_PARENT, "swaync-client", "-swb"],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
            )
            for raw in p.stdout:
                try:
                    data = json.loads(raw)
                    count = int(data.get("text") or 0)
                except (ValueError, TypeError):
                    continue
                emit()
            p.wait()
        except FileNotFoundError:
            pass
        count = 0
        emit()
        time.sleep(2)


def follow_closed():
    """Remove critical IDs when their notification is closed."""
    rule = "type='signal',interface='org.freedesktop.Notifications',member='NotificationClosed'"
    while True:
        p = subprocess.Popen(
            [*WITH_PARENT, "dbus-monitor", "--session", rule],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        expect_id = False
        for raw in p.stdout:
            line = raw.strip()
            if "member=NotificationClosed" in line:
                expect_id = True
            elif expect_id and line.startswith("uint32 "):
                expect_id = False
                closed = line.split()[1]
                with lock:
                    ids = read_ids()
                    if closed in ids:
                        ids.discard(closed)
                        write_ids(ids)
                emit()
        p.wait()
        time.sleep(2)


if __name__ == "__main__":
    emit()
    threading.Thread(target=follow_swaync, daemon=True).start()
    threading.Thread(target=follow_closed, daemon=True).start()
    # New critical IDs are written by swaync's script; pick them up within a second.
    while True:
        time.sleep(1)
        emit()
