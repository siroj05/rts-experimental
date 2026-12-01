"""Bangun demo VFX kandidat. Jalankan dengan Blender -b -t 8 -P skrip ini -- [--still] [--video]."""

import argparse
import math
from pathlib import Path
import random
import sys

import bpy
from mathutils import Vector


FPS = 24
DURATION = 66
IMPACT = 10
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "blender-assets" / "efek" / "ledakan-recoil-v3" / "revisi-03"
MODELS = ROOT / "rts-pc" / "konten" / "fraksi-1"
SHOTS = (
    # id, judul, sasaran, skala efek, api, asap, debu, percikan, serpihan, lebar kamera
    ("01-kecil-baja", "Rentetan ringan · Baja", "baja", .29, 2, 3, 0, 26, 4, 8.0),
    ("02-kecil-tanah", "Rentetan ringan · Tanah", "tanah", .34, 1, 3, 6, 7, 21, 5.5),
    ("03-meriam-baja", "Meriam tank · Baja", "baja", .76, 7, 9, 5, 62, 20, 9.0),
    ("04-meriam-tanah", "Meriam tank · Tanah", "tanah", .88, 6, 12, 15, 34, 60, 8.9),
    ("05-roket-kecil", "Roket mini", "tanah", .60, 7, 8, 10, 27, 30, 7.0),
    ("06-roket", "Roket berat", "tanah", 1.14, 13, 14, 17, 55, 54, 10.0),
    ("07-artileri", "Artileri · Semburan tanah", "tanah", 1.48, 13, 23, 25, 64, 145, 13.5),
    ("08-unit", "Unit hancur · Bola api", "unit", 1.65, 22, 24, 20, 320, 280, 16.5),
    ("09-unit-shockwave", "Unit hancur · Shockwave", "unit", 1.83, 25, 28, 26, 392, 328, 18.5),
    ("10-bangunan", "Bangunan runtuh", "bangunan", 3.10, 36, 40, 34, 576, 544, 37.5),
)


def inputs(node, **values):
    for name, value in values.items():
        node.inputs[name.replace("_", " ")].default_value = value


