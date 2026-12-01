"""Demo kandidat benturan meriam dan artileri di tanah. Blender -b -P skrip.py -- [--video]."""

import argparse
import math
from pathlib import Path
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import buat_demo_ledakan_blender as fx


OUT = fx.ROOT / "blender-assets" / "efek" / "hit-tanah-recoil-v3" / "revisi-02"
FPS = 24
DURATION = 88
IMPACT = 12
SHOTS = (
    # id, judul, skala semburan, pasir awal, pasir susulan, gumpalan, semburan, lebar kamera, arah datang
    ("meriam", "Meriam · Benturan tanah", .94, 450, 0, 120, 6, 12.0, (4.2, -2.9, 1.66)),
    ("artileri", "Artileri · Semburan tanah 2×", 3.04, 1320, 540, 320, 12, 26.8, (1.6, -1.9, 6.5)),
)


def make_kit():
    cube = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    types = (
        ("Kilat", (.38, .13, .030), True),
        ("Debu pasir terang", (.59, .48, .34), False),
        ("Lontaran tanah gelap", (.19, .137, .092), False),
        ("Debu tanah", (.40, .30, .205), False),
    )
    kit = {name: fx.mesh(name, cube, faces, fx.volume(name, rgb, fire=hot)) for name, rgb, hot in types}
    grain = [(0, 0, 1.1), (0, 0, -.87), (-.65, -.45, -.035), (.86, -.42, .06),
             (.54, .75, .13), (-.74, .49, -.14)]
    tris = [(0, 2 + i, 2 + (i + 1) % 4) for i in range(4)] + [(1, 2 + (i + 1) % 4, 2 + i) for i in range(4)]
    grain_colors = ((.50, .36, .21), (.34, .24, .135), (.22, .155, .078), (.43, .32, .20))
    clod_colors = ((.11, .071, .034), (.17, .116, .068), (.27, .182, .102), (.31, .222, .133))
    for name, colors in (("Butir pasir", grain_colors), ("Gumpalan tanah", clod_colors)):
        kit[name] = [fx.mesh(name, grain, tris, fx.solid(name, rgb)) for rgb in colors]
    kit["proyektil"] = fx.mesh("Proyektil demo", grain, tris, fx.solid("Logam proyektil demo", (.56, .40, .205), emission=.54))
    kit["medan"] = fx.terrain_shader()
    return kit


def brief_flash(collection, kit, origin, impact, scale):
    center = origin + Vector((0, 0, .11 * scale))
    light = fx.add(collection, "Kejut cahaya lokal", bpy.data.lights.new("Kejut cahaya", "POINT"))
    light.location = center + Vector((0, 0, .45 * scale))
    light.data.color = (1, .76, .43)
    light.data.shadow_soft_size = .30 * scale
    flash = fx.add(collection, "Kilat kontak tiga frame", kit["Kilat"])
    flash.location = center
    for offset, energy, strength, glow in ((-1, 0, 0, 0), (0, 1, .86, .82),
                                           (1, .36, .44, .50), (2, .04, .15, .20), (3, 0, 0, 0)):
        fx.key(light.data, impact + offset, energy=3400 * scale * energy)
        fx.key(flash, impact + offset, color=(strength, glow, .29, 1),
               scale=(.51 * scale, .51 * scale, .34 * scale))
    fx.visible_between(flash, impact, impact + 2)
    fx.set_interpolation(flash, "LINEAR")


def incoming(collection, kit, origin, impact, scale, offset):
    direction = Vector(offset)
    tracer = fx.add(collection, "Proyektil masuk ke titik benturan", kit["proyektil"])
    tracer.rotation_euler = (-direction).to_track_quat("Z", "Y").to_euler()
    for frame, along in ((impact - 5, 1.52), (impact - 2, .54), (impact, 0)):
        pos = origin + direction * along + Vector((0, 0, .10))
        fx.key(tracer, frame, location=pos, scale=(.035 * scale, .035 * scale, .39 * scale))
    fx.visible_between(tracer, impact - 5, impact - 1)
    fx.set_interpolation(tracer, "LINEAR")


