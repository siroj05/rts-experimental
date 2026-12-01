"""Buat kandidat atlas loreng gelap Fraksi 1 dari model Recoil aktif."""

from hashlib import sha256
import json
from pathlib import Path
import re
import struct

import numpy as np
from PIL import Image

from impor_unit_fraksi1 import GAME, ROOT, SOURCE, accessor, load_glb

OUTPUT = ROOT / ".cache/kandidat/fraksi-1/kamuflase-loreng-gelap"
STEMS = ("heavy-tank","medium-tank","medium-tank-destroyer","tank-ringan","pengintai",
         "artileri-ringan","robot-insinyur","robot-infanteri","robot-roket")
PHASE = re.compile(r"track_(?:kiri|kanan)_\d+$")
LIMITS = ((-2.8,2.8),(-3.55,3.55))
RAMP = [(0,"98896a"),(.042,"9c8e70"),(.077,"4e5d4d"),(.24,"46564a"),(.415,"4d5e4b"),
        (.449,"9b8c6d"),(.529,"9c8d6d"),(.565,"76544a"),(.77,"684a42"),(.915,"76554a"),
        (.951,"9d8d6f"),(1,"98896a")]
STOPS = [p for p,_ in RAMP]
COLORS = np.array([[int(c[i:i+2],16) for i in (0,2,4)] for _,c in RAMP],dtype="f4")


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def noise(position):
    """Interpolate repeatable values on a 3D grid for the paint distortion."""
    cell = np.floor(position).astype("i4")
    rel = position-cell
    ease = rel*rel*(3-2*rel)
    total = np.zeros(len(cell),dtype="f4")
    for x,y,z in np.ndindex(2,2,2):
        corner = cell+[x,y,z]
        h = corner[:,0].astype("u4")*np.uint32(1597334677)
        h ^= corner[:,1].astype("u4")*np.uint32(3812015801)
        h ^= corner[:,2].astype("u4")*np.uint32(2798796415)
        h ^= h>>np.uint32(13)
        h *= np.uint32(2246822519)
        h ^= h>>np.uint32(16)
        coeff = np.prod(np.where((x,y,z),ease,1-ease),axis=1)
        total += coeff*((h & np.uint32(65535))/65535.)
    return total


def paint(position, original, density=1.):
    position = np.asarray(position,dtype="f4")*density
    along = position[:,0]*.31+position[:,1]+position[:,2]*.28
    warp = noise(position*np.array((1.06,.84,1.89),dtype="f4"))
    warp = .75*warp+.25*noise(position*np.float32(2.1))
    grain = noise(position*np.float32(22.))
    phase = ((along+(warp-.5)*1.48)*.56+(grain-.5)*.052)%1.
    ramp = np.column_stack([np.interp(phase,STOPS,COLORS[:,i]) for i in range(3)])
    stains = noise(position*np.array((15.,15.,2.1),dtype="f4"))
    luma = original @ np.array((.213,.715,.072),dtype="f4")
    detail = np.clip(.93+(luma-106.)/390.,.66,1.18)
    ground = np.clip((.75-position[:,2]/density)*.15,0,.10)
    return np.clip((ramp*(.86+.22*stains[:,None])*detail[:,None])*(1-ground[:,None]) +
                   ground[:,None]*np.array((115.,101.,81.)),0,255)


def parts(gltf,blob):
    def visit(index,parent):
        node = gltf["nodes"][index]
        assert not ({"rotation","scale","matrix"} & node.keys())
        origin = parent + node.get("translation",(0.,0.,0.))
        if "mesh" in node:
            for prim in gltf["meshes"][node["mesh"]]["primitives"]:
                fields = prim["attributes"]
                yield (node["name"],origin,(accessor(gltf,blob,fields["POSITION"])+origin)/8.,
                       accessor(gltf,blob,fields["TEXCOORD_0"]),
                       accessor(gltf,blob,prim["indices"]).reshape((-1,3)),fields["TEXCOORD_0"])
        for child in node.get("children",()):
            yield from visit(child,origin)
    for root in gltf["scenes"][gltf["scene"]]["nodes"]:
        yield from visit(root,np.zeros(3,dtype="f4"))


def weight(part):
    if part.startswith(("track_","piston_")) or part.endswith(("telapak","_tim")):
        return 0.
    if part.startswith("roda_"):
        return .32
    if part=="laras":
        return .72
    return 1.


