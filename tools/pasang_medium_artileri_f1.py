"""Pasang Medium Artillery Fraksi 1 (✅ user 2026-12-02: "yes tolong sekalian integrasikan") ke game.

Sumber: `.cache/kandidat/fraksi-1/medium-artileri/` hasil
`blender-assets/fraksi-1/medium-artilery-tank-f1-review/ekspor_artileri_f1.py` (Blender) lalu
`siapkan_recoil_artileri_f1.py`. Menyalin model, bangkai, sidecar, atlas, dan rig (`gamedata/medium_artileri-rig.lua`),
membuat potret kartu, dan memakai suara tembak Light Artillery untuk sementara. Statistik dan kode ada di
`gamedata/fraksi1.lua` (record `medium_artileri`).
"""
import json
from pathlib import Path
import shutil

REPO = Path(__file__).resolve().parents[1]
SRC = REPO / ".cache/kandidat/fraksi-1/medium-artileri"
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
    shutil.copyfile(SRC / target["rig"], GAME / "gamedata" / "medium_artileri-rig.lua")
    # 🟡 Suara sendiri belum ada; pakai suara tembak Light Artillery (buatan proyek).
    shutil.copyfile(GAME / "sounds/artileri_ringan_tembak.wav", GAME / "sounds/medium_artileri_tembak.wav")

    import buat_potret_hud as potret
    potret.potret("medium-artileri", GAME / "LuaUI" / "potret")
    shutil.copyfile(GAME / "LuaUI/potret/medium-artileri.png", GAME / "unitpics/medium-artileri.png")
    print("terpasang:", [target["aset"], target["bangkai"], target["rig"]])


if __name__ == "__main__":
    main()
