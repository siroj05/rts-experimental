"""Uji klik dan drag fisik di jendela Recoil salinan Central Hill (Windows)."""

import argparse
import ctypes as ct
from ctypes import wintypes as win
from datetime import datetime
from pathlib import Path
import re
import subprocess
import sys
import time

from uji_pathfinding import OMIT


ROOT = Path(__file__).resolve().parents[1]
user = ct.windll.user32
kernel = ct.windll.kernel32
kernel.OpenProcess.restype = win.HANDLE
kernel.CloseHandle.argtypes = [win.HANDLE]
kernel.QueryFullProcessImageNameW.argtypes = [win.HANDLE, win.DWORD, win.LPWSTR, ct.POINTER(win.DWORD)]
KEYS = {"ctrl": 0xA2, "alt": 0xA4, "shift-kurva": 0xA0, "klik-shift": 0xA0}


def windows():
    found = []

    @ct.WINFUNCTYPE(win.BOOL, win.HWND, win.LPARAM)
    def record(hwnd, _):
        if user.IsWindowVisible(hwnd):
            found.append(hwnd)
        return True

    user.EnumWindows(record, 0)
    return found


def is_recoil(hwnd):
    pid = win.DWORD()
    user.GetWindowThreadProcessId(hwnd, ct.byref(pid))
    process = kernel.OpenProcess(0x1000, False, pid.value)
    if not process:
        return False
    try:
        image = ct.create_unicode_buffer(1024)
        size = win.DWORD(len(image))
        ok = kernel.QueryFullProcessImageNameW(process, 0, image, ct.byref(size))
        return bool(ok and Path(image.value) == ROOT / ".deps/recoil/2026.09.03/spring.exe")
    finally:
        kernel.CloseHandle(process)


def dispatch(hwnd, name, points):
    user.ShowWindow(hwnd, 5)
    user.SetForegroundWindow(hwnd)
    time.sleep(.10)
    if user.GetForegroundWindow() != hwnd:
        raise RuntimeError("Jendela uji Recoil tidak aktif")
    origin, rect, old = win.POINT(), win.RECT(), win.POINT()
    user.ClientToScreen(hwnd, ct.byref(origin))
    user.GetClientRect(hwnd, ct.byref(rect))
    user.GetCursorPos(ct.byref(old))

    def place(x, y):
        if not (0 <= x < rect.right and 0 <= y < rect.bottom):
            raise RuntimeError(f"Koordinat uji di luar jendela: {(x, y)}")
        user.SetCursorPos(origin.x + x, origin.y + rect.bottom - 1 - y)

    key = KEYS.get(name)
    scan = user.MapVirtualKeyW(key, 0) if key else 0
    down = False
    try:
        place(*points[0])
        time.sleep(.10)
        if key:
            user.keybd_event(key, scan, 0, 0)
            time.sleep(.04)
        user.mouse_event(8, 0, 0, 0, 0)
        down = True
        time.sleep(.08)
        for (ax, ay), (bx, by) in zip(points, points[1:]):
            for i in range(1, 7):
                place(round(ax + (bx - ax) * i / 6), round(ay + (by - ay) * i / 6))
                time.sleep(.018)
        if name == "kurva":
            time.sleep(.28)  # Screenshot ketika tombol kanan masih ditahan.
    finally:
        if down:
            user.mouse_event(16, 0, 0, 0, 0)
        if key:
            time.sleep(.10)
            user.keybd_event(key, scan, 2, 0)
        user.SetCursorPos(old.x, old.y)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jumlah", type=int, choices=(50, 200), help="uji klik formasi massal dengan mouse asli")
    parser.add_argument("--koridor", action="store_true", help="uji formasi massal lewat satu celah")
    opts = parser.parse_args()
    if opts.koridor and not opts.jumlah:
        parser.error("--koridor memerlukan --jumlah")
    label = "formasi-bar" if not opts.jumlah else f"formasi-klik-{opts.jumlah}"
    if opts.koridor:
        label += "-koridor"
    run = label + "-" + datetime.now().strftime("%Y%m%d-%H%M%S")
    log = ROOT / ".cache/uji-visual" / run / "uji.log"
    old = set(windows())
    hook, options, extra = "formasi_bar.lua", ["lawanuji=0"], []
    if opts.jumlah:
        hook = "pathfinding.lua"
        options += [f"uji_pathfinding={opts.jumlah}", "uji_formasi_klik=1", f"uji_koridor={int(opts.koridor)}"]
        extra = ["--tanpa", *OMIT]
    args = [sys.executable, "tools/uji_visual.py", "uji/bukit-1v1.txt", run, "--hook",
            f"tools/uji_visual/{hook}", "--opsi", *options, "--lebar", "1280", "--tinggi", "800",
            "--cfg", "EdgeMoveWidth=0", "UnitIconDist=1000", "--batas", "110", *extra]
    print(f"Bukti uji: {log.parent}", flush=True)
    process = subprocess.Popen(args, cwd=ROOT)
    completed = set()
    try:
        # Tunggu batas runner agar proses game turut ditutup jika terjadi timeout.
        while process.poll() is None:
            if log.exists():
                text = log.read_text(encoding="utf-8", errors="replace")
                for name, raw in re.findall(r"FORMASI_INPUT ([\w-]+) ([\d:,]+)", text):
                    if name in completed:
                        continue
                    hwnd = next((h for h in windows() if h not in old and is_recoil(h)), None)
                    if hwnd:
                        points = [tuple(map(int, pair.split(":"))) for pair in raw.split(",")]
                        dispatch(hwnd, name, points)
                        completed.add(name)
            time.sleep(.08)
    finally:
        if process.poll() is None:
            process.wait(timeout=115)
    text = log.read_text(encoding="utf-8", errors="replace")
    for line in text.splitlines():
        if "FORMASI_CASE" in line or "FORMASI_UJI" in line or "PATH_UJI SELESAI" in line:
            print(line)
    return 0 if process.returncode == 0 and "FORMASI_UJI LULUS" in text else 1


if __name__ == "__main__":
    raise SystemExit(main())