def ejecta(collection, mesh, origin, heading, start, life, distance, height, size, fine, end, rng):
    obj = fx.add(collection, "Butir pasir" if fine else "Gumpalan tanah", mesh)
    direction = Vector((math.cos(heading), math.sin(heading), 0))
    lateral = Vector((-direction.y, direction.x, 0)) * rng.uniform(-.15, .15) * distance
    spin = Vector((rng.uniform(-5, 5), rng.uniform(3, 8), rng.uniform(-6, 6)))
    for age in (0, .11, .26, .43, .60, .78, .90, 1):
        travel = distance * (1 - (1 - age) ** 1.36)
        pos = origin + direction * travel + lateral * age**2
        pos.z = max(.015, .021 + (origin.z - .021) * (1 - age) + height * 4 * age * (1 - age))
        tilt = (direction + Vector((0, 0, height * (1 - 2 * age) * 2 / distance))).to_track_quat("Z", "Y").to_euler()
        turn = tuple(v * age for v in spin) if not fine else tilt
        long = 1.25 + (1 - age) * .86 if fine else 1.17
        fx.key(obj, start + round(age * life), location=pos, rotation_euler=turn,
               scale=(size, size * .71, size * long))
    if fine:
        fx.key(obj, start + life + 4, scale=(0, 0, 0))
    fx.visible_between(obj, start, start + life + 4 if fine else end)
    fx.set_interpolation(obj, "LINEAR")


def impact_fx(collection, kit, origin, impact, end, scale, grains, trailing, clods, jets, trajectory, seed):
    rng = random.Random(seed)
    contact_scale = min(scale, 1.52)
    incoming(collection, kit, origin, impact, contact_scale, trajectory)
    brief_flash(collection, kit, origin, impact, contact_scale)

    angles = [(index + rng.uniform(.05, .92)) * math.tau / jets for index in range(jets)]
    raised = [rng.uniform(.44, 1.12) for _ in angles]
    for i, angle in enumerate(angles):
        radial = Vector((math.cos(angle), math.sin(angle), 0))
        aim = radial + Vector((0, 0, raised[i] * 1.57))
        width = scale * rng.uniform(.13, .24)
        for step in range(3):
            origin_jet = origin + (radial * (.17 + step * .175) + Vector((0, 0, .10 + .10 * step))) * scale
            drift = aim * (scale * rng.uniform(.88, 1.22) * (1 + .36 * step))
            fx.plume(collection, kit["Lontaran tanah gelap" if step == 0 else "Debu tanah"],
                     "Jalur tanah terangkat", impact + 1 + step * 2, origin_jet, drift,
                     (width * .32, width * .32, width * 1.06), (width, width * 1.25, scale * .68),
                     rng.randint(21, 34), rng.uniform(.65, .96), rng.random(), aim=aim)

    for i in range(jets * 4):
        angle = (i + rng.random()) * math.tau / (jets * 4)
        radial = Vector((math.cos(angle), math.sin(angle), 0))
        drift = radial * (scale * rng.uniform(1.52, 3.56)) + Vector((.43 * scale, .18 * scale, .38 * scale))
        pos = origin + radial * rng.uniform(.31, .63) * scale + Vector((0, 0, .06 * scale))
        spread = scale * rng.uniform(.49, .92)
        fx.plume(collection, kit["Debu pasir terang" if i % 3 else "Debu tanah"], "Debu rendah menyapu tanah",
                 impact + rng.randint(3, 13), pos, drift, (.12 * scale, .12 * scale, .07 * scale),
                 (spread, spread, spread * .49), rng.randint(36, 56), rng.uniform(.38, .65), rng.random())

    grain_scale = min(scale, 1.67)
    for fine, count in ((True, grains + trailing), (False, clods)):
        name = "Butir pasir" if fine else "Gumpalan tanah"
        for i in range(count):
            second_wave = fine and i >= grains
            jet = i % jets
            in_jet = rng.random() < (.68 if fine else .54)
            angle = rng.gauss(angles[jet], .14) if in_jet else rng.uniform(0, math.tau)
            height = scale * rng.uniform(.47, 2.01) * (1.29 * raised[jet] if in_jet else .56)
            distance = scale * rng.uniform(1.04, 3.52) * (1.16 if in_jet else 1)
            radial = Vector((math.cos(angle), math.sin(angle), 0))
            pos = origin + (radial * rng.uniform(.04, .51) + Vector((0, 0, rng.uniform(.06, .23)))) * scale
            size = grain_scale * (rng.uniform(.008, .022) if fine else rng.uniform(.023, .069))
            delay = rng.randint(0, 8 if fine else 4)
            if second_wave:
                delay += rng.randint(7, 13)
                height *= .43
                distance *= .77
                size *= .80
            life = rng.randint(15, 25) + round(height * 3.1)
            ejecta(collection, kit[name][i % len(kit[name])], pos, angle, impact + delay,
                   life, distance, height, size, fine, end, rng)