def map_surface(sections,width,height):
    surface = np.zeros((height,width,3),dtype="f4")
    priority = np.zeros((height,width),dtype="f4")
    # Paint islands on large armor plates take priority when UV edges share pixels.
    for name,_,positions,uv,triangles,_ in sorted(sections,key=lambda t:weight(t[0]),reverse=True):
        strength = weight(name)
        if not strength:
            continue
        uv = uv*np.array((width,height),dtype="f4")
        for corners in triangles:
            a,b,c = uv[corners]
            ab,ac = b-a,c-a
            det = ab[0]*ac[1]-ab[1]*ac[0]
            if abs(det)<1e-7:
                continue
            x0,y0 = np.maximum(0,np.floor(np.minimum(np.minimum(a,b),c)).astype(int))
            x1,y1 = np.minimum((width,height),np.ceil(np.maximum(np.maximum(a,b),c)).astype(int))
            if x1<=x0 or y1<=y0:
                continue
            py,px = np.ogrid[y0:y1,x0:x1]
            dx,dy = px+.5-a[0],py+.5-a[1]
            s = (dx*ac[1]-dy*ac[0])/det
            t = (ab[0]*dy-ab[1]*dx)/det
            local = priority[y0:y1,x0:x1]
            fill = (s>=-1.e-5)&(t>=-1.e-5)&(s+t<=1.00001)&(local<strength)
            if fill.any():
                pa,pb,pc = positions[corners]
                surface[y0:y1,x0:x1][fill] = pa+s[fill,None]*(pb-pa)+t[fill,None]*(pc-pa)
                local[fill] = strength
    # Extend chart samples a few pixels for bilinear filtering and LOD edge coverage.
    for _ in range(4):
        empty = priority==0.
        for yd,xd,ys,xs in ((slice(None,-1),slice(None),slice(1,None),slice(None)),
                             (slice(1,None),slice(None),slice(None,-1),slice(None)),
                             (slice(None),slice(None,-1),slice(None),slice(1,None)),
                             (slice(None),slice(1,None),slice(None),slice(None,-1))):
            fill = empty[yd,xd]&(priority[ys,xs]>0.)
            surface[yd,xd][fill] = surface[ys,xs][fill]
            priority[yd,xd][fill] = priority[ys,xs][fill]
            empty[yd,xd][fill] = False
    return surface,priority


def read_texture(stem,n):
    path = GAME/"unittextures"/f"{stem}-tex{n}.png"
    with Image.open(path) as image:
        array = np.array(image.convert("RGBA"))
    return path,array


def reskin(stem,sections,base,shade):
    height,width = base.shape[:2]
    surface,priority = map_surface(sections,width,height)
    keep = (base[...,3]>0)|(shade[...,0]>0)|(shade[...,3]==0)
    luma = base[...,:3] @ np.array((.213,.715,.072),dtype="f4")
    # Preserve dark gaps and bright markings, including highlights baked into the texture.
    gate = np.clip((luma-35.)/37.,0.,1.)*np.clip((236.-luma)/50.,0.,1.)
    priority *= gate
    mask = (priority>.025)&~keep
    old = base[mask,:3].astype("f4")
    paint_density = 1.85 if stem.startswith("robot-") else 1.
    color = paint(surface[mask],old,paint_density)
    result = base.copy()
    strength = priority[mask,None]
    result[mask,:3] = np.rint(old+(color-old)*strength).astype("u1")
    assert np.array_equal(result[...,3],base[...,3]) and np.array_equal(result[keep],base[keep])
    return result, int(np.count_nonzero(np.any(result[...,:3]!=base[...,:3],axis=2)))


def project_engineer(world):
    point = np.column_stack((world[:,0]+.155*world[:,2],world[:,1]+.285*world[:,2]))
    offset = np.array([pair[0] for pair in LIMITS])
    span = np.array([b-a for a,b in LIMITS])
    normalized = (point-offset)/span
    assert (normalized.min()>=0.) and (normalized.max()<=1.)
    return normalized


def engineer_uv(uv,world,recolor):
    slots = np.floor(uv*3).astype(int)
    selected = (slots[:,1]==0)&(slots[:,0]<2)
    result = uv.copy()
    if selected.any():
        inset = .027+.946*project_engineer(world[selected]) if recolor else np.array((.5,.009))
        result[selected] = (slots[selected]+inset)/3.
    return result


