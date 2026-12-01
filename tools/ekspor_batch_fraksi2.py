"""Blender: ekspor sembilan aset tersisa dari salinan .blend dalam batch Fraksi 2."""

import json
from pathlib import Path
import runpy
import sys
from hashlib import file_digest

import bpy
from mathutils import Matrix, Vector

REPO = Path(__file__).resolve().parents[1]
FACTION = REPO / ".cache/kandidat/fraksi-2"
BATCH = FACTION / "batch-recoil"
OUTPUT = FACTION / "ekspor-batch"
WORKSPACE = REPO.parent
MODELS = {
    "inti_komando": ("hq-f2","hq-f2-bangkai.blend",4716,1152),
    "robot_infanteri": ("robot-f2","robot-f2-bangkai.blend",2400,600),
    "robot_roket": ("robot-f2","robot-f2-bangkai.blend",2924,728),
    "pabrik_robot": ("pabrik-robot-f2","pabrik-robot-f2-bangkai.blend",3064,724),
    "pabrik_kendaraan": ("pabrik-kendaraan-f2","pabrik-kendaraan-f2-bangkai.blend",2900,682),
    "menara_pertahanan": ("tower-defense-f2","tower-defense-f2-bangkai-camo-piksel.blend",2116,602),
    "gudang": ("depot-f2","depot-f2-bangkai.blend",2888,716),
    "tiang_relay": ("relay-f2","relay-f2-bangkai.blend",2156,684),
    "gardu": ("substation-f2","substation-f2-bangkai.blend",3652,908),
}
DOORS = {"pabrik_robot": (45,9), "pabrik_kendaraan": (50,15)}
FPS = 24
AXES = Matrix(((1,0,0),(0,0,1),(0,1,0)))
DATA = bpy.data
EXPORT = runpy.run_path(str(WORKSPACE/"rts-pc/tools/blender/ekspor_aset.py"))["ekspor_hierarki_lod"]
MAKE_MAT = runpy.run_path(str(WORKSPACE/"rts-pc/tools/blender/aset/f1_tank_bake.py"))["final_material"]


def digest(path):
    with path.open("rb") as stream:
        return file_digest(stream,"sha256").hexdigest()


def gltf(v):
    return (v.x,v.z,-v.y)


def part_name(anchor):
    return anchor.get("bagian","badan")


def parts_for(root):
    by_name, anchors = {}, {}
    sockets = {}
    for obj in root.children_recursive:
        if obj.type=="EMPTY" and ("soket" in obj or "weapon_socket" in obj):
            label=obj.name.split(" | ")[-1].removeprefix("SOKET_")
            name={"roket_kiri":"moncong","roket_kanan":"moncong_2"}.get(label,label)
            assert name.startswith("moncong") and name not in sockets, obj.name
            sockets[name]=obj
        if obj.type!="MESH":
            continue
        anchor=obj.parent
        name=part_name(anchor)
        assert name not in by_name, (root.name,name)
        by_name[name]=obj
        anchors[name]=anchor
    assert by_name and "badan" in by_name
    return by_name,anchors,sockets


def live_parent(anchor,root,anchors):
    labels={o:name for name,o in anchors.items() if o!=root}
    p=anchor.parent
    while p and p!=root:
        if p in labels:
            return labels[p]
        p=p.parent
    return None


def maps_for(parts,folder,live):
    mats={m for obj in parts.values() for m in obj.data.materials}
    keyset=("base","normal","orm","emissive","team") if live else ("base","normal","orm")
    maps={}
    for mat in mats:
        for n in mat.node_tree.nodes:
            if n.type!="TEX_IMAGE" or n.label.lower() not in keyset:
                continue
            label=n.label.lower()
            assert label not in maps or n.image==maps[label], (label,mat.name)
            maps[label]=n.image
    assert set(maps)==set(keyset)
    raw_dir=folder/("tekstur-game" if live else "tekstur-bangkai")
    raw_dir.mkdir(exist_ok=True)
    for key,img in maps.items():
        assert img.packed_file and img.size[0]==img.size[1] and img.size[0] in (1024,2048)
        raw=bytes(img.packed_file.data)
        assert raw.startswith(b"\x89PNG"), (key,img.name)
        (raw_dir/(key+".png")).write_bytes(raw)
    mat=MAKE_MAT("Batch F2 | "+folder.name+(" hidup" if live else " bangkai"),
                 maps["base"],maps["normal"],maps["orm"],maps.get("emissive"))
    if live:
        mat.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value=1.
    return mat,maps["base"].size[0]


