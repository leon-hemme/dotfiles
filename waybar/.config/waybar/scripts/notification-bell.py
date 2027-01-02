#!/usr/bin/env python3
"""Waybar module: notification bell for swaync.

Prints one JSON line per change:
  no notifications       -> class "none"                  (bell only)
  notifications waiting  -> class "notification"          (waiting state, bell + count)
  a critical one waiting -> class "notification critical" (critical state, ringing bell + count)

The count comes from `swaync-client -swb`. swaync doesn't report urgency, so
critical notifications are tracked by ID only (never content):
  - swaync runs ~/.config/swaync/scripts/critical-add.sh for each critical one,
    which appends $SWAYNC_ID to $XDG_RUNTIME_DIR/swaync-critical-ids (RAM, cleared at logout)
  - this script removes IDs when the NotificationClosed D-Bus signal arrives
  - while the count is 0, IDs older than a few seconds are dropped (also covers
    swaync restarts); a new ID can arrive just before its count
"""

import fcntl
import json
import os
import threading
import time
from contextlib import contextmanager

from follow import follow

ICON_BELL = "\U000f009a"  # nf-md-bell
ICON_CRITICAL = "\U000f009e"  # nf-md-bell_ring; bell_alert's "!" is too small here
MAX_SHOWN = 9  # above it "9+", so the box keeps its width; the tooltip has the exact count
HINT = "\n\n<small>click: open notifications</small>"

RUNTIME = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
IDS_FILE = os.path.join(RUNTIME, "swaync-critical-ids")
ID_GRACE_SECONDS = 5

lock = threading.Lock()
count = None  # until swaync reports it
last_line = None


@contextmanager
def ids_locked():
    """Every bar runs this script and critical-add.sh writes too, so changes take turns."""
    with open(IDS_FILE + ".lock", "a") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        yield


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


def remove_id(closed):
    with ids_locked():
        ids = read_ids()
        if closed in ids:
            write_ids(ids - {closed})


def drop_old_ids():
    with ids_locked():
        if time.time() - os.path.getmtime(IDS_FILE) > ID_GRACE_SECONDS:
            write_ids(set())


def emit():
    global last_line
    with lock:
        ids = read_ids()
        if count == 0 and ids:
            drop_old_ids()
        if not count:
            out = {
                "text": ICON_BELL,
                "alt": "none",
                "class": "none",
                "tooltip": "No notifications" + HINT,
            }
        else:
            critical = bool(ids)
            icon = ICON_CRITICAL if critical else ICON_BELL
            shown = count if count <= MAX_SHOWN else f"{MAX_SHOWN}+"
            out = {
                "text": f"{icon}  {shown}",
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


def set_count(value):
    global count
    count = value
    emit()


def follow_swaync():
    """Notification count from swaync; restarts the client if swaync restarts."""
    for raw in follow("swaync-client", "-swb", on_end=lambda: set_count(0)):
        try:
            value = int(json.loads(raw).get("text") or 0)
        except (ValueError, TypeError):
            continue
        set_count(value)


def follow_closed():
    """Remove critical IDs when their notification is closed."""
    rule = "type='signal',interface='org.freedesktop.Notifications',member='NotificationClosed'"
    expect_id = False
    for raw in follow("dbus-monitor", "--session", rule):
        line = raw.strip()
        if "member=NotificationClosed" in line:
            expect_id = True
        elif expect_id and line.startswith("uint32 "):
            expect_id = False
            remove_id(line.split()[1])
            emit()


if __name__ == "__main__":
    emit()
    threading.Thread(target=follow_swaync, daemon=True).start()
    threading.Thread(target=follow_closed, daemon=True).start()
    # New critical IDs are written by swaync's script; pick them up within a second.
    while True:
        time.sleep(1)
        emit()