def write_glb(path,gltf,blob):
    chunk = json.dumps(gltf,separators=(",",":")).encode()
    chunk += b" "*(-len(chunk)%4)
    header = struct.pack("<4sII",b"glTF",2,28+len(chunk)+len(blob))
    path.write_bytes(header+struct.pack("<I4s",len(chunk),b"JSON")+chunk+
                     struct.pack("<I4s",len(blob),b"BIN\0")+blob)


def candidate_model(source,gltf,blob,sections):
    path = OUTPUT/"objects3d"/source.name
    path.parent.mkdir(parents=True,exist_ok=True)
    write_glb(path,gltf,blob)
    for old,new in zip(sections,parts(*load_glb(path)),strict=True):
        assert old[0]==new[0] and np.array_equal(old[1],new[1]) and np.array_equal(old[2],new[2])
        assert np.array_equal(old[4],new[4])
    return path


def load_lod(stem):
    loddir = GAME/"objects3d/lod"
    key = stem.replace("-","_")
    row = re.search(rf"{key}\s*=\s*\{{parts\s*=\s*\{{([^}}]+)\}},\s*vertices\s*=\s*(\d+)",
                    (loddir/"index.lua").read_text(encoding="utf-8")).groups()
    roles = re.findall(r'"([^"]+)"',row[0])
    input_lod = loddir/f"{stem}.bin"
    lod = bytearray(input_lod.read_bytes())
    lod_vertices = np.frombuffer(lod,dtype="<f4",count=int(row[1])*9).reshape(-1,9)
    return roles,lod,lod_vertices,input_lod


def save_lod(path,lod,lod_vertices,before,input_lod):
    assert np.array_equal(lod_vertices[:,:6],before[:,:6]) and np.array_equal(lod_vertices[:,8],before[:,8])
    assert lod[lod_vertices.nbytes:]==input_lod.read_bytes()[lod_vertices.nbytes:]
    output = path.parent/"lod"/input_lod.name
    output.parent.mkdir(exist_ok=True)
    output.write_bytes(lod)
    return output


def engineer(stem,source,sections,gltf,binary,base,shade):
    assert base.shape[:2]==(48,48)
    blob = bytearray(binary)
    pivots = {name:pivot for name,pivot,*_ in sections}
    for name,_,world,uv,_,index in sections:
        recolor = weight(name)>0. and not name.startswith("roda_")
        accessor(gltf,blob,index)[:] = engineer_uv(uv,world,recolor)
    path = candidate_model(source,gltf,blob,sections)
    roles,lod,lod_vertices,input_lod = load_lod(stem)
    before = lod_vertices.copy()
    for i,name in enumerate(roles):
        recolor = weight(name)>0. and not name.startswith("roda_")
        mask = lod_vertices[:,8]==i
        original = lod_vertices[mask,6:8]*[1,-1]+[0,1]
        world = (lod_vertices[mask,:3][:,(0,2,1)]*[-1,1,1]+pivots[name])/8.
        lod_vertices[mask,6:8] = engineer_uv(original,world,recolor)*[1,-1]+[0,1]
    output_lod = save_lod(path,lod,lod_vertices,before,input_lod)

    side = 512
    size = side*3
    base_large = np.asarray(Image.fromarray(base).resize((size,size),Image.Resampling.NEAREST)).copy()
    shade_large = np.asarray(Image.fromarray(shade).resize((size,size),Image.Resampling.NEAREST))
    y,x = np.mgrid[0:side,0:side]
    ux = np.clip(((x.ravel()+.5)/side-.027)/.946,0,1)
    uy = np.clip(((y.ravel()+.5)/side-.027)/.946,0,1)
    u = LIMITS[0][0]+ux*(LIMITS[0][1]-LIMITS[0][0])
    v = LIMITS[1][0]+uy*(LIMITS[1][1]-LIMITS[1][0])
    pos = np.column_stack((u,v,np.zeros(len(u))))
    for i in (0,1):
        old = np.tile(base[4,i*16+4,:3],(len(u),1))
        base_large[:side,i*side:(i+1)*side,:3] = np.rint(paint(pos,old,1.22)).astype("u1").reshape(side,side,3)
        base_large[:10,i*side:(i+1)*side,:3] = old[0]
    assert np.array_equal(base_large[side:],np.asarray(Image.fromarray(base).resize((size,size),0))[side:])
    output_texture = OUTPUT/"unittextures"/f"{stem}-tex2.png"
    Image.fromarray(shade_large,"RGBA").save(output_texture)
    return base_large,side*side*2,(path,output_lod,output_texture)


