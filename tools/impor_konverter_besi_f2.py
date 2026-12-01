"""Ekspor kandidat Konverter Besi kedua fraksi, lalu pasang aset Recoil.

Jalankan skrip di Blender dengan kandidat terbuka. Setelah itu, jalankan
`python tools/impor_konverter_besi_f2.py --fraksi 1` dari repo.
Untuk kompatibilitas, pemanggilan CLI tanpa opsi memasang Fraksi 2.
"""

import json
from pathlib import Path
import runpy
import shutil
import sys


REPO = Path(__file__).resolve().parents[1]
PACKAGES = REPO / ".cache/kandidat"
KEY = "konverter_besi"
GAME = REPO / "game/RTSPC.sdd"


def export_blender():
    import bpy

    source = Path(bpy.data.filepath)
    faction = {"konverter-besi-f1-bangkai.blend": 1, "konverter-besi-f2-bangkai.blend": 2}[source.name]
    folder = PACKAGES / f"fraksi-{faction}" / "konverter-besi"
    package = json.loads((folder / "paket-blender.json").read_bytes())
    assert source.name == package["blender"]
    batch = runpy.run_path(str(REPO / "tools/ekspor_batch_fraksi2.py"))
    convert = batch["convert"]

    def parts_for(root):
        objects = {obj.get("bagian", "badan"): obj for obj in root.children_recursive if obj.type == "MESH"}
        assert len(objects) == (1 if root.get("bangkai") else 5)
        return objects, objects, {}

    review = bpy.context.window.scene
    report = {}
    output = folder / "ekspor"
    output.mkdir(exist_ok=True)
    try:
        for variant, live in (("hidup", True), ("bangkai", False)):
            entry = package[variant]
            scene = bpy.data.scenes[entry["scene"]]
            root = scene.objects[entry["root"]]
            report[variant] = convert(KEY, root, scene, output, entry["segitiga"], live,
                                      faction=faction, get_parts=parts_for)
    finally:
        bpy.context.window.scene = review
    (output / "geometri.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")


def install(faction):
    import buat_potret_hud
    import impor_unit_fraksi1 as recoil
    from siapkan_batch_fraksi2 import convert, textures, verify_recoil

    package_dir = PACKAGES / f"fraksi-{faction}" / "konverter-besi"
    package = json.loads((package_dir / "paket-blender.json").read_bytes())
    output = package_dir / "ekspor"
    report = json.loads((output / "geometri.json").read_bytes())
    target = output / "recoil"
    for folder in ("objects3d", "unittextures", "unitpics", "LuaUI/potret"):
        (target / folder).mkdir(parents=True, exist_ok=True)
    recoil.GAME = target
    results = {}
    for live, variant in ((True, "hidup"), (False, "bangkai")):
        entry = report[variant]
        model, counts = convert(output / entry["file"], entry, KEY, faction=faction)
        stem = Path(package[variant]["nama_glb_usulan"]).stem
        folder = target / "unittextures"
        atlas = output / ("tekstur-game" if live else "tekstur-bangkai")
        textures(atlas, folder, stem, entry["atlas"], live)
        glow_count = 0
        if live:
            glow = add_glow(model, folder, stem, entry["atlas"], atlas / "orm.png")
            counts.update(glow)
            glow_count = sum(glow.values())
        count = model.save(stem)
        assert count == sum(counts.values()) == package[variant]["segitiga"] + glow_count
        assert 600 <= count <= 6000
        verify_recoil(target / "objects3d" / f"{stem}.glb", model, count)
        results[variant] = counts
    stem = Path(package["hidup"]["nama_glb_usulan"]).stem
    buat_potret_hud.GAME = target
    buat_potret_hud.potret(stem, target / "LuaUI/potret")
    shutil.copyfile(target / "LuaUI/potret" / f"{stem}.png", target / "unitpics" / f"{stem}.png")
    for path in target.rglob("*"):
        if path.is_file():
            shutil.copyfile(path, GAME / path.relative_to(target))
    print(json.dumps(results, indent=2))


def add_glow(model, folder, stem, size, orm_path):
    import numpy as np
    from PIL import Image

    def array(index, width):
        info = model.accessors[index]
        start = model.views[info["bufferView"]]["byteOffset"]
        dtype = "<f4" if info["componentType"] == 5126 else "<u4"
        return np.frombuffer(model.blob, dtype=dtype, count=info["count"] * width, offset=start).copy().reshape(-1, width)

    # Store the light color in unused atlas space. The four lit pieces are
    # swapped with their dark counterparts, so geometry never overlaps on screen.
    spans = []
    parts = {}
    for name, node in model.nodes.items():
        mesh = model.meshes[node["mesh"]]["primitives"][0]
        pins = mesh["attributes"]
        indices = array(mesh["indices"], 1).ravel()
        tiles = array(pins["TEXCOORD_0"], 2)[indices].reshape(-1, 3, 2) * size
        spans.append(np.stack((tiles.min(axis=1), tiles.max(axis=1)), axis=1))
        if name.startswith("indikator_"):
            parts[name] = (array(pins["POSITION"], 3), array(pins["NORMAL"], 3), indices)
    bounds = np.concatenate(spans)
    tile = 32
    x, y = next((x, y) for y in range(0, size, tile) for x in range(0, size, tile)
                if not np.any(np.all((bounds[:, 0] < [x + tile + 4, y + tile + 4])
                                     & (bounds[:, 1] > [x - 4, y - 4]), axis=1)))

    # The stock Recoil shader has no roughness input. Use the baked roughness
    # to temper reflection intensity on painted steel and concrete.
    with Image.open(orm_path) as orm:
        roughness = np.asarray(orm.convert("RGB"))[..., 1] / 255
    for slot, rgba in ((1, (112, 226, 216, 0)), (2, (205, 33, 0, 255))):
        path = folder / f"{stem}-tex{slot}.png"
        with Image.open(path) as image:
            pixels = np.array(image)
        if slot == 2:
            pixels[..., 0] = 0
            pixels[..., 1] = np.rint(pixels[..., 1] * (1 - .85 * roughness)).astype(np.uint8)
        pixels[y:y + tile, x:x + tile] = rgba
        Image.fromarray(pixels).save(path)

    # Pieces stores geometry in Recoil axes (x, length, height), already in elmo.
    from impor_unit_fraksi1 import ELMO_PER_METER
    counts = {}
    for name, (positions, normals, faces) in parts.items():
        pivot = model.pivots[name]
        assert not pivot.any()
        uv = np.tile([(x + tile / 2) / size, (y + tile / 2) / size], (len(positions), 1))
        label = name + "_nyala"
        pos_gltf = positions[:, (0, 2, 1)] * [1, 1, -1] / ELMO_PER_METER
        normal_gltf = normals[:, (0, 2, 1)] * [1, 1, -1]
        model.piece(label, pivot, "badan", (pos_gltf, normal_gltf, uv, faces))
        counts[label] = len(faces) // 3
    return counts


if __name__ == "__main__":
    if "bpy" in sys.modules:
        export_blender()
    else:
        from argparse import ArgumentParser

        parser = ArgumentParser(description=__doc__)
        parser.add_argument("--fraksi", type=int, choices=(1, 2), default=2)
        install(parser.parse_args().fraksi)
