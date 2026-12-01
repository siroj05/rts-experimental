"""Kandidat efek hit unit. Blender -b -t 8 -P skrip ini -- [--video] [--only NOMOR]."""

import argparse
from dataclasses import dataclass
import math
from pathlib import Path
import random
import sys

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
import buat_demo_ledakan_blender as fx


OUT = fx.ROOT / "blender-assets" / "efek" / "hit-unit-recoil-v3"
DURATION = 64


@dataclass(frozen=True)
class Profile:
    key: str
    title: str
    target: str
    scale: float
    sparks: int
    chips: int
    fire: int
    smoke: int
    spacing: tuple[int, ...] = (0,)
    above: bool = False


PROFILES = (
    Profile("kecil", "Meriam infanteri · Rentetan", "medium", .42, 28, 6, 0, 2, (0, 5, 11, 16)),
    Profile("meriam", "Meriam tank · Pelat baja", "destroyer", .95, 96, 28, 3, 5),
    Profile("roket_kecil", "Roket mini · Benturan ganda", "destroyer", .68, 42, 14, 4, 4, (0, 9)),
    Profile("roket", "Roket berat · Sisi badan", "medium", 1.29, 116, 48, 9, 9),
    Profile("artileri", "Artileri · Hantam dek", "destroyer", 1.50, 128, 77, 7, 12, above=True),
)


def effect_kit():
    cube = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    quads = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    kit = {name: fx.mesh(name, cube, quads, fx.volume(name, color, fire=name == "Kilat 3D"))
           for name, color in (("Kilat 3D", (.32, .09, .016)), ("Asap tipis", (.36, .345, .315)),
                               ("Asap gelap", (.17, .15, .13)))}
    shard = [(0, 0, .95), (0, 0, -1), (-.65, -.36, 0), (.72, -.38, .06), (.56, .73, .12), (-.53, .55, -.17)]
    tris = [(0, 2 + i, 2 + (i + 1) % 4) for i in range(4)] + [(1, 2 + (i + 1) % 4, 2 + i) for i in range(4)]
    kit["sparks"] = [fx.mesh("Bara", shard, tris, fx.solid("Bara", tint, emission=energy)) for tint, energy in (
        ((1, .11, .009), 8), ((1, .36, .031), 14), ((1, .70, .22), 19),
    )]
    kit["chips"] = [fx.mesh("Serpih pelat", shard, tris, fx.solid("Serpih pelat", tint, metallic=.55)) for tint in (
        (.086, .073, .057), (.22, .21, .18), (.095, .122, .127),
    )]
    kit["tracer"] = fx.mesh("Cahaya proyektil", shard, tris, fx.solid("Cahaya proyektil", (1, .53, .10), emission=21))
    kit["ground"] = fx.terrain_shader()
    kit["mark"] = scorched_plate()
    return kit


