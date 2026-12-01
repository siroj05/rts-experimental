"""Konversi GLB batch ke Recoil, validasi aset, dan kumpulkan paket yang sudah diuji."""

from hashlib import file_digest
import json
from pathlib import Path
import re
import shutil
from tempfile import TemporaryDirectory

import numpy as np
from PIL import Image

import impor_unit_fraksi1 as recoil


REPO=Path(__file__).resolve().parents[1]
FACTION=REPO/".cache/kandidat/fraksi-2"
BATCH=FACTION/"batch-recoil"
OUTPUT=FACTION/"ekspor-batch"
GAME=REPO/"game/RTSPC.sdd"
SCALE=recoil.ELMO_PER_METER
SOCKETS={
    "inti_komando":{"produksi":(0.,10.85,.0),"nano":(0.,8.30,3.08)},
    "pabrik_kendaraan":{"produksi":(0.,-.58,.025),"nano":(0.,4.62,4.84)},
    "pabrik_robot":{"produksi":(0.,.35,.04),"nano":(0.,3.89,3.68)},
}
BASE_SCRIPTS={"inti_komando":"inti_komando.lua","pabrik_kendaraan":"pabrik_fraksi2.lua",
              "pabrik_robot":"pabrik_fraksi2.lua","robot_infanteri":"unit_fraksi1.lua","robot_roket":"unit_fraksi1.lua",
              "menara_pertahanan":"unit_fraksi1.lua"}
FACTORY_SCRIPT=Path(__file__).with_name("pabrik_fraksi2_kandidat.lua")


def read(path):
    return json.loads(path.read_bytes())