def motion(scene, root, controls, neutral, parents, frames):
    snapshots=[]
    for frame in frames:
        scene.frame_set(frame)
        bpy.context.view_layer.update()
        inverse=root.matrix_world.inverted()
        change={k:inverse@obj.matrix_world@neutral[k].inverted() for k,obj in controls.items()}
        sample={}
        for k,obj in controls.items():
            p=parents.get(k)
            delta=(change[p].inverted()@change[k]) if p in change else change[k]
            point=neutral[k].translation
            move=AXES@(delta@point-point)
            rotation=(AXES@delta.to_quaternion().to_matrix()@AXES).to_euler("XYZ")
            sample[k]=[round(float(v),8) for v in (*move,*rotation)]
        snapshots.append(sample)
    scene.frame_set(1)
    bpy.context.view_layer.update()
    return snapshots


def discard_zero_area(mesh, name):
    mesh.calc_loop_triangles()
    triangles=[t for t in mesh.loop_triangles if t.area>1.e-11]
    removed=len(mesh.loop_triangles)-len(triangles)
    if not removed:
        return mesh,0
    uv=mesh.uv_layers.active.uv
    cleaned=DATA.meshes.new(name+" | Triangulasi ekspor")
    cleaned.from_pydata([v.co for v in mesh.vertices],[],[tuple(t.vertices) for t in triangles])
    cleaned.polygons.foreach_set("use_smooth",[mesh.polygons[t.polygon_index].use_smooth for t in triangles])
    loops=[i for t in triangles for i in t.loops]
    target=cleaned.uv_layers.new(name=mesh.uv_layers.active.name)
    target.uv.foreach_set("vector",[f for i in loops for f in uv[i].vector])
    target.active_render=True
    cleaned.update()
    cleaned.normals_split_custom_set([mesh.corner_normals[i].vector for i in loops])
    DATA.meshes.remove(mesh)
    return cleaned,removed


