"""Ekspor debu dan partikel dari demo artileri 2× untuk renderer Recoil."""

from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT.parent / "blender-assets/efek/hit-tanah-recoil-v3/revisi-02/demo-hit-tanah.blend"
OUT = ROOT / "game/RTSPC.sdd/bitmaps/fx"
IMPACT = 101
FPS = 24
ELMO = 8
SIDE = 34
OFFSET = 3.6
TILE = 256
COLS, ROWS = 8, 4
LAST = 72


def curves(obj, path):
    data = obj.animation_data
    items = data.action.layers[0].strips[0].channelbag(data.action_slot).fcurves
    return sorted((item for item in items if item.data_path == path), key=lambda item: item.array_index)


def extract(collection, origin):
    particles = bytearray()
    for obj in collection.objects:
        fine = obj.name.startswith("Butir pasir")
        if not fine and not obj.name.startswith("Gumpalan tanah"):
            continue
        loc = curves(obj, "location")
        first, last = (loc[2].keyframe_points[i].co.x for i in (0, -1))
        start = Vector(c.keyframe_points[0].co.y for c in loc) - origin
        stop = Vector(c.keyframe_points[-1].co.y for c in loc) - origin
        at = .43  # indeks 3 pada pose lintasan Blender
        apex = (loc[2].keyframe_points[3].co.y - start.z * (1 - at) - stop.z * at) / (4 * at * (1 - at))
        size = curves(obj, "scale")[0].keyframe_points[0].co.y
        rgb = [max(0, c)**.61 for c in obj.data.materials[0].diffuse_color[:3]]
        particles.extend(struct.pack("<16f", start.x * ELMO, start.z * ELMO, start.y * ELMO, (first - IMPACT) / FPS,
                                     stop.x * ELMO, stop.z * ELMO, stop.y * ELMO, (last - first) / FPS,
                                     apex * ELMO, size * ELMO, float(fine), 0, *rgb, 0))
    assert len(particles) == 2180 * 64
    return particles


def clip_dust(material):
    tree = material.node_tree
    density = next(n.inputs["Density"] for n in tree.nodes if n.type == "PRINCIPLED_VOLUME")
    previous = density.links[0].from_socket
    coord = tree.nodes.new("ShaderNodeNewGeometry")
    separate = tree.nodes.new("ShaderNodeSeparateXYZ")
    tree.links.new(coord.outputs["Position"], separate.inputs[0])
    above_ground = tree.nodes.new("ShaderNodeMath")
    above_ground.operation = "GREATER_THAN"
    tree.links.new(separate.outputs["Z"], above_ground.inputs[0])
    above_ground.inputs[1].default_value = 0
    mask = tree.nodes.new("ShaderNodeMath")
    mask.operation = "MULTIPLY"
    tree.links.new(previous, mask.inputs[0])
    tree.links.new(above_ground.outputs[0], mask.inputs[1])
    tree.links.new(mask.outputs[0], density)


def main():
    python = shutil.which("python")
    if not python:
        raise RuntimeError("Python dengan Pillow diperlukan untuk mengemas atlas")
    bpy.ops.wm.open_mainfile(filepath=str(SOURCE))
    scene = bpy.context.scene
    shot = next(c for c in scene.collection.children if c.name.startswith("Artileri"))
    center = next(o.location.copy() for o in shot.objects if o.name.startswith("Medan sebelum benturan"))
    particles = extract(shot, center)
    prefixes = ("Jalur tanah terangkat", "Debu rendah menyapu tanah")
    keep = {o for o in shot.objects if o.name.startswith(prefixes)}
    assert len(keep) == 84
    for obj in scene.objects:
        if obj not in keep and obj.type in {"MESH", "FONT"}:
            obj.animation_data_clear()
            obj.hide_render = True
        if obj.type == "LIGHT" and obj.data.type == "POINT":
            obj.hide_render = True
    for mat in {o.data.materials[0] for o in keep}:
        clip_dust(mat)

    scene.timeline_markers.clear()
    camera = next(o for o in shot.objects if o.type == "CAMERA")
    scene.camera = camera
    toward = Vector((10, -16, 25)).normalized()
    rotation = (-toward).to_track_quat("-Z", "Y")
    up = rotation @ Vector((0, 1, 0))
    camera.location = center + toward * 31.3 + up * OFFSET
    camera.rotation_euler = rotation.to_euler()
    camera.data.ortho_scale = SIDE
    scene.render.film_transparent = True
    scene.render.use_compositing = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.resolution_x = scene.render.resolution_y = TILE
    scene.render.resolution_percentage = 100

    with tempfile.TemporaryDirectory(prefix="rts-bake-artileri-") as tmp:
        for i in range(COLS * ROWS):
            time = IMPACT + LAST * i / (COLS * ROWS - 1)
            scene.frame_set(int(time), subframe=time % 1)
            scene.render.filepath = str(Path(tmp) / f"{i:02}.png")
            bpy.ops.render.render(write_still=True)
        output = OUT / "artileri-tanah-debu.png"
        subprocess.run([python, "-c", """
from pathlib import Path
from PIL import Image
import sys
folder, output = map(Path, sys.argv[1:3])
cols, rows, tile = map(int, sys.argv[3:])
atlas = Image.new('RGBA', (cols*tile, rows*tile))
for i in range(cols*rows):
    with Image.open(folder / f'{i:02}.png') as frame:
        bounds = frame.getchannel('A').point(lambda a: 255 if a >= 8 else 0).getbbox()
        if bounds and any(edge <= 1 or edge >= tile-1 for edge in bounds):
            raise ValueError(f'Debu terpotong pada frame {i}: {bounds}')
        atlas.paste(frame, (tile*(i%cols), tile*(i//cols)))
atlas.save(output, optimize=True)
""", tmp, str(output), str(COLS), str(ROWS), str(TILE)], check=True)
    (OUT / "artileri-tanah-pasir.bin").write_bytes(particles)
    print(f"DEBU PASIR: {output}, {len(particles) // 64} partikel")


if __name__ == "__main__":
    main()