def scorched_plate():
    mat, tree, out = fx.shader("Noda hit pada pelat")
    pbr = tree.nodes.new("ShaderNodeBsdfPrincipled")
    fx.inputs(pbr, Base_Color=(.040, .031, .024, 1), Roughness=.94)
    tree.links.new(pbr.outputs[0], out.inputs["Surface"])
    uv = tree.nodes.new("ShaderNodeTexCoord").outputs["UV"]
    dist = tree.nodes.new("ShaderNodeVectorMath")
    dist.operation = "DISTANCE"
    tree.links.new(uv, dist.inputs[0])
    dist.inputs[1].default_value = (.5, .5, 0)
    noise = tree.nodes.new("ShaderNodeTexNoise")
    fx.inputs(noise, Scale=12.4, Detail=4)
    tree.links.new(uv, noise.inputs["Vector"])
    rough = fx.math_node(tree, "MULTIPLY", noise.outputs["Fac"], .25)
    edge = fx.math_node(tree, "ADD", dist.outputs["Value"], rough)
    mask = fx.ramp(tree, edge, ((.13, (1, 1, 1, 1)), (.50, (0, 0, 0, 1))))
    tree.links.new(mask, pbr.inputs["Alpha"])
    plane = fx.mesh("Noda", [(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [(0, 1, 2, 3)], mat)
    for loop, uv_data in zip(plane.loops, plane.uv_layers.new().uv):
        point = plane.vertices[loop.vertex_index].co
        uv_data.vector = ((point.x + 1) / 2, (point.y + 1) / 2)
    return plane


def unit_surface(collection, angle):
    """BVH dari mesh GLB, dengan orientasi yang sama seperti instance di panggung."""
    coords, faces = [], []
    yaw = Matrix.Rotation(angle, 4, "Z")
    for obj in collection.objects:
        if obj.type != "MESH":
            continue
        transform = yaw @ obj.matrix_world
        begin = len(coords)
        coords.extend(transform @ vertex.co for vertex in obj.data.vertices)
        faces.extend(tuple(begin + index for index in face.vertices) for face in obj.data.polygons)
    if not coords:
        raise RuntimeError(f"Sasaran kosong: {collection.name}")
    low = Vector(tuple(min(v[i] for v in coords) for i in range(3)))
    high = Vector(tuple(max(v[i] for v in coords) for i in range(3)))
    return BVHTree.FromPolygons(coords, faces), low, high


def spark(collection, data, point, direction, distance, frame, life, radius, hot):
    obj = fx.add(collection, "Percikan logam" if hot else "Serpihan pelat", data)
    for age in (0, .18, .40, .65, .85, 1):
        travel = distance * (1 - (1 - age) ** 1.54)
        pos = point + direction * travel
        pos.z = max(.025, pos.z - (distance * .19 + .27) * age**2)
        size = radius * (1 - age**2.4)
        orientation = direction.to_track_quat("Z", "Y").to_euler()
        orientation.z += age * 6 if not hot else 0
        fx.key(obj, frame + round(life * age), location=pos, rotation_euler=orientation,
               scale=(size, size, size * (4.1 if hot else 1.3)))
    fx.visible_between(obj, frame, frame + life)
    fx.set_interpolation(obj, "LINEAR")


def hit(scene, collection, kit, profile, point, normal, toward, frame, seed):
    rng = random.Random(seed)
    scale = profile.scale
    normal.normalize()
    tangent = normal.cross(Vector((0, 0, 1)))
    if tangent.length < .12:
        tangent = normal.cross(Vector((0, 1, 0)))
    tangent.normalize()
    up = tangent.cross(normal).normalized()
    contact = point + normal * .055
    anchor = fx.add(collection, "Titik kontak pada mesh", None)
    anchor.location = point
    anchor.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
    anchor.empty_display_size = .22
    anchor["profil"] = profile.key
    anchor["frame"] = frame
    anchor["normal"] = list(normal)

    streak = fx.add(collection, "Cahaya masuk ke titik kontak", kit["tracer"])
    length = .22 * scale + .17
    streak.rotation_euler = (-toward).to_track_quat("Z", "Y").to_euler()
    for f, distance in ((frame - 4, 4.9), (frame - 2, 2.0), (frame, length)):
        fx.key(streak, f, location=point + toward * distance,
               scale=(.024 * scale, .024 * scale, length if f < frame else .025))
    fx.visible_between(streak, frame - 4, frame - 1)
    fx.set_interpolation(streak, "LINEAR")

    light = fx.add(collection, "Pantulan kilat di pelat", bpy.data.lights.new("Kilat hit", "POINT"))
    light.location = contact + normal * (.36 * scale)
    light.data.color = (1, .48, .14)
    light.data.shadow_soft_size = .20 * scale
    for moment, level in ((-1, 0), (1, 1), (3, .22), (8, 0)):
        fx.key(light.data, frame + moment, energy=1900 * scale**1.8 * level)

    fx.plume(collection, kit["Kilat 3D"], "Kilat di titik kontak", frame, contact, normal * .29 * scale,
             (.115 * scale,) * 3, (.50 * scale,) * 3, 5 if profile.key == "kecil" else 7, .97, rng.random(), 1.0)
    for i in range(profile.fire):
        theta = rng.uniform(0, math.tau)
        plane = tangent * math.cos(theta) + up * math.sin(theta)
        origin = contact + plane * (.19 * scale) + normal * (.10 * scale)
        velocity = (normal * rng.uniform(.35, .78) + plane * rng.uniform(.2, .63)) * scale
        size = rng.uniform(.29, .53) * scale
        fx.plume(collection, kit["Kilat 3D"], "Lidah api di pelat", frame + rng.randrange(0, 4),
                 origin, velocity, (.075 * scale,) * 3, (size, size, size * 1.25), rng.randint(8, 21),
                 rng.uniform(.63, .92), rng.random(), .85)
    for i in range(profile.smoke):
        offset = (tangent * rng.uniform(-.24, .24) + up * rng.uniform(-.18, .24)) * scale
        velocity = (normal * rng.uniform(.20, .72) + Vector((.34, .17, rng.uniform(.37, .94)))) * scale
        size = rng.uniform(.32, .56) * scale
        fx.plume(collection, kit["Asap tipis" if i % 3 else "Asap gelap"], "Asap tipis setelah benturan",
                 frame + rng.randint(2, 8), contact + offset, velocity, (.067 * scale,) * 3,
                 (size, size, size * 1.08), rng.randint(16, 35), rng.uniform(.48, .80), rng.random())

    for hot, count in ((True, profile.sparks), (False, profile.chips)):
        for i in range(count):
            angle = rng.uniform(0, math.tau)
            plane = tangent * math.cos(angle) + up * math.sin(angle)
            direction = (normal * rng.uniform(.15, 1.02) + plane * rng.uniform(.61, 1.4)).normalized()
            distance = scale * (rng.uniform(.62, 3.05) if hot else rng.uniform(.51, 2.17))
            radius = scale * (rng.uniform(.011, .024) if hot else rng.uniform(.013, .037))
            spark(collection, kit["sparks" if hot else "chips"][i % 3], contact, direction, distance,
                  frame + rng.randrange(0, 4 if hot else 6), rng.randint(6, 16) if hot else rng.randint(9, 22),
                  radius, hot)

    mark = fx.add(collection, "Noda hangus pada pelat", kit["mark"])
    mark.location = point + normal * .009
    mark.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
    mark.scale = (.34 * scale, .30 * scale, 1)
    fx.visible_between(mark, frame + 1, scene.frame_end)
    fx.set_interpolation(mark, "CONSTANT")


def make_demo(only):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = "Hit Unit · Kandidat Recoil V3"
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.fps = 24
    scene.render.resolution_x, scene.render.resolution_y = 1080, 608
    scene.render.image_settings.file_format = "PNG"
    scene.eevee.taa_render_samples = 20
    scene.eevee.volumetric_tile_size = "2"
    scene.eevee.volumetric_samples = 56
    scene.eevee.use_volume_custom_range = True
    scene.eevee.volumetric_start = 21
    scene.eevee.volumetric_end = 42
    scene.sync_mode = "FRAME_DROP"
    scene.frame_end = DURATION * len(PROFILES)
    fx.world_setup(scene)
    kit = effect_kit()
    units = fx.MODELS / "unit"
    targets = {
        "medium": fx.load_asset(units / "medium_tank" / "fx1_medium_tank.glb", "Medium Tank F1"),
        "destroyer": fx.load_asset(units / "medium_tank_destroyer" / "fx1_tank_medium_destroyer.glb", "Medium Destroyer F1"),
    }
    yaw = -.58
    surfaces = {name: unit_surface(collection, yaw) for name, collection in targets.items()}
    results = []
    for i, profile in enumerate(PROFILES):
        if only and i + 1 != only:
            continue
        start = 1 + DURATION * i
        impact = start + 14
        origin = Vector((85 * i, 0, 0))
        collection = bpy.data.collections.new(f"{i + 1:02d} · {profile.title}")
        scene.collection.children.link(collection)
        bvh, low, high = surfaces[profile.target]
        size = (high - low).length
        center = (low + high) / 2
        focus = origin + center * .35 + Vector((0, 0, (high.z - center.z) * .57))
        width = size * (1.56 if profile.above else 1.38)
        cam = fx.add(collection, "Kamera · Hit Unit", bpy.data.cameras.new(profile.title))
        cam.location = focus + Vector((12, -20, 20))
        cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = width
        cam.data.clip_end = 50
        marker = scene.timeline_markers.new(f"{i + 1:02d} · {profile.title}", frame=start)
        marker.camera = cam
        fx.camera_caption(collection, cam, width, f"{i + 1:02d}", profile.title)
        for item in collection.objects:
            if item.type == "FONT" and item.name.startswith("Nomor"):
                item.data.body = f"RECOIL V3    /    HIT UNIT {i + 1:02d} DARI {len(PROFILES):02d}"
        fx.ground_patch(collection, origin, width * 2, 0, impact, start, kit["ground"])
        fx.instance(collection, targets[profile.target], origin, yaw, start, start + DURATION - 1)

        viewer = Vector((.57, -.82, .12)).normalized()
        if profile.above:
            viewer = Vector((.16, -.16, 1.0)).normalized()
        across = Vector((.82, .57, 0))
        for j, delta in enumerate(profile.spacing):
            # Ray masuk ke volume model dari sisi kamera, atau dari atas untuk profil dek.
            aim = Vector((0, 0, low.z + (high.z - low.z) * .38))
            aim += across * ((j - (len(profile.spacing) - 1) / 2) * size * .043)
            point, normal, _, _ = bvh.ray_cast(aim + viewer * size, -viewer, size * 2)
            if point is None:
                raise RuntimeError(f"Ray meleset pada {profile.key} hit ke-{j + 1}")
            if normal.dot(viewer) < 0:
                normal.negate()
            hit(scene, collection, kit, profile, point + origin, normal, viewer, impact + delta, 129 + i * 97 + j)
            print(f"Hit {profile.key} {j + 1}: z={point.z:.3f}, normal={tuple(round(v, 3) for v in normal)}")
        results.append((profile, start, impact, cam))
    scene.camera = results[0][-1]
    scene.frame_start = results[0][1]
    scene.frame_end = results[-1][1] + DURATION - 1
    scene.frame_set(results[0][2] + 2)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.region_3d.view_perspective = "CAMERA"
                space.region_3d.view_camera_zoom = 12
                space.overlay.show_overlays = False
                space.shading.type = "RENDERED"
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "demo-hit-unit.blend"))
    return scene, results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--video", action="store_true")
    parser.add_argument("--only", type=int, choices=range(1, len(PROFILES) + 1))
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    global OUT
    if args.only:
        OUT = OUT / "uji"
    preview = OUT / "pratinjau"
    preview.mkdir(parents=True, exist_ok=True)
    scene, shots = make_demo(args.only)
    for profile, _, impact, cam in shots:
        scene.frame_set(impact + (2 if profile.key == "kecil" else 5))
        scene.render.filepath = str(preview / f"{profile.key}-benturan.png")
        bpy.ops.render.render(write_still=True)
        original = cam.matrix_world.copy()
        focus = cam.location - Vector((12, -20, 20))
        cam.location = focus + Vector((10, -16, 25))
        cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = str(preview / f"{profile.key}-rts.png")
        bpy.ops.render.render(write_still=True)
        cam.matrix_world = original
    if args.video:
        folder = OUT / "frame-video"
        folder.mkdir(exist_ok=True)
        scene.render.resolution_percentage = 80
        scene.eevee.taa_render_samples = 12
        scene.eevee.volumetric_samples = 44
        scene.frame_step = 2
        scene.render.filepath = str(folder / "hit-")
        bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    main()
