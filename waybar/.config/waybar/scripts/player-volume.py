#!/usr/bin/env python3
"""Waybar module: audio stream volume of the current media player.

The player comes from MPRIS (playerctl), its volume from the player's audio
streams (PipeWire via pactl), so it is capped at 100 % and WirePlumber keeps it
between sessions.

Usage: player-volume.py              print one JSON line per change
       player-volume.py up|down N    change the volume by N %, at most 100 %
       player-volume.py mute         toggle mute
No player: empty text (waybar hides the module).
"""

import json
import os
import re
import signal
import subprocess
import sys
import tempfile
import threading
import time

ICON = "\U000f075a"  # nf-md-music_note
ICON_MUTED = "\U000f075b"  # nf-md-music_note_off

RUNTIME_DIR = os.environ.get("XDG_RUNTIME_DIR")
VALID_INSTANCE = re.compile(r"[A-Za-z0-9_.-]+")
POLL_SECONDS = 5
NORM = 65536

WITH_PARENT = ["setpriv", "--pdeathsig", "TERM", "--"]  # children exit with this script


def run(*cmd):
    try:
        out = subprocess.run(
            [*WITH_PARENT, *cmd], check=False, capture_output=True, text=True, timeout=2
        )
    except subprocess.TimeoutExpired:
        return None
    return out.stdout if out.returncode == 0 else None


def owner_pid(instance):
    out = run(
        "busctl",
        "--user",
        "call",
        "org.freedesktop.DBus",
        "/org/freedesktop/DBus",
        "org.freedesktop.DBus",
        "GetConnectionUnixProcessID",
        "s",
        f"org.mpris.MediaPlayer2.{instance}",
    )
    try:
        return int(out.split()[1]) if out else None
    except (IndexError, ValueError):
        return None


def identity(instance):
    out = run(
        "busctl",
        "--user",
        "get-property",
        f"org.mpris.MediaPlayer2.{instance}",
        "/org/mpris/MediaPlayer2",
        "org.mpris.MediaPlayer2",
        "Identity",
    )
    m = re.fullmatch(r's "(.*)"\s*', out or "")
    return m.group(1) if m else ""


def ancestors(pid):
    chain = []
    while pid and pid > 1 and len(chain) < 64:
        chain.append(pid)
        try:
            with open(f"/proc/{pid}/stat") as f:
                pid = int(f.read().rpartition(")")[2].split()[1])
        except (OSError, ValueError, IndexError):
            break
    return chain


def streams(instance):
    """Audio streams of the player: from its process tree, else by app name."""
    out = run("pactl", "-f", "json", "list", "sink-inputs")
    try:
        inputs = json.loads(out) if out else []
    except ValueError:
        return []
    pid = owner_pid(instance)
    if pid:
        found = []
        for s in inputs:
            try:
                spid = int(s["properties"]["application.process.id"])
            except (KeyError, ValueError):
                continue
            if pid in ancestors(spid):
                found.append(s)
        if found:
            return found
    name = identity(instance).casefold()
    return [
        s
        for s in inputs
        if name and s.get("properties", {}).get("application.name", "").casefold() == name
    ]


def volume_of(stream):
    """Volume as 0..1 in pavucontrol's scale, and the mute flag."""
    channels = stream.get("volume", {}).values()
    values = [c["value"] for c in channels if isinstance(c.get("value"), int)]
    if not values:
        return None, False
    return sum(values) / len(values) / NORM, bool(stream.get("mute"))


def current_instance():
    path = os.path.join(RUNTIME_DIR, "waybar-player") if RUNTIME_DIR else None
    try:
        with open(path) as f:
            instance = f.read().strip()
        if VALID_INSTANCE.fullmatch(instance):
            return instance
    except (OSError, TypeError):
        pass
    out = run("playerctl", "-l")
    return out.split()[0] if out and out.split() else ""


