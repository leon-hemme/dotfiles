"""Shared by the waybar scripts: run other programs so that they exit with the script."""

import subprocess
import time

WITH_PARENT = ["setpriv", "--pdeathsig", "TERM", "--"]


def follow(*command, on_end=None, pause=2):
    """Yield each line the program prints. When it ends, call on_end and start it again."""
    while True:
        process = subprocess.Popen(
            [*WITH_PARENT, *command],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        yield from process.stdout
        process.wait()
        if on_end:
            on_end()
        time.sleep(pause)
