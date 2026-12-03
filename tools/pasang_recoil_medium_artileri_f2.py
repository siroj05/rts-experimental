"""Pisahkan tabung recoil dari dudukan pada GLB Recoil Medium Artillery F2."""

import argparse
from pathlib import Path

import numpy as np

from impor_unit_fraksi1 import ELMO_PER_METER, GAME, ROOT, Pieces, accessor, load_glb


STEM = "medium-artileri-f2"
SOURCE = ROOT / ".cache/kandidat/fraksi-2/medium-artileri/recoil/objects3d" / f"{STEM}.glb"


def sumbu_gltf(values):
    return values[..., (0, 2, 1)] * [1, 1, -1]


def pisahkan_laras(geometry):
    positions, normals, uv, indices = geometry
    faces = indices.reshape(-1, 3)
    # Sumbu depan glTF adalah -Z. Dudukan berhenti sebelum 1 m dari engsel,
    # sedangkan tabung punya cincin dan dinding yang masuk ke dudukannya.
    front = -positions[:, 2]
    joined = np.unique(np.round(positions, 5), axis=0, return_inverse=True)[1].ravel()
    adjacent = [[] for _ in range(int(joined.max()) + 1)]
    for face_id, face in enumerate(joined[faces]):
        for vertex in face:
            adjacent[vertex].append(face_id)

    tabung = np.zeros(len(faces), dtype=bool)
    pending = [int(np.argmax(front[faces].max(axis=1)))]
    while pending:
        face_id = pending.pop()
        if tabung[face_id]:
            continue
        tabung[face_id] = True
        for vertex in joined[faces[face_id]]:
            pending.extend(adjacent[vertex])

    if tabung.all() or front[faces[~tabung]].max() >= 1 or front[faces[tabung]].min() < .5:
        raise ValueError("Geometri laras berubah. Periksa sambungan dudukan dan tabung sebelum memasang recoil.")

    def submesh(mask):
        used, compact = np.unique(faces[mask], return_inverse=True)
        return positions[used], normals[used], uv[used], compact.ravel()

    return submesh(~tabung), submesh(tabung)


def pasang(source):
    gltf, blob = load_glb(source)
    model = Pieces()

    def salin(index, pivot_induk, parent):
        node = gltf["nodes"][index]
        name = node["name"]
        if {"matrix", "rotation", "scale"} & node.keys():
            raise ValueError(f"Transform {name} harus berupa translasi Recoil.")
        pivot = pivot_induk + sumbu_gltf(np.asarray(node.get("translation", [0, 0, 0]))) / ELMO_PER_METER
        geometry = None
        if "mesh" in node:
            mesh, = gltf["meshes"][node["mesh"]]["primitives"]
            pos, normal, uv = (accessor(gltf, blob, mesh["attributes"][attr])
                               for attr in ("POSITION", "NORMAL", "TEXCOORD_0"))
            geometry = (sumbu_gltf(pos) / ELMO_PER_METER, sumbu_gltf(normal), uv,
                        accessor(gltf, blob, mesh["indices"]).ravel())
        if name == "laras":
            tetap, tabung = pisahkan_laras(geometry)
            model.piece(name, pivot, parent, (tetap[0] + pivot, *tetap[1:]))
            model.piece("tabung", pivot, name, (tabung[0] + pivot, *tabung[1:]))
        else:
            if geometry is not None:
                geometry = (geometry[0] + pivot, *geometry[1:])
            model.piece(name, pivot, parent, geometry)
        for child in node.get("children", []):
            salin(child, pivot, name)

    root, = gltf["scenes"][gltf["scene"]]["nodes"]
    salin(root, np.zeros(3), None)
    if model.parents.get("moncong") != "laras" or model.parents.get("laras") != "turret":
        raise ValueError("Rantai turret, laras dan moncong kandidat berubah.")
    expected = sum(gltf["accessors"][p["indices"]]["count"] for m in gltf["meshes"] for p in m["primitives"]) // 3
    actual = sum(model.accessors[p["indices"]]["count"] for m in model.meshes for p in m["primitives"]) // 3
    if actual != expected or actual > 6000:
        raise ValueError(f"Jumlah segitiga berubah: {expected} → {actual}.")
    model.save(STEM)
    print(f"{GAME / 'objects3d' / (STEM + '.glb')}: {actual} segitiga, moncong tetap di dudukan elevasi.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sumber", nargs="?", type=Path, default=SOURCE)
    pasang(parser.parse_args().sumber)