def command(args):
    instance = current_instance()
    if not instance:
        return 0
    found = streams(instance)
    if not found:
        return 0
    if args[0] == "mute":
        _, muted = volume_of(found[0])
        for s in found:
            run("pactl", "set-sink-input-mute", str(s["index"]), "0" if muted else "1")
        return 0
    try:
        step = int(args[1])
    except (IndexError, ValueError):
        return 2
    for s in found:
        volume, _ = volume_of(s)
        if volume is None:
            continue
        pct = round(volume * 100) + (step if args[0] == "up" else -step)
        pct = max(0, min(100, pct))
        run("pactl", "set-sink-input-volume", str(s["index"]), f"{pct}%")
    return 0


last_line = None
last_instance = None


def save_instance(instance):
    """Share the shown player with the click script."""
    global last_instance
    if instance == last_instance or not RUNTIME_DIR:
        return
    last_instance = instance
    path = os.path.join(RUNTIME_DIR, "waybar-player")
    try:
        if not instance or not VALID_INSTANCE.fullmatch(instance):
            if os.path.exists(path):
                os.remove(path)
            return
        fd, tmp = tempfile.mkstemp(dir=RUNTIME_DIR, prefix=".waybar-player.")
        with os.fdopen(fd, "w") as f:
            f.write(instance + "\n")
        os.replace(tmp, path)
    except OSError:
        pass


def emit(player, volume, muted, playing):
    global last_line
    hints = "<small>click: open player · right-click: mute · scroll: volume</small>"
    if not player:
        out = {"text": "", "class": "none"}
    elif volume is None:
        out = {
            "text": ICON,
            "class": "player",
            "tooltip": f"Player volume: no audio yet\nPlayer: {player}\n\n{hints}",
        }
    else:
        pct = round(volume * 100)
        muted = muted or pct == 0
        status = "muted" if muted else f"{pct} %"
        if not playing:
            status += " (no audio playing)"
        out = {
            "text": ICON_MUTED if muted else f"{ICON}  {pct} %",
            "class": ["player", "muted"] if muted else "player",
            "tooltip": f"Player volume: {status}\nPlayer: {player}\n\n{hints}",
        }
    line = json.dumps(out)
    if line != last_line:
        print(line, flush=True)
        last_line = line


state = {"name": "", "instance": ""}
lock = threading.Lock()
wake = threading.Event()


def follow_players():
    while True:
        p = subprocess.Popen(
            [
                *WITH_PARENT,
                "playerctl",
                "--follow",
                "metadata",
                "--format",
                "{{playerName}}\t{{playerInstance}}",
            ],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        for raw in p.stdout:
            name, _, instance = raw.rstrip("\n").partition("\t")
            with lock:
                state.update(name=name, instance=instance)
            wake.set()
        p.wait()
        with lock:
            state.update(name="", instance="")
        wake.set()
        time.sleep(2)


def follow_streams():
    while True:
        p = subprocess.Popen(
            [*WITH_PARENT, "pactl", "subscribe"],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        for raw in p.stdout:
            if "sink-input" in raw:
                wake.set()
        p.wait()
        time.sleep(2)


def main():
    signal.signal(signal.SIGUSR1, lambda *_: wake.set())
    emit("", None, False, False)
    threading.Thread(target=follow_players, daemon=True).start()
    threading.Thread(target=follow_streams, daemon=True).start()
    known = {}  # last stream volume per player instance, shown while no audio plays
    while True:
        wake.wait(POLL_SECONDS)
        wake.clear()
        with lock:
            name, instance = state["name"], state["instance"]
        volume, muted, playing = None, False, False
        if instance:
            found = streams(instance)
            if found:
                volume, muted = volume_of(found[0])
                playing = volume is not None
                if playing:
                    known[instance] = (volume, muted)
            if not playing and instance in known:
                volume, muted = known[instance]
        save_instance(instance)
        emit(name, volume, muted, playing)


if __name__ == "__main__":
    if len(sys.argv) > 1:
        if sys.argv[1] not in ("up", "down", "mute"):
            print(__doc__.strip(), file=sys.stderr)
            sys.exit(2)
        sys.exit(command(sys.argv[1:]))
    main()