def write(path,document):
    path.write_text(json.dumps(document,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def gltf(p):
    return np.asarray(p)[..., (0,2,1)]*[1,1,-1]


def verify_geo(data):
    pos, normal, uv, indices=data
    assert all(np.isfinite(x).all() for x in data)
    np.testing.assert_allclose(np.linalg.norm(normal,axis=1),1,atol=1.e-4)
    assert -.0001<=uv.min() and uv.max()<=1.0001
    a,b,c=pos[indices.reshape(-1,3)].transpose(1,0,2)
    assert np.linalg.norm(np.cross(b-a,c-a),axis=1).min()>1.e-11


def convert(src,ref,key,*,faction=2):
    doc,blob=recoil.load_glb(src)
    root_id,=doc["scenes"][doc["scene"]]["nodes"]
    nodes=doc["nodes"]
    root=nodes[root_id]
    live=not root["extras"].get("bangkai")
    assert root["name"]==src.stem+"_ekspor" and root["extras"]["kunci"]==key+("_f2" if faction==2 else "")
    assert root["extras"]["fraksi"]==faction and not doc.get("animations") and not doc.get("cameras")
    material,=doc["materials"]
    assert {"normalTexture","occlusionTexture"}<=material.keys()
    assert {"baseColorTexture","metallicRoughnessTexture"}<=material["pbrMetallicRoughness"].keys()
    assert bool(material.get("emissiveTexture"))==live
    model=recoil.Pieces()
    counts,xyz={},[]

    def walk(index,parent,offset):
        obj=nodes[index]
        assert not any(k in obj for k in ("scale","rotation","matrix"))
        pos=offset+np.asarray(obj.get("translation",[0.,0.,0.]))
        if "mesh" in obj:
            role=obj["extras"]["bagian"]
            assert obj["name"]==src.stem+"_"+role and ref["induk"][role]==parent
            np.testing.assert_allclose(pos,gltf(ref["pivot_xyz_m"][role]),atol=1.e-6)
            geo=recoil.saat_mesh(doc,blob,obj,pos,(1,1,0))
            verify_geo(geo)
            counts[role]=len(geo[-1])//3
            xyz.append(geo[0])
            model.piece(role,pos,parent,geo)
        else:
            role=obj["extras"]["soket"]
            assert role==obj["name"] and role in ref["soket"]
            assert parent==ref["soket"][role]["induk"]
            np.testing.assert_allclose(pos,gltf(ref["soket"][role]["xyz_m"]),atol=1.e-6)
            model.piece(role,pos,parent)
        for child in obj.get("children",[]):
            walk(child,role,pos)

    for index in root["children"]:
        walk(index,None,np.zeros(3))
    assert counts==ref["bagian"] and 600<=sum(counts.values())<=6000
    x,y,z=ref["batas_xyz_m"]
    g=np.concatenate(xyz)
    np.testing.assert_allclose([g.min(axis=0),g.max(axis=0)],[(x[0],z[0],-y[1]),(x[1],z[1],-y[0])],atol=1.e-6)
    if live:
        for name,p in SOCKETS.get(key,{}).items():
            model.piece(name,gltf(p),"badan")
    return model,counts


def textures(src,destination,stem,size,live):
    def read_map(name):
        with Image.open(src/(name+".png")) as im:
            assert im.size==(size,size)
            return np.asarray(im.convert("RGB"))

    color=np.zeros((size,size,4),dtype=np.uint8)
    flags=np.zeros_like(color)
    color[...,:3]=read_map("base")
    reflect=read_map("orm")[...,2].astype(float)*.28
    if live:
        color[...,3]=read_map("team")[...,0]
        flags[...,0]=read_map("emissive").max(axis=2)
        reflect=np.where(reflect>0,np.minimum(255,reflect*2.2+.03*255),0)
        assert (color[...,3]>128).sum()>100
    flags[...,1]=np.round(reflect).astype(np.uint8)
    flags[...,3]=255
    for i,channel in enumerate((color,flags),1):
        Image.fromarray(channel).save(destination/f"{stem}-tex{i}.png")


def pack_rig(ref):
    source=ref["rig"]
    result={"track":{},"roda":{"kiri":[],"kanan":[]}}
    if "elevasi_min_deg" in source:
        result["min"]=source["elevasi_min_deg"]
        result["max"]=source["elevasi_max_deg"]
    if "langkah" in source:
        gait=source["langkah"]
        frames=gait["pose"]
        assert all(max(abs(a-b) for a,b in zip(frames[-1][name],frames[1][name],strict=True))<.001 for name in frames[0])
        result["langkah"]={"langkah":gait["stride_m"]*SCALE,
                           "pose":{name:[[v*SCALE for v in f[name][:3]]+f[name][3:] for f in frames]
                                   for name in frames[0]}}
    return result


def pack_doors(ref,stem,directory):
    source=ref["rig"]["pintu"]
    frames=source["pose"]
    assert len(frames) in (45,50)
    assert sorted(frames[0])==sorted(frames[-1])
    assert all(abs(v)<1.e-6 for row in frames[0].values() for v in row)
    control={"fps":source["fps"],"pose":[{"nama":name,
                "gerak":[[v*SCALE for v in frame[name][:3]]+frame[name][3:] for frame in frames]} for name in sorted(frames[0])]}
    path=directory/(stem+"-pintu.lua")
    path.write_text("return "+recoil.lua(control)+"\n",encoding="utf-8")
    return path.name


def verify_recoil(path,model,expected):
    doc,_=recoil.load_glb(path)
    count=sum(doc["accessors"][p["indices"]]["count"]//3 for m in doc["meshes"] for p in m["primitives"])
    assert count==expected
    nodes=doc["nodes"]
    assert {n["name"] for n in nodes}==model.nodes.keys()
    for node in nodes:
        name=node["name"]
        parent=model.parents[name]
        local=model.pivots[name]-(model.pivots[parent] if parent else 0.)
        np.testing.assert_allclose(node["translation"],recoil.vec_z_up(local)*SCALE,atol=1.e-5)
        if parent:
            assert any(nodes[n]["name"]==name for n in model.nodes[parent]["children"])


def prepare(folder):
    ref=read(folder/"geometri.json")
    stem=folder.name
    key=stem.removesuffix("-f2").replace("-","_")
    root=folder/"recoil"
    for name in ("objects3d","unittextures"):
        (root/name).mkdir(parents=True,exist_ok=True)
    recoil.GAME=root
    manifest={"kunci":key+"_f2","fraksi":2,"elmo_per_meter":SCALE,"sumber_batch":ref["sumber"],
              "skrip_game":BASE_SCRIPTS.get(key,"bangunan_statis.lua"),"recoil":{"tekstur":"recoil/unittextures"}}
    results={}
    for phase,flag,label in (("hidup",True,"aset"),("bangkai",False,"bangkai")):
        item=ref[phase]
        source=folder/item["file"]
        model,counts=convert(source,item,key)
        name=stem if flag else stem+"-bangkai"
        count=model.save(name)
        assert count==sum(counts.values())
        path=root/"objects3d"/(name+".glb")
        verify_recoil(path,model,count)
        textures(folder/("tekstur-game" if flag else "tekstur-bangkai"),root/"unittextures",name,item["atlas"],flag)
        manifest[label]=source.name
        manifest["recoil"][label]=path.relative_to(folder).as_posix()
        results[phase]={"segitiga":count,"per_bagian":counts,"bytes_glb":source.stat().st_size,
                        "bytes_recoil":path.stat().st_size,"segitiga_nol_dilepas":item["segitiga_nol_dilepas"]}
    if manifest["skrip_game"]=="unit_fraksi1.lua":
        path=root/(manifest["kunci"]+"-rig.lua")
        path.write_text("return "+recoil.lua(pack_rig(ref["hidup"]))+"\n",encoding="utf-8")
        manifest["recoil"]["rig"]=path.relative_to(folder).as_posix()
    elif "pintu" in ref["hidup"]["rig"]:
        door=pack_doors(ref["hidup"],stem,root)
        manifest["recoil"]["pintu"]="recoil/"+door
        shutil.copyfile(FACTORY_SCRIPT,root/"pabrik_fraksi2.lua")
        manifest["recoil"]["skrip_unit"]="recoil/pabrik_fraksi2.lua"
    if key in SOCKETS:
        manifest["soket_usulan_xyz_m"]=SOCKETS[key]
    write(folder/"manifest-kandidat.json",manifest)
    write(folder/"hasil-cek.json",results)
    print(key,results["hidup"]["segitiga"],results["bangkai"]["segitiga"],flush=True)


def file_entry(filename,path):
    with path.open("rb") as stream:
        return {"file":filename,"sha256":file_digest(stream,"sha256").hexdigest(),"bytes":path.stat().st_size}


def inventory(folder, exclude=()):
    return [file_entry(p.relative_to(folder).as_posix(),p) for p in sorted(folder.rglob("*"),key=lambda v:v.as_posix())
            if p.is_file() and p.relative_to(folder).as_posix() not in exclude]


def model_paths(folder,manifest):
    target=manifest["recoil"]
    for key in ("aset","bangkai"):
        glb=folder/target[key]
        sidecar=glb.with_suffix(".glb.lua")
        yield glb,"objects3d"
        yield sidecar,"objects3d"
        refs=re.findall(r'tex[12] = "([^"]+)"',sidecar.read_text(encoding="utf-8"))
        assert len(refs)==2,sidecar
        for tex in refs:
            yield folder/target["tekstur"]/tex,"unittextures"


def catalog():
    doc=read(BATCH/"inventaris.json")
    for asset in doc["aset"]:
        path=BATCH/asset["index"]
        if path.suffix==".json":
            yield path.parent,read(path)
    for path in sorted(OUTPUT.glob("*/manifest-kandidat.json")):
        yield path.parent,read(path)


def publish():
    verify=read(OUTPUT/"hasil-uji-batch.json")
    assert verify["lulus"] and verify["aset_hidup"]==verify["bangkai"]==15
    assert verify["berkas_uji"]==inventory(OUTPUT,("hasil-uji-batch.json",))
    path=BATCH/"inventaris.json"
    baseline=path.read_bytes()
    doc=json.loads(baseline)
    assert inventory(BATCH,("inventaris.json",))==doc["files"]
    target=BATCH/"ekspor-recoil"
    assert not target.exists()
    for manifest in OUTPUT.glob("*/manifest-kandidat.json"):
        package=read(manifest)
        source=package["sumber_batch"]
        key=package["kunci"].removesuffix("_f2")
        item,=[a for a in doc["aset"] if a["index"]==source and a.get("root_blender")=="fx2_"+key]
        item["format"]="Blender + GLB + Recoil"
        item["index_recoil"]="ekspor-recoil/"+manifest.relative_to(OUTPUT).as_posix()
        results=read(manifest.with_name("hasil-cek.json"))
        item["segitiga"].update(recoil_hidup=results["hidup"]["segitiga"],recoil_bangkai=results["bangkai"]["segitiga"])
    with TemporaryDirectory(prefix="publikasi-batch-f2-",dir=FACTION) as temp:
        staged=Path(temp)/target.name
        shutil.copytree(OUTPUT,staged)
        assert inventory(staged)==inventory(OUTPUT)
        doc["files"].extend(dict(entry,file=target.name+"/"+entry["file"]) for entry in inventory(staged))
        doc["files"].sort(key=lambda row:row["file"])
        doc["total_bytes"]=sum(row["bytes"] for row in doc["files"])
        idx=staged.parent/"inventaris.json"
        write(idx,doc)
        assert path.read_bytes()==baseline
        staged.rename(target)
        idx.replace(path)
    assert inventory(BATCH,("inventaris.json",))==doc["files"]
    print(len(doc["aset"]),"aset,",len(doc["files"]),"berkas,",doc["total_bytes"],"byte")


if __name__=="__main__":
    import sys
    if sys.argv[1:]==["--publish"]:
        publish()
    else:
        paths=sorted(OUTPUT.glob("*/geometri.json"))
        assert len(paths)==9
        for path in paths:
            prepare(path.parent)
