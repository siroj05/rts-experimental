"""Pasang Heavy Tank Fraksi 1 (serah terima Codex 2026-11-28) ke game.

Sumber: `.cache/kandidat/fraksi-1/heavy-tank/` hasil
`blender-assets/fraksi-1/heavy-tank-f1-review/ekspor_heavy_tank_f1.py` (Blender) lalu
`siapkan_recoil_heavy_tank_f1.py`. Menyalin model, sidecar, atlas, dan rig (`gamedata/heavy_tank-rig.lua`), lalu
membuat potret kartu. Mencetak ukuran lambung (elmo) untuk volume tumbukan di `gamedata/unit/heavy_tank.lua`.
"""
import json
from pathlib import Path
import shutil

import pasang_fraksi2 as f2

REPO = Path(__file__).resolve().parents[1]
SRC = REPO / ".cache/kandidat/fraksi-1/heavy-tank"
GAME = REPO / "game/RTSPC.sdd"


def main():
    manifest = json.loads((SRC / "manifest-kandidat.json").read_text(encoding="utf-8"))
    target = manifest["recoil"]
    for kunci in ("aset", "bangkai"):
        glb = SRC / target[kunci]
        shutil.copyfile(glb, GAME / "objects3d" / glb.name)
        shutil.copyfile(glb.with_suffix(".glb.lua"), GAME / "objects3d" / (glb.name + ".lua"))
    for png in (SRC / target["tekstur"]).glob("*.png"):
        shutil.copyfile(png, GAME / "unittextures" / png.name)
    shutil.copyfile(SRC / target["rig"], GAME / "gamedata" / "heavy_tank-rig.lua")
    full, hull = f2.bounds(GAME / "objects3d" / "heavy-tank.glb")
    print("model", (full[1] - full[0]).round(1), "lambung", (hull[1] - hull[0]).round(1))

    import buat_potret_hud as potret
    potret.potret("heavy-tank", GAME / "LuaUI" / "potret")
    shutil.copyfile(GAME / "LuaUI/potret/heavy-tank.png", GAME / "unitpics/heavy-tank.png")


if __name__ == "__main__":
    main()