def convert(key, root, scene, folder, expected, live, *, faction=2, get_parts=parts_for):
    window=bpy.context.window
    window.scene=scene
    scene.frame_set(1)
    bpy.context.view_layer.update()
    relative=root.matrix_world.inverted()
    parts,anchors,sockets=get_parts(root)
    assert all(1<=len(obj.data.uv_layers)<=2 for obj in parts.values())
    parents={name:live_parent(ctrl,root,anchors) for name,ctrl in anchors.items()}
    matrices={name:relative@ctrl.matrix_world for name,ctrl in anchors.items()}
    pivots={name:matrix.translation for name,matrix in matrices.items()}
    meta={}
    if live and key in DOORS:
        end, count=DOORS[key]
        controls={n:o for n,o in anchors.items() if n.startswith("pintu_")}
        assert len(controls)==count
        meta["pintu"]={"fps":FPS,"pose":motion(scene,root,controls,matrices,parents,range(1,end+1))}
    if live and key.startswith("robot_"):
        controls={n:o for n,o in anchors.items() if n.startswith("kaki_")}
        assert len(controls)==6
        start,end=root["frame_loop_awal"],root["frame_loop_akhir"]
        meta["langkah"]={"stride_m":root["langkah_per_siklus_m"],"pose":motion(scene,root,controls,matrices,parents,
                                                [1,*range(start,end+1)])}

    material, atlas=maps_for(parts,folder,live)
    stem=f"fx{faction}_"+key+("" if live else "_bangkai")
    target=DATA.scenes.new("EXPORT | "+stem)
    base=DATA.objects.new(stem+"_ekspor",None)
    target.collection.objects.link(base)
    base["kunci"],base["fraksi"]=key+("_f2" if faction==2 else ""),faction
    if live:
        base["team_mask"]="tekstur-game/team.png"
    else:
        base["bangkai"]=True
    dg=bpy.context.evaluated_depsgraph_get()
    nodes,counts,world={}, {}, []
    discarded=0
    for name, obj in parts.items():
        ev=obj.evaluated_get(dg)
        mesh=DATA.meshes.new_from_object(ev,preserve_all_data_layers=True,depsgraph=dg)
        active=mesh.uv_layers.active.name
        for uv in list(mesh.uv_layers):
            if uv.name!=active:
                mesh.uv_layers.remove(uv)
        mesh.uv_layers[active].active_render=True
        color=mesh.attributes.get("camo_pos_netral")
        if color:
            mesh.attributes.remove(color)
        mesh.transform(Matrix.Translation(-pivots[name])@relative@ev.matrix_world)
        mesh,removed=discard_zero_area(mesh,name)
        discarded+=removed
        mesh.materials.clear()
        mesh.materials.append(material)
        mesh.polygons.foreach_set("material_index",[0]*len(mesh.polygons))
        mesh.calc_loop_triangles()
        assert all(t.area>1.e-11 for t in mesh.loop_triangles),(key,name)
        counts[name]=len(mesh.loop_triangles)
        world.extend(v.co+pivots[name] for v in mesh.vertices)
        label=stem+"_"+name
        if DATA.objects.get(label):
            DATA.objects[label].name+=" | sumber"
        ob=nodes[name]=DATA.objects.new(label,mesh)
        target.collection.objects.link(ob)
        ob["bagian"]=name
        if name=="laras":
            for k in ("elevasi_min_deg","elevasi_max_deg"):
                ob[k]=anchors[name][k]
                meta[k]=ob[k]
    assert sum(counts.values())+discarded==expected and 600<=sum(counts.values())<=6000,(key,live,counts,expected,discarded)
    for name,node in nodes.items():
        parent=parents[name]
        node.parent=nodes[parent] if parent else base
        node.location=pivots[name]-(pivots[parent] if parent else Vector())
        if parent:
            node["induk_bagian"]=parent
    socket_meta={}
    for name,source in sockets.items():
        current=source.parent
        while current!=root and current not in anchors.values():
            current=current.parent
        parent=part_name(current)
        world_pos=relative@source.matrix_world.translation
        socket_meta[name]={"induk":parent,"xyz_m":list(world_pos)}
        if DATA.objects.get(name):
            DATA.objects[name].name+=" | sumber"
        socket=DATA.objects.new(name,None)
        target.collection.objects.link(socket)
        socket.parent=nodes[parent]
        socket.location=world_pos-pivots[parent]
        socket["soket"]=name
    if socket_meta:
        base["weapon_sockets"]=[{"name":n,"part":s["induk"],"gltf_position":gltf(Vector(s["xyz_m"]))}
                                for n,s in sorted(socket_meta.items())]
    for name,value in meta.items():
        if name in ("pintu","langkah"):
            base[name]=json.dumps(value,separators=(",",":"))
    EXPORT(base,target,folder/(stem+".glb"))
    result={"file":stem+".glb","atlas":atlas,"bagian":counts,"segitiga_nol_dilepas":discarded,
            "pivot_xyz_m":{n:list(p) for n,p in pivots.items()},
            "induk":parents,"soket":socket_meta,"batas_xyz_m":[[min(p[i] for p in world),max(p[i] for p in world)]
                                                              for i in range(3)],"rig":meta}
    assert result["batas_xyz_m"][2][0] >= -.06, (key,result["batas_xyz_m"])
    return result


def main():
    for key,(subdir,filename,living,dead) in MODELS.items():
        src=BATCH/subdir/filename
        before=digest(src)
        bpy.ops.wm.open_mainfile(filepath=str(src))
        folder=OUTPUT/(key.replace("_","-")+"-f2")
        folder.mkdir(parents=True,exist_ok=True)
        report={"sumber":src.relative_to(BATCH).as_posix(),"sha256_sumber":before}
        for live,expected in ((True,living),(False,dead)):
            root=DATA.objects["fx2_"+key+("" if live else "_bangkai")]
            scene,=root.users_scene
            report["hidup" if live else "bangkai"]=convert(key,root,scene,folder,expected,live)
        assert digest(src)==before
        (folder/"geometri.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
        print(key, "GLB",living,dead,flush=True)


if __name__=="__main__":
    main()