def build_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = "Benturan tanah · Meriam dan artileri"
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.fps = FPS
    scene.render.resolution_x, scene.render.resolution_y = 1120, 630
    scene.render.image_settings.file_format = "PNG"
    scene.eevee.taa_render_samples = 20
    scene.eevee.volumetric_tile_size = "2"
    scene.eevee.volumetric_samples = 64
    scene.eevee.use_volume_custom_range = True
    scene.eevee.volumetric_start = 20
    scene.eevee.volumetric_end = 43
    scene.sync_mode = "FRAME_DROP"
    scene.frame_end = DURATION * len(SHOTS)
    fx.world_setup(scene)
    kit = make_kit()
    cameras = []
    for index, (slug, title, scale, grains, trailing, clods, jets, width, trajectory) in enumerate(SHOTS):
        start = index * DURATION + 1
        impact = start + IMPACT
        end = start + DURATION - 1
        origin = Vector((80 * index, 0, 0))
        collection = bpy.data.collections.new(title)
        scene.collection.children.link(collection)
        focus = origin + Vector((0, 0, .75 * scale))
        camera = fx.add(collection, f"Kamera · {title}", bpy.data.cameras.new(title))
        camera.location = focus + Vector((10, -16, 25))
        camera.rotation_euler = (focus - camera.location).to_track_quat("-Z", "Y").to_euler()
        camera.data.type = "ORTHO"
        camera.data.ortho_scale = width
        camera.data.clip_end = 51
        marker = scene.timeline_markers.new(title, frame=start)
        marker.camera = camera
        scene.timeline_markers.new(f"{slug.title()} · Kontak", frame=impact)
        fx.camera_caption(collection, camera, width, f"{index + 1:02d}", title)
        for obj in collection.objects:
            if obj.type == "FONT" and obj.name.startswith("Nomor"):
                obj.data.body = f"RECOIL V3    /    {grains + trailing} BUTIR PASIR + {clods} GUMPALAN"
        fx.ground_patch(collection, origin, width * 1.9, scale * .72, impact, start, kit["medan"], end=end)
        impact_fx(collection, kit, origin, impact, end, scale, grains, trailing, clods, jets, trajectory, 1292 + 421 * index)
        cameras.append((slug, start, impact, focus, camera))

    scene.camera = cameras[0][-1]
    scene.frame_set(1)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.region_3d.view_perspective = "CAMERA"
                space.region_3d.view_camera_zoom = 12
                space.overlay.show_overlays = False
                space.shading.type = "RENDERED"
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "demo-hit-tanah.blend"))
    return scene, cameras


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--video", action="store_true", help="Render semua frame pada 24 fps")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    folder = OUT / "pratinjau"
    folder.mkdir(parents=True, exist_ok=True)
    scene, shots = build_scene()
    for slug, _, impact, focus, camera in shots:
        for phase, offset in (("kilat", 0), ("pasir", 11), ("taburan", 25), ("cekungan", 71)):
            scene.frame_set(impact + offset)
            scene.render.filepath = str(folder / f"{slug}-{phase}.png")
            bpy.ops.render.render(write_still=True)
        initial = camera.matrix_world.copy()
        camera.location = focus + Vector((12, -22, 18))
        camera.rotation_euler = (focus - camera.location).to_track_quat("-Z", "Y").to_euler()
        scene.frame_set(impact + 11)
        scene.render.filepath = str(folder / f"{slug}-samping.png")
        bpy.ops.render.render(write_still=True)
        camera.matrix_world = initial
    if args.video:
        frames = OUT / "frame-video"
        frames.mkdir(exist_ok=True)
        scene.render.resolution_percentage = 80
        scene.eevee.taa_render_samples = 12
        scene.eevee.volumetric_samples = 44
        scene.render.filepath = str(frames / "tanah-")
        bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    main()