def archived_destroyer_uv(archive):
    gltf,blob = load_glb(archive)
    root = next(node["name"] for node in gltf["nodes"] if node["name"].endswith("_ekspor"))
    prefix = root.removesuffix("ekspor")
    parts = {}
    for node in gltf["nodes"]:
        if "mesh" not in node:
            continue
        uv0,uv_assigned,faces = [],[],[]
        end = 0
        for prim in gltf["meshes"][node["mesh"]]["primitives"]:
            slot = prim["material"]
            material = gltf["materials"][slot]
            texture = material["pbrMetallicRoughness"].get("baseColorTexture",{})
            attrs = prim["attributes"]
            uv_old = accessor(gltf,blob,attrs["TEXCOORD_0"])
            # The archived LOD wheels retain a single UV set.
            uv_new = accessor(gltf,blob,attrs.get(f"TEXCOORD_{texture.get('texCoord',0)}",attrs["TEXCOORD_0"]))
            offset = np.array((slot%2*512+4,slot//2*512+4))
            uv0.append((uv_old*504+offset)/1024)
            uv_assigned.append((uv_new*504+offset)/1024)
            faces.append(accessor(gltf,blob,prim["indices"]).reshape(-1)+end)
            end += len(uv_old)
        parts[node["name"].removeprefix(prefix)] = tuple(np.concatenate(groups) for groups in (uv0,uv_assigned,faces))
    return parts


def destroyer_uv(stem,source,sections,gltf,binary):
    archive = SOURCE/"medium_tank_destroyer/fx1_tank_medium_destroyer.glb"
    archive_lod = archive.with_name(archive.stem+"_lod1.glb")
    originals = archived_destroyer_uv(archive)
    patched = bytearray(binary)
    for name,_,_,current,_,index in sections:
        role = name.rsplit("_",1)[0] if PHASE.fullmatch(name) else name
        old,new,_ = originals[role]
        assert np.allclose(current,old,atol=2.e-7),name
        accessor(gltf,patched,index)[:] = new
    model = candidate_model(source,gltf,patched,sections)
    lod_inputs = archived_destroyer_uv(archive_lod)
    roles,lod,vertices,input_lod = load_lod(stem)
    before = vertices.copy()
    for i,name in enumerate(roles):
        role = name.rsplit("_",1)[0] if PHASE.fullmatch(name) else name
        old,new,indices = lod_inputs[role]
        used = np.unique(indices)
        pick = vertices[:,8]==i
        assert np.allclose(vertices[pick,6:8],old[used]*[1,-1]+[0,1],atol=2.e-7),name
        vertices[pick,6:8] = new[used]*[1,-1]+[0,1]
    return (model,save_lod(model,lod,vertices,before,input_lod))


def main():
    output_textures = OUTPUT/"unittextures"
    output_textures.mkdir(parents=True,exist_ok=True)
    report = {}
    for stem in STEMS:
        src = GAME/"objects3d"/f"{stem}.glb"
        src1,base = read_texture(stem,1)
        src2,shade = read_texture(stem,2)
        model,blob = load_glb(src)
        sections = list(parts(model,blob))
        entries = []
        if stem=="robot-insinyur":
            new,changed,entries = engineer(stem,src,sections,model,blob,base,shade)
        else:
            if stem=="medium-tank-destroyer":
                entries = destroyer_uv(stem,src,sections,model,blob)
                sections = list(parts(*load_glb(entries[0])))
            neutral = [part for part in sections if not PHASE.fullmatch(part[0])]
            new,changed = reskin(stem,neutral,base,shade)
        assert changed>1000,stem
        target = output_textures/src1.name
        Image.fromarray(new,"RGBA").save(target)
        hashes = {str(p.relative_to(OUTPUT)):digest(p) for p in (target,*entries)}
        report[stem] = {"px_diubah":changed,"ukuran":list(new.shape[1::-1]),"file":hashes,
                        "sumber_sha256":{str(p.relative_to(GAME)):digest(p) for p in (src,src1,src2)}}
        print(stem,report[stem]["ukuran"],changed,flush=True)
    (OUTPUT/"audit.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")


if __name__=="__main__":
    main()
