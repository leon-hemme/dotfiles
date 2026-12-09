#!/usr/bin/env python3
"""Waybar module: GPU load, video memory and temperature.

NVIDIA via one long-running nvidia-smi, AMD via sysfs. No supported GPU: empty text
(waybar hides the module).
"""

import glob
import json
import os
import shutil
import subprocess
import time

INTERVAL = 5
ICON = "\U000f08ae"  # nf-md-expansion_card


WITH_PARENT = ["setpriv", "--pdeathsig", "TERM", "--"]  # children exit with this script


def emit(name, load, used=None, total=None, temp=None):
    lines = [f"GPU: {load} %", f"Model: {name}"]
    if used is not None and total:
        lines.append(f"Video memory: {used} / {total} MiB")
    if temp is not None:
        lines.append(f"Temperature: {temp} °C")
    print(json.dumps({"text": f"{ICON}  {load} %", "tooltip": "\n".join(lines)}), flush=True)


def nvidia():
    query = "name,utilization.gpu,memory.used,memory.total,temperature.gpu"
    while True:
        p = subprocess.Popen(
            [
                *WITH_PARENT,
                "nvidia-smi",
                "-i",
                "0",
                f"--query-gpu={query}",
                "--format=csv,noheader,nounits",
                "-l",
                str(INTERVAL),
            ],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        for line in p.stdout:
            parts = [x.strip() for x in line.split(",")]
            if len(parts) != 5:
                continue
            name, load, used, total, temp = parts
            try:
                emit(name, int(load), int(used), int(total), int(temp))
            except ValueError:
                continue
        p.wait()
        print(json.dumps({"text": ""}), flush=True)
        time.sleep(INTERVAL)


def read(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return None


def amd(device):
    hwmon = next(iter(glob.glob(os.path.join(device, "hwmon/hwmon*"))), None)
    while True:
        load = read(os.path.join(device, "gpu_busy_percent"))
        used = read(os.path.join(device, "mem_info_vram_used"))
        total = read(os.path.join(device, "mem_info_vram_total"))
        temp = read(os.path.join(hwmon, "temp1_input")) if hwmon else None
        if load is not None:
            emit(
                "AMD GPU",
                int(load),
                int(used) // 2**20 if used else None,
                int(total) // 2**20 if total else None,
                int(temp) // 1000 if temp else None,
            )
        time.sleep(INTERVAL)


if __name__ == "__main__":
    if shutil.which("nvidia-smi"):
        nvidia()
    amd_devices = sorted(
        os.path.dirname(p) for p in glob.glob("/sys/class/drm/card*/device/gpu_busy_percent")
    )
    if amd_devices:
        amd(amd_devices[0])
    print(json.dumps({"text": ""}), flush=True)