def shader(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    tree = mat.node_tree
    tree.nodes.clear()
    return mat, tree, tree.nodes.new("ShaderNodeOutputMaterial")


def math_node(tree, operation, first, second):
    node = tree.nodes.new("ShaderNodeMath")
    node.operation = operation
    for i, value in enumerate((first, second)):
        if isinstance(value, (int, float)):
            node.inputs[i].default_value = value
        else:
            tree.links.new(value, node.inputs[i])
    return node.outputs[0]


def ramp(tree, source, stops):
    node = tree.nodes.new("ShaderNodeValToRGB")
    colors = node.color_ramp
    colors.interpolation = "EASE"
    for i, (position, color) in enumerate(stops):
        item = colors.elements[i] if i < 2 else colors.elements.new(position)
        item.position = position
        item.color = color
    tree.links.new(source, node.inputs[0])
    return node.outputs[0]


def solid(name, color, *, emission=0, metallic=0):
    mat, tree, out = shader(name)
    mat.diffuse_color = (*color, 1)
    node = tree.nodes.new("ShaderNodeBsdfPrincipled")
    inputs(node, Base_Color=(*color, 1), Metallic=metallic, Roughness=.69,
           Emission_Color=(*color, 1), Emission_Strength=emission)
    tree.links.new(node.outputs[0], out.inputs["Surface"])
    return mat


def volume(name, tint, *, fire=False, ring=False):
    mat, tree, out = shader(name)
    node = tree.nodes.new("ShaderNodeVolumePrincipled")
    tree.links.new(node.outputs[0], out.inputs["Volume"])
    inputs(node, Color=(*tint, 1), Anisotropy=.15, Density_Attribute="")
    coord = tree.nodes.new("ShaderNodeTexCoord").outputs["Generated"]
    data = tree.nodes.new("ShaderNodeObjectInfo")
    channels = tree.nodes.new("ShaderNodeSeparateColor")
    tree.links.new(data.outputs["Color"], channels.inputs[0])
    noise = tree.nodes.new("ShaderNodeTexNoise")
    noise.noise_dimensions = "4D"
    inputs(noise, Scale=4.7 if fire else 5.5, Detail=4, Roughness=.69)
    tree.links.new(coord, noise.inputs["Vector"])
    tree.links.new(channels.outputs["Blue"], noise.inputs["W"])

    distance = tree.nodes.new("ShaderNodeVectorMath")
    distance.operation = "DISTANCE"
    tree.links.new(coord, distance.inputs[0])
    distance.inputs[1].default_value = (.5, .5, .5)
    if ring:
        flatten = tree.nodes.new("ShaderNodeVectorMath")
        flatten.operation = "MULTIPLY"
        tree.links.new(coord, flatten.inputs[0])
        flatten.inputs[1].default_value = (1, 1, 0)
        tree.links.new(flatten.outputs["Vector"], distance.inputs[0])
        distance.inputs[1].default_value = (.5, .5, 0)
        rim = math_node(tree, "ADD", .375, math_node(tree, "MULTIPLY", noise.outputs["Fac"], .085))
        radius = math_node(tree, "ABSOLUTE", math_node(tree, "SUBTRACT", distance.outputs["Value"], rim), 0)
        z = tree.nodes.new("ShaderNodeSeparateXYZ")
        tree.links.new(coord, z.inputs[0])
        vertical = math_node(tree, "ABSOLUTE", math_node(tree, "SUBTRACT", z.outputs["Z"], .5), 0)
        edge = math_node(tree, "ADD", math_node(tree, "MULTIPLY", radius, 26), vertical)
    else:
        edge = math_node(tree, "MULTIPLY", distance.outputs["Value"], 2.22)
    contrast = math_node(tree, "SUBTRACT", noise.outputs["Fac"], .47)
    detail = math_node(tree, "MULTIPLY", contrast, 1.78 if fire else 2.2)
    field = math_node(tree, "MAXIMUM", math_node(tree, "SUBTRACT", math_node(tree, "ADD", 1.07, detail), edge), 0)
    field = math_node(tree, "POWER", field, 1.72 if fire else 2.2)
    density = math_node(tree, "MULTIPLY", field, channels.outputs["Red"])
    tree.links.new(math_node(tree, "MULTIPLY", density, 8 if fire else 13), node.inputs["Density"])
    if fire:
        heat = math_node(tree, "MULTIPLY", field, channels.outputs["Green"])
        color = ramp(tree, heat, ((0.0, (.30, .006, .0006, 1)),
                                  (.13, (.90, .105, .006, 1)),
                                  (.39, (1, .49, .046, 1)),
                                  (.73, (1, .86, .43, 1))))
        tree.links.new(color, node.inputs["Emission Color"])
        firelight = math_node(tree, "MULTIPLY", density, channels.outputs["Green"])
        tree.links.new(math_node(tree, "MULTIPLY", firelight, 57), node.inputs["Emission Strength"])
    return mat


def terrain_shader():
    mat, tree, out = shader("Medan uji · Rumput kering, tanah dan kerikil")
    pbr = tree.nodes.new("ShaderNodeBsdfPrincipled")
    inputs(pbr, Roughness=.95)
    tree.links.new(pbr.outputs[0], out.inputs["Surface"])
    coord = tree.nodes.new("ShaderNodeTexCoord").outputs["Object"]
    macro = tree.nodes.new("ShaderNodeTexNoise")
    micro = tree.nodes.new("ShaderNodeTexNoise")
    inputs(macro, Scale=.78, Detail=4, Roughness=.71)
    inputs(micro, Scale=26.0, Detail=2, Roughness=.61)
    for noise in (macro, micro):
        tree.links.new(coord, noise.inputs["Vector"])
    amount = math_node(tree, "ADD", math_node(tree, "MULTIPLY", macro.outputs["Fac"], .75),
                       math_node(tree, "MULTIPLY", micro.outputs["Fac"], .25))
    green = ramp(tree, amount, ((.20, (.126, .100, .064, 1)), (.41, (.166, .131, .086, 1)),
                                 (.54, (.152, .186, .084, 1)), (.72, (.224, .252, .115, 1))))
    char = ramp(tree, micro.outputs["Fac"], ((.18, (.046, .027, .014, 1)), (.82, (.135, .087, .047, 1))))
    attr = tree.nodes.new("ShaderNodeAttribute")
    attr.attribute_name = "noda"
    mix = tree.nodes.new("ShaderNodeMixRGB")
    tree.links.new(attr.outputs["Fac"], mix.inputs[0])
    tree.links.new(green, mix.inputs[1])
    tree.links.new(char, mix.inputs[2])
    tree.links.new(mix.outputs[0], pbr.inputs["Base Color"])
    bump = tree.nodes.new("ShaderNodeBump")
    inputs(bump, Strength=.24, Distance=.074)
    tree.links.new(micro.outputs["Fac"], bump.inputs["Height"])
    tree.links.new(bump.outputs[0], pbr.inputs["Normal"])
    return mat


def mesh(name, vertices, faces, material):
    result = bpy.data.meshes.new(name)
    result.from_pydata(vertices, [], faces)
    result.update()
    result.materials.append(material)
    return result


def add(collection, name, data):
    obj = bpy.data.objects.new(name, data)
    collection.objects.link(obj)
    return obj


def key(obj, frame, **values):
    for attr, value in values.items():
        setattr(obj, attr, value)
        obj.keyframe_insert(data_path=attr, frame=frame)


def set_interpolation(obj, setting):
    if obj.animation_data is None:
        return
    data = obj.animation_data
    for curve in data.action.layers[0].strips[0].channelbag(data.action_slot).fcurves:
        mode = "CONSTANT" if curve.data_path.startswith("hide_") else setting
        for point in curve.keyframe_points:
            point.interpolation = mode


def visible_between(obj, start, stop):
    for frame, hidden in ((start - 1, True), (start, False), (stop, False), (stop + 1, True)):
        key(obj, frame, hide_render=hidden, hide_viewport=hidden)


def ground_patch(collection, origin, width, radius, impact, start, mat, *, end=None):
    # Pusat grid rapat untuk cekungan, bagian luar melebar agar bayangan tidak terpotong.
    count = 80
    coordinates = [math.copysign(abs(2 * i / count - 1) ** 1.55, 2 * i / count - 1) * width
                   for i in range(count + 1)]
    vertices = [(x, y, .013 * math.sin(y * 2) * math.sin(x * 2.3))
                for y in coordinates for x in coordinates]
    faces = [(j, j + 1, j + count + 2, j + count + 1)
             for j in range(count * (count + 1)) if j % (count + 1) != count]
    data = mesh("Medan", vertices, faces, mat)
    obj = add(collection, "Medan dengan cekungan prosedural", data)
    obj.location = origin
    for face in data.polygons:
        face.use_smooth = True
    if radius:
        obj.shape_key_add(name="Tanah awal")
        hollow = obj.shape_key_add(name="Cekungan benturan")
        for vert, dest in zip(data.vertices, hollow.data):
            x, y, z = vert.co
            angle = math.atan2(y, x)
            radial = math.hypot(x, y) / (radius * (1 + .10 * math.sin(3 * angle) + .09 * math.cos(5 * angle + .4)))
            depth = -.20 * radius * math.exp(-(radial / .68) ** 4)
            edge = .074 * radius * math.exp(-((radial - 1) / .22) ** 2)
            dest.co = x, y, z + depth + edge
        hollow.value = 0
        hollow.keyframe_insert("value", frame=impact - 1)
        hollow.value = 1
        hollow.keyframe_insert("value", frame=impact + 4)
        # Noda muncul di permukaan ketika landasan cekungan ditempatkan dalam shot.
        attr = data.attributes.new("noda", "FLOAT", "POINT")
        for vert, value in zip(data.vertices, attr.data):
            x, y, _z = vert.co
            angle = math.atan2(y, x)
            radial = math.hypot(x, y) / (radius * (1 + .10 * math.sin(3 * angle) + .09 * math.cos(5 * angle + .4)))
            value.value = min(1, .91 * math.exp(-(radial / 1.06) ** 3) + .15 * math.exp(-((radial - .99) / .25) ** 2))
        clean = data.copy()
        clean.attributes.remove(clean.attributes["noda"])
        clean.shape_keys.key_blocks["Cekungan benturan"].value = 0
        floor = add(collection, "Medan sebelum benturan", clean)
        floor.location = origin
        visible_between(floor, start, impact - 1)
        set_interpolation(floor, "CONSTANT")
        visible_between(obj, impact, end if end is not None else start + DURATION - 1)
        set_interpolation(obj, "CONSTANT")


def load_asset(path, label, scale=1):
    old = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    imported = set(bpy.data.objects) - old
    coll = bpy.data.collections.new(label)
    for obj in imported:
        for linked in list(obj.users_collection):
            linked.objects.unlink(obj)
        coll.objects.link(obj)
        obj.animation_data_clear()
        if obj.parent not in imported:
            obj.scale *= scale
    return coll


def instance(collection, source, origin, angle, start, stop):
    obj = add(collection, source.name, None)
    obj.instance_type = "COLLECTION"
    obj.instance_collection = source
    obj.location = origin
    obj.rotation_euler.z = angle
    visible_between(obj, start, stop)
    set_interpolation(obj, "CONSTANT")


def plume(collection, data, name, frame, origin, velocity, initial, expansion, lifetime,
          strength, seed, heat=0, aim=None):
    obj = add(collection, name, data)
    obj.display_type = "TEXTURED"
    if aim is None:
        obj.rotation_euler.z = (seed * 60) % math.tau
    else:
        obj.rotation_euler = aim.to_track_quat("Z", "Y").to_euler()
    velocity = Vector(velocity)
    origin = Vector(origin)
    profile = ((0, .0, .20, 0), (.10, 1, .44, 1), (.27, .92, .67, .81),
               (.55, .52, .86, .45), (.80, .20, .97, .20), (1, 0, 1, 0))
    key(obj, frame - 1, scale=(.001,) * 3, color=(0, 0, seed * .65, 1))
    for age, opacity, growth, hot in profile:
        drift = velocity * (1 - (1 - age) ** 1.4)
        dimensions = tuple(a + b * growth for a, b in zip(initial, expansion))
        key(obj, frame + round(age * lifetime), location=origin + drift, scale=dimensions,
            color=(opacity * strength, heat * hot, seed * .65 + age * .32, 1))
    visible_between(obj, frame, frame + lifetime)
    set_interpolation(obj, "LINEAR")


def particle(collection, data, name, frame, origin, heading, speed, height, lifetime, size, *, hot):
    obj = add(collection, name, data)
    origin = Vector(origin)
    direction = Vector((math.cos(heading), math.sin(heading), 0))
    for age in (0, .17, .39, .65, .85, 1):
        travel = speed * (1 - (1 - age) ** 1.45)
        rise = 4 * height * age * (1 - age) - (.3 if hot else .6) * age
        place = origin + direction * travel
        place.z = max(.025, place.z * (1 - age * .8) + rise)
        amplitude = size * (1 - age ** 3)
        if hot:
            aim = direction * speed + Vector((0, 0, 4 * height * (1 - 2 * age)))
            orientation = aim.to_track_quat("Z", "Y").to_euler()
            dimensions = (amplitude, amplitude, amplitude * (4.5 if age < .65 else 2.8))
        else:
            orientation = (age * 10 + heading, speed + age * 7, heading - age * 4)
            dimensions = (amplitude, amplitude * .71, amplitude * .44)
        key(obj, frame + round(age * lifetime), location=place, scale=dimensions, rotation_euler=orientation)
    visible_between(obj, frame, frame + lifetime)
    set_interpolation(obj, "LINEAR")


def camera_caption(collection, camera, width, slug, title):
    mat = bpy.data.materials.get("Teks demo") or solid("Teks demo", (.83, .91, .89), emission=.9)
    for name, body, x, y, size in (
        ("Judul", title, -.455, .213, .022),
        ("Nomor", f"RECOIL V3    /    UJI EFEK {slug[:2]} DARI {len(SHOTS):02d}", -.453, .244, .0095),
    ):
        data = bpy.data.curves.new(name, "FONT")
        data.body = body
        data.size = width * size
        data.materials.append(mat)
        obj = add(collection, name, data)
        obj.parent = camera
        obj.location = (width * x, width * y, -3)
        obj.visible_shadow = False


def destruction_cloud(collection, kit, center, impact, target, rng):
    """Api keluar dari badan di beberapa sisi, melebar dekat tanah, lalu naik bersama asap."""
    span = Vector((9.25, 8.55, 4.45) if target == "bangunan" else (4.55, 4.05, 2.5))
    plume(collection, kit["fire"], "Selubung api utama", impact + 2, center,
          (0, 0, 1.48 * span.z), span * .39, span * .72, 15, .80, rng.random(), .82)
    plume(collection, kit["soot"], "Selubung asap utama", impact + 4, center,
          (.23 * span.x, .12 * span.y, 1.03 * span.z), span * .42, span * .76, 43, .83, rng.random())

    lobes = 11 if target == "bangunan" else 8
    for i in range(lobes):
        angle = (i + rng.uniform(-.20, .20)) * math.tau / lobes
        dx, dy = math.cos(angle) * span.x, math.sin(angle) * span.y
        pos = center + Vector((dx * .49, dy * .49, span.z * rng.uniform(-.28, .09)))
        drift = (dx * .50, dy * .50, span.z * rng.uniform(.31, .74))
        radii = span * rng.uniform(.27, .44)
        plume(collection, kit["fire"], "Gelombang api samping", impact + rng.randint(1, 4),
              pos, drift, radii * .42, radii, rng.randint(15, 23), .62, rng.random(), .84)
        plume(collection, kit["soot" if i % 3 else "smoke"], "Kepulan besar penutup bangkai",
              impact + rng.randint(5, 9), pos, drift, radii * .68, radii * 1.25,
              rng.randint(35, 43), rng.uniform(.67, .91), rng.random())

    for degrees in (-152, -116, -77, -42, -8, 32, 105, 153):
        angle = math.radians(degrees)
        dx, dy = span.x * math.cos(angle), span.y * math.sin(angle)
        pos = center + Vector((dx * .56, dy * .56, -.23 * span.z))
        drift = (dx * .41, dy * .41, span.z * .19)
        radii = Vector((span.x * .34, span.y * .31, span.z * .42))
        plume(collection, kit["fire"], "Semburan api di kaki badan", impact, pos, drift,
              radii * .35, radii * .85, 14, .86, rng.random(), .91)
        plume(collection, kit["soot"], "Asap rendah di kaki badan", impact + 5, pos, drift,
              radii * .76, radii, 41, .85, rng.random())


def make_shot(scene, index, config, kit):
    slug, title, target, size, fires, smokes, dusts, sparks, pieces, width = config
    rng = random.Random(3571 + index * 379)
    start = 1 + DURATION * index
    impact = start + IMPACT
    end = start + DURATION - 1
    origin = Vector((80 * (index % 4), 80 * (index // 4), 0))
    coll = bpy.data.collections.new(f"{slug[:2]} · {title}")
    scene.collection.children.link(coll)
    cam = add(coll, f"RTS · {title}", bpy.data.cameras.new(title))
    focus_z = {"baja": 1.65, "tanah": 1.04, "unit": 1.90, "bangunan": 3.25}
    focus = origin + Vector((0, 0, focus_z[target]))
    cam.location = focus + Vector((10, -16, 25))
    cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = width
    cam.data.dof.use_dof = False
    cam.data.clip_end = 50
    marker = scene.timeline_markers.new(f"{slug[:2]} · {title}", frame=start)
    marker.camera = cam
    camera_caption(coll, cam, width, slug, title)

    radius = size * (.72 if index < 6 else .91)
    ground_patch(coll, origin, width * 1.7, radius if target == "tanah" else 0, impact, start, kit["ground"])
    if target == "baja":
        instance(coll, kit["tank"], origin + Vector((.35, .52, 0)), -.75, start, end)
    destruction = target in ("unit", "bangunan")
    if destruction:
        live, wreck = (kit["tank"], kit["wreck"]) if target == "unit" else (kit["hq"], kit["hq_wreck"])
        instance(coll, live, origin, -.46, start, impact + 5)
        instance(coll, wreck, origin, -.46, impact + 6, end)

    blast_z = {"baja": 1.80, "tanah": .20, "unit": 1.28, "bangunan": 2.35}
    center = origin + Vector((0, 0, blast_z[target]))
    if target == "baja":
        center += Vector((1.43, -.90, 0))
    spread = -math.pi / 2.3 if target == "baja" else 1.3
    point = add(coll, "Cahaya kilat", bpy.data.lights.new("Kilat", "POINT"))
    point.location = center + Vector((0, 0, .35 * size))
    point.data.color = (1, .35, .075)
    point.data.shadow_soft_size = max(.065, .3 * size)
    key(point.data, impact - 1, energy=0)
    key(point.data, impact + 1, energy=2850 * size ** 1.55)
    key(point.data, impact + 4, energy=850 * size ** 1.55)
    key(point.data, impact + 12, energy=0)

    # Kilat inti, lidah api berlapis, lalu asap gelap dan debu rendah.
    plume(coll, kit["fire"], "Kilat inti", impact, center, (0, 0, .2 * size),
          (.18 * size,) * 3, (.65 * size,) * 3, 5 if index < 2 else 8, 1, rng.random(), 1)
    for j in range(fires):
        angle = rng.uniform(0, math.tau)
        drift = rng.uniform(.24, 1.02) * size
        offset = (1.6 if index == 9 else .45) * drift
        place = center + Vector((math.cos(angle) * offset, math.sin(angle) * offset, rng.uniform(.03, .31) * size))
        stretch = rng.uniform(.38, .71) * size
        rise = rng.uniform(.46, 1.1) * size * (1.38 if index == 6 else 1)
        delay = rng.randint(0, 4 if index < 9 else 13)
        plume(coll, kit["fire"], "Lidah api", impact + delay, place,
              (math.cos(angle) * drift, math.sin(angle) * drift, rise), (.11 * size,) * 3,
              (stretch, stretch, stretch * (1.32 if index in (6, 9) else 1.02)),
              rng.randint(9, 15) if index < 2 else rng.randint(23, 36), rng.uniform(.51, .95), rng.random(), .96)
    for j in range(smokes):
        angle = rng.uniform(0, math.tau)
        level = j / max(1, smokes - 1)
        distance = rng.uniform(.23, 1.55) * size
        rise = rng.uniform(.66, 1.55 + level) * size * (1.4 if index in (6, 9) else 1)
        drift = Vector((.50 * size + math.cos(angle) * distance, .36 * size + math.sin(angle) * distance, rise))
        offset = (.88 if index == 9 else .25) * distance
        place = center + Vector((math.cos(angle) * offset, math.sin(angle) * offset, 0))
        puff = rng.uniform(.41, .92) * size
        plume(coll, kit["soot" if j % 3 else "smoke"], "Asap yang hanyut", impact + rng.randint(2, 12),
              place, drift, (.13 * size,) * 3, (puff, puff, puff * 1.06), rng.randint(34, 49),
              rng.uniform(.40, .86), rng.random())
    for j in range(dusts):
        angle = (j + rng.random()) * math.tau / dusts
        distance = rng.uniform(.78, 2.7 if index != 8 else 3.8) * size
        drift = Vector((math.cos(angle) * distance, math.sin(angle) * distance, rng.uniform(.09, .53) * size))
        place = origin + Vector((drift.x * .20, drift.y * .20, .06))
        puff = rng.uniform(.52, .90) * size
        plume(coll, kit["dust"], "Debu menyapu tanah", impact + rng.randint(1, 10), place, drift,
              (.13 * size, .13 * size, .03 * size), (puff, puff, puff * .40), rng.randint(31, 49),
              rng.uniform(.31, .73), rng.random())

    if index in (3, 5, 6, 9):
        jets = 10 if index in (6, 9) else 5
        for j in range(jets):
            angle = (j + rng.uniform(0, .37)) * math.tau / jets
            aim = Vector((math.cos(angle) * rng.uniform(.60, 1.3),
                          math.sin(angle) * rng.uniform(.60, 1.3), rng.uniform(.62, 1.54)))
            width = rng.uniform(.17, .27) * size
            plume(coll, kit["soot" if j % 3 == 0 else "dust"], "Jari semburan tanah dan puing", impact + rng.randint(1, 7),
                  center + aim * .22 * size, aim * rng.uniform(.8, 1.9) * size,
                  (.08 * size, .09 * size, .21 * size), (width, width, rng.uniform(.65, 1.14) * size),
                  rng.randint(19, 33), rng.uniform(.62, .89), rng.random(), aim=aim)
    if index in (7, 8, 9):
        for j in range(6 if index == 7 else 10):
            angle = rng.uniform(0, math.tau)
            drift = Vector((math.cos(angle), math.sin(angle), rng.uniform(.40, .68))) * rng.uniform(1.1, 2.35) * size
            launch = impact + rng.randint(5, 12)
            plume(coll, kit["fire"], "Bola api sekunder", launch, center, drift, (.06 * size,) * 3,
                  (.23 * size,) * 3, 24, .72, rng.random(), .86)
            for smoke_step in range(1, 8):
                t = smoke_step / 9
                travel = 1 - (1 - t) ** 1.4
                plume(coll, kit["trail"], "Ekor asap bola api", launch + round(t * 24),
                      center + drift * travel, (.31 * size, .23 * size, .20 * size), (.11 * size,) * 3,
                      (.15 * size,) * 3, 26, .38, rng.random())
    if index in (8, 9):
        plume(coll, kit["ring"], "Sapuan melingkar shockwave", impact, origin + Vector((0, 0, .15)),
              (0, 0, .12), (.18, .18, .15), (4.8 * size, 4.8 * size, .28 * size), 14, .66, rng.random())
    if destruction:
        destruction_cloud(coll, kit, center, impact, target, rng)

    hits = (0, 8, 16) if index < 2 else (0,)
    for hit in hits:
        hit_center = center + Vector((rng.uniform(-.27, .27), rng.uniform(-.25, .25), 0))
        if hit:
            plume(coll, kit["fire"], "Kilat rentetan", impact + hit, hit_center, (0, 0, .13),
                  (.06,) * 3, (.19,) * 3, 7, .88, rng.random(), .9)
            if target == "tanah":
                plume(coll, kit["dust"], "Debu rentetan", impact + hit, hit_center, (.12, -.13, .15),
                      (.09,) * 3, (.31,) * 3, 21, .66, rng.random())
        for count, hot in ((sparks, True), (pieces, False)):
            for j in range(count):
                angle = rng.gauss(spread, .49 if hot else .71) if target == "baja" else rng.uniform(0, math.tau)
                drift = size * rng.uniform(.29, 3.0 if hot else 2.4)
                height = size * rng.uniform(.09, 1.33 if hot else 1.03)
                if index in (6, 9) and not hot:
                    height *= 1.8
                emission_point = hit_center
                delay = rng.randrange(0, 7 if index >= 6 else 3)
                life = rng.randint(8, 20) if hot else rng.randint(15, 41)
                particle_size = size * (rng.uniform(.010, .026) if hot else rng.uniform(.019, .055))
                style = "spark" if hot else "debris"
                if destruction:
                    # Banyak partikel lahir di pinggir awan dan pada waktu berbeda agar kebaca di tengah asap.
                    edge = size * rng.uniform(.45, 1.78 if target == "bangunan" else 1.64)
                    emission_point = hit_center + Vector((math.cos(angle) * edge, math.sin(angle) * edge,
                                                           size * rng.uniform(-.24, .47)))
                    drift = size * rng.uniform(.7, 3.65 if hot else 3.15)
                    delay = rng.randrange(0, 10 if hot else 14)
                    particle_size *= .76 if hot else .67
                    life = rng.randint(11, 24) if hot else rng.randint(20, 39)
                material_index = j % 3
                particle(coll, kit[style][material_index], "Percikan" if hot else "Serpihan",
                         impact + hit + delay, emission_point, angle, drift, height, life, particle_size, hot=hot)
    return start, impact, cam


def world_setup(scene):
    scene.world = bpy.data.worlds.new("Cahaya siang netral")
    scene.world.use_nodes = True
    inputs(scene.world.node_tree.nodes.get("Background"), Color=(.55, .65, .78, 1), Strength=.6)
    sun = add(scene.collection, "Matahari", bpy.data.lights.new("Matahari", "SUN"))
    sun.rotation_euler = (math.radians(25), math.radians(-28), math.radians(-34))
    sun.data.energy = 2.5
    sun.data.angle = math.radians(8)
    sun.data.color = (1, .95, .84)
    fill = add(scene.collection, "Pantulan langit", bpy.data.lights.new("Pantulan langit", "SUN"))
    fill.rotation_euler = (.63, .54, .9)
    fill.data.energy = .63
    fill.data.color = (.66, .76, 1)
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"

    tree = bpy.data.node_groups.new("Kilat dan pijar", "CompositorNodeTree")
    tree.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    scene.compositing_node_group = tree
    render = tree.nodes.new("CompositorNodeRLayers")
    glare = tree.nodes.new("CompositorNodeGlare")
    inputs(glare, Type="Fog Glow", Quality="Medium", Threshold=1.4, Strength=.32)
    out = tree.nodes.new("NodeGroupOutput")
    tree.links.new(render.outputs["Image"], glare.inputs["Image"])
    tree.links.new(glare.outputs["Image"], out.inputs["Image"])


def make_demo(only):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = "Ledakan Recoil V3 · Kandidat"
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.fps = FPS
    scene.render.resolution_x, scene.render.resolution_y = 960, 540
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.eevee.taa_render_samples = 24
    scene.eevee.volumetric_samples = 72
    scene.eevee.volumetric_tile_size = "2"
    scene.eevee.use_volume_custom_range = True
    scene.eevee.volumetric_start = 20
    scene.eevee.volumetric_end = 43
    scene.eevee.use_volumetric_shadows = True
    scene.eevee.volumetric_shadow_samples = 12
    scene.sync_mode = "FRAME_DROP"
    scene.frame_end = DURATION * len(SHOTS)
    world_setup(scene)
    box_vertices = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    box_faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    kit = {kind: mesh(kind, box_vertices, box_faces, volume(kind.title() + " · volume 3D", color, fire=kind == "fire", ring=kind == "ring"))
           for kind, color in {"fire": (.31, .087, .018), "soot": (.072, .076, .081), "smoke": (.24, .235, .22),
                               "dust": (.47, .345, .229), "trail": (.70, .69, .64), "ring": (.61, .49, .34)}.items()}
    shard_vertices = [(0, 0, 1), (0, 0, -1), (-.73, -.46, 0), (.81, -.31, 0), (.49, .72, .18), (-.60, .66, -.12)]
    shard_faces = [(0, 2 + i, 2 + (i + 1) % 4) for i in range(4)] + [(1, 2 + (i + 1) % 4, 2 + i) for i in range(4)]
    kit["spark"] = [mesh("Percikan", shard_vertices, shard_faces, solid("Bara", color, emission=10 + 3 * i))
                    for i, color in enumerate(((1, .095, .006), (1, .32, .025), (1, .59, .145)))]
    kit["debris"] = [mesh("Puing", shard_vertices, shard_faces, solid("Serpihan", color))
                     for color in ((.061, .044, .028), (.159, .105, .059), (.105, .083, .063))]
    kit["ground"] = terrain_shader()
    tank = ROOT / "rts-pc-v3" / ".cache" / "kandidat" / "fraksi-2" / "tank-ringan-v2"
    hq = MODELS / "bangunan" / "inti_komando"
    kit["tank"] = load_asset(tank / "fx2_tank_ringan_v2.glb", "Tank Ringan Fraksi 2")
    kit["wreck"] = load_asset(tank / "fx2_tank_ringan_v2_bangkai.glb", "Bangkai Tank Ringan Fraksi 2")
    kit["hq"] = load_asset(hq / "fx1_inti_komando_game.glb", "Inti Komando · properti demo", .62)
    kit["hq_wreck"] = load_asset(hq / "fx1_inti_komando_bangkai_game.glb", "Bangkai Inti Komando · properti demo", .62)
    shots = [(config[0], *make_shot(scene, i, config, kit)) for i, config in enumerate(SHOTS)
             if only is None or config[0].startswith(only)]
    hero = shots[min(8, len(shots) - 1)]
    scene.camera = hero[-1]
    scene.frame_set(hero[2] + 6)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.region_3d.view_perspective = "CAMERA"
                space.region_3d.view_camera_zoom = 12
                space.overlay.show_overlays = False
                space.shading.type = "RENDERED"
            if screen == bpy.context.screen and area.type == "DOPESHEET_EDITOR" and area.ui_type == "TIMELINE":
                region = next((r for r in area.regions if r.type == "WINDOW"), None)
                if region:
                    with bpy.context.temp_override(area=area, region=region):
                        if bpy.ops.action.view_all.poll():
                            bpy.ops.action.view_all()
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "demo-ledakan-recoil-v3.blend"))
    return scene, shots


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--still", action="store_true")
    parser.add_argument("--video", action="store_true", help="Ekspor frame 12 fps, kemudian rakit lewat FFmpeg")
    parser.add_argument("--only", help="Bangun dan render satu shot di subfolder uji")
    parser.add_argument("--mulai-shot", type=int, choices=range(1, len(SHOTS) + 1), default=1,
                        help="Mulai render dari adegan ini. File Blender tetap memuat semua adegan.")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    global OUT
    if args.only:
        OUT = OUT / "uji"
    OUT.mkdir(parents=True, exist_ok=True)
    scene, shots = make_demo(args.only)
    shots = [shot for shot in shots if int(shot[0][:2]) >= args.mulai_shot]
    if args.still:
        folder = OUT / "pratinjau"
        folder.mkdir(exist_ok=True)
        for slug, start, impact, cam in shots:
            for name, offset in (("kilat", 4 if slug.startswith("01") else 8), ("asap", 24)):
                scene.frame_set(impact + offset)
                scene.render.filepath = str(folder / f"{slug}-{name}.png")
                bpy.ops.render.render(write_still=True)
            if int(slug[:2]) < 8:
                continue
            original = cam.matrix_world.copy()
            clip_end = cam.data.clip_end
            focus = cam.location - Vector((10, -16, 25))
            cam.location = focus + Vector((12, -23, 17))
            cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()
            cam.data.clip_end = 70
            for name, offset in (("awal", 2), ("puncak", 8), ("bangkai", 50)):
                scene.frame_set(impact + offset)
                scene.render.filepath = str(folder / f"{slug}-samping-{name}.png")
                bpy.ops.render.render(write_still=True)
            cam.matrix_world = original
            cam.data.clip_end = clip_end
    if args.video:
        folder = OUT / "frame-video"
        folder.mkdir(exist_ok=True)
        scene.render.resolution_percentage = 70
        scene.eevee.taa_render_samples = 12
        scene.eevee.volumetric_samples = 48
        scene.frame_step = 2
        scene.frame_start = shots[0][1]
        scene.frame_end = shots[-1][1] + DURATION - 1
        scene.render.filepath = str(folder / "ledakan-")
        bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    main()
