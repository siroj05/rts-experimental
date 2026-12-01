"""Bake authored panel stencil paths in world space into the living units' Recoil UVs.

Use the pre-bake texture directory as input. The normal and height outputs
describe the added relief. The Recoil tex1 retains the original team mask.
"""
from __future__ import annotations

import argparse
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass
from hashlib import sha256
import json
from pathlib import Path
import re

import numpy as np
from PIL import Image

from impor_medium_tank import load_glb
from impor_unit_fraksi1 import accessor

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game/RTSPC.sdd"
SIZE = 2048
OUT = ROOT / ".cache/bake-panel-2k-todos"


@dataclass(frozen=True)
class Panel:
    part: str
    view: str
    bounds: tuple[float, float, float, float]
    width: float


def roof(part, bounds, width=.021):
    return Panel(part, "roof", bounds, width)


def front(part, bounds, width=.013):
    return Panel(part, "front", bounds, width)


# Bounds in metres, in the existing model's +Y-forward reference pose.
# Access covers on the highest visible plate, away from team strips and optics.
PANELS = {
    "artileri-ringan": [roof("badan", (-.95, 1.06, -.44, 1.84)), roof("badan", (.44, 1.06, .95, 1.84))],
    "heavy-tank": [roof("badan", (-1.21, 1.73, -.30, 2.78)), roof("turret", (.41,-2.13,1.05,-1.35))],
    "medium-tank": [roof("model", (.38,1.48,.96,2.26)),roof("turret",(-.86,-.96,-.34,-.33))],
    "medium-tank-destroyer": [roof("badan", (.84,.10,1.38,1.22)),roof("badan",(-1.22,-2.30,-.44,-1.55))],
    "pengintai": [roof("badan", (-.48,1.17,.41,1.95),.017),roof("badan",(.21,-2.18,.67,-1.54),.016)],
    "robot-infanteri": [roof("badan",(-.21,-.19,.17,.03),.012),front("badan",(-.26,1.14,.23,1.39),.011)],
    "robot-insinyur": [roof("atas",(.115,-.100,.289,.218),.013)],
    "robot-roket": [roof("badan",(-.21,-.30,.24,.23),.016),front("badan",(-.24,.83,.22,1.18),.016),
                    roof("turret",(-.57,-.26,-.34,.36),.020),roof("turret",(.34,-.26,.57,.36),.020)],
    "tank-ringan": [roof("badan",(-.64,1.14,.45,1.73),.017),roof("turret",(.13,-1.10,.67,-.47),.017)],
    "artileri-ringan-f2": [roof("badan",(.67,1.23,1.39,2.24)),roof("badan",(-1.33,-2.48,-.46,-1.49))],
    "heavy-tank-f2": [roof("badan",(-1.12,1.87,-.33,2.54)),roof("turret",(.78,-2.28,1.66,-1.24),.025)],
    "medium-tank-f2": [roof("badan",(-1.48,1.91,-.61,3.05)),roof("turret",(.45,-1.86,1.03,-.88))],
    "medium-tank-destroyer-f2": [roof("badan",(.82,.49,1.47,1.60)),roof("badan",(-1.17,-2.86,-.38,-1.81))],
    "pengintai-f2": [roof("badan",(-.78,1.10,.31,1.98)),roof("badan",(-1.34,-1.73,-.74,-.77),.019)],
    "robot-infanteri-f2": [roof("badan",(-.25,-.23,.20,.01),.012),front("badan",(-.24,1.06,.24,1.34),.011)],
    "tank-insinyur-f2": [roof("badan",(-1.14,.32,-.40,1.55)),roof("badan",(.46,-1.72,1.24,-.64))],
    "robot-roket-f2": [roof("turret",(-.28,-.22,.25,.17),.014),front("badan",(-.29,1.02,.27,1.30),.013)],
}

VEHICLE_SIDES = {
    "artileri-ringan": ("badan", -1.2, 1.0, .69, 1.28),
    "heavy-tank": ("badan", -1.7, 1.1, .86, 1.61),
    "medium-tank": ("model", -1.55,.89,.79,1.30),
    "medium-tank-destroyer": ("badan",-1.34,.84,.88,1.55),
    "pengintai": ("badan",-1.24,.64,.73,1.37),
    "tank-ringan": ("badan",-1.03,.66,.69,1.13),
    "artileri-ringan-f2": ("badan",-1.43,1.10,.95,1.56),
    "heavy-tank-f2": ("badan",-1.75,1.22,1.02,1.72),
    "medium-tank-f2": ("badan",-1.77,1.02,.94,1.66),
    "medium-tank-destroyer-f2": ("badan",-1.61,1.02,1.00,1.64),
    "pengintai-f2": ("badan",-1.27,.72,1.09,1.76),
    "tank-insinyur-f2": ("badan",-1.28,1.12,1.02,1.74),
}

APPROVED = "tank-ringan-f2"
STEMS = (*PANELS, APPROVED)
VIEW = {"roof": ((0,1), 2, 1), "front": ((0,2), 1, 1),
        "right": ((1,2), 0, 1), "left": ((1,2), 0, -1)}


def rectangle(bounds):
    x,y,u,v = bounds
    c = min(u-x,v-y)*.17
    points = ((x+c,y),(u-c,y),(u,y+c),(u,v-c),(u-c,v),(x+c,v),(x,v-c),(x,y+c))
    return np.array((*points,points[0]))


def distance(points, paths):
    values=np.full(len(points),1.0)
    for path in paths:
        for a,b in zip(path[:-1],path[1:]):
            axis=b-a
            t=np.clip(((points-a)*axis).sum(axis=1)/(axis@axis),0,1)
            values=np.minimum(values,np.linalg.norm(points-a-t[:,None]*axis,axis=1))
    return values


def geometry(stem, model_path=None):
    gltf, blob = load_glb(model_path or GAME/"objects3d"/(stem+".glb"))
    def read(i,parent):
        node=gltf["nodes"][i]
        assert not {"matrix","rotation","scale"} & node.keys(), node
        origin=parent+node.get("translation",(0,0,0))
        name=node["name"]
        if "mesh" in node and not re.fullmatch(r"track_(kiri|kanan)_\d+",name):
            for mesh in gltf["meshes"][node["mesh"]]["primitives"]:
                arrays=mesh["attributes"]
                vertices=(accessor(gltf,blob,arrays["POSITION"])+origin)/8.
                coords=accessor(gltf,blob,arrays["TEXCOORD_0"]).astype(np.float64)
                indices=accessor(gltf,blob,mesh["indices"]).reshape(-1,3)
                yield name,vertices[indices],coords[indices]
        for child in node.get("children",()):
            yield from read(child,origin)
    entries=gltf["scenes"][gltf["scene"]]["nodes"]
    return list(x for i in entries for x in read(i,np.zeros(3)))


def raster(tri, size):
    pixels=tri*size
    lower=np.maximum(0,np.floor(pixels.min(axis=0)).astype(int))
    upper=np.minimum(size,np.ceil(pixels.max(axis=0)).astype(int))
    if np.any(lower>=upper):
        return
    d=(tri[1:]-tri[0]).T
    a,b,c,d=d.ravel()
    det=a*d-b*c
    if abs(det)<1e-12:
        return
    inverse=np.array([[d,-b],[-c,a]])/det
    y,x=np.mgrid[lower[1]:upper[1],lower[0]:upper[0]]
    sx,sy=(x+.5)/size-tri[0,0],(y+.5)/size-tri[0,1]
    u=sx*inverse[0,0]+sy*inverse[0,1]
    v=sx*inverse[1,0]+sy*inverse[1,1]
    mask=(u>=0)&(v>=0)&(u+v<1)
    if mask.any():
        return y[mask],x[mask],np.column_stack((u[mask],v[mask])),inverse


def visible_surface(xyz, view):
    axes,depth,sign=VIEW[view]
    positions=xyz[:,:,axes]
    lo=positions.min(axis=(0,1))-.03
    d=max(np.ptp(positions[:,:,0]),np.ptp(positions[:,:,1]))+.06
    resolution=max(96,round(95*d))
    height=np.full((resolution,resolution),-np.inf,np.float32)
    for tri,coord in zip(xyz,(positions-lo)/d):
        cut=raster(coord,resolution)
        if cut:
            y,x,w,_=cut
            z=sign*(tri[0,depth]+w@(tri[1:,depth]-tri[0,depth]))
            height[y,x]=np.maximum(height[y,x],z)
    def visible(points):
        indices=np.clip(np.floor((points[:,axes]-lo)*resolution/d).astype(int),0,resolution-1)
        x,y=indices.T
        return points[:,depth]*sign>=height[y,x]-.039
    return visible


def plate_edges(xyz, profile):
    """Long upper bevel edges for sparse wear, welded across exact material splits."""
    top_floor=xyz[:,:,2].min()+.46*np.ptp(xyz[:,:,2])
    links={}
    cross=np.cross(xyz[:,1]-xyz[:,0],xyz[:,2]-xyz[:,0])
    normals=cross/np.maximum(np.linalg.norm(cross,axis=1,keepdims=True),1e-10)
    for tri,n in zip(xyz,normals):
        for a,b in zip(tri,np.roll(tri,1,axis=0)):
            l=np.linalg.norm(b-a)
            if l<(.105 if profile=="vehicle" else .045) or min(a[2],b[2])<top_floor:
                continue
            key=tuple(sorted(tuple(t) for t in np.rint(np.vstack((a,b))*10000).astype(int)))
            links.setdefault(key,[]).append((a,b,n))
    edges=[]
    for items in links.values():
        if len(items)!=2:
            continue
        a,b,n=items[0]
        other=items[1][2]
        dot=n@other
        if .18<dot<.946 and max(n[2],other[2])>.52 and min(n[2],other[2])>-.1:
            edges.append(np.vstack((a,b)))
    return edges


def detail_layers(points, authored, edges, scale):
    pattern=.74+.17*np.sin(points@[13.1,19.5,11.3])+.09*np.sin(points@[49.3,63.1,31.3])
    cavity=np.zeros(len(points))
    lip=np.zeros(len(points))
    for axes,paths,width in authored:
        d=distance(points[:,axes],paths)
        cavity=np.maximum(cavity,np.exp(-np.square(d/width)))
        lip=np.maximum(lip,np.exp(-np.square((d-1.8*width)/(.63*width))))
    edge=np.exp(-np.square(distance(points,edges)/(.026*scale))) if edges else np.zeros(len(points))
    wear=np.maximum(.6*lip,.77*edge)*pattern
    h=scale*(-.0046*cavity+.0014*lip+.00072*edge*pattern)
    return h,cavity,wear


def features(stem, name):
    found={}
    for panel in PANELS[stem]:
        if panel.part==name:
            found.setdefault(panel.view,[]).append((rectangle(panel.bounds),panel.width))
    spec=VEHICLE_SIDES.get(stem)
    if spec and name==spec[0]:
        _,a,b,low,high=spec
        seams=[(np.array([[y,low],[y,(low+high)*.55],[y+.10,high]]),.018) for y in (a,b)]
        found.update(left=seams,right=seams)
    return found


def bake_layers(stem, model_path=None, *, regions=None, minimum_z=None, relief_scale=None):
    geometry_data = geometry(stem, model_path)
    used=np.zeros((SIZE,SIZE),np.uint16)
    layers=np.zeros((SIZE,SIZE,5),np.float32)
    if regions is None:
        regions = {p.part: features(stem,p.part) for p in PANELS[stem]}
    minimum_z = minimum_z or {}
    placed=Counter()
    scale=relief_scale if relief_scale is not None else (.55 if stem.startswith("robot") else 1.0)
    for name,xyz,uv in geometry_data:
        group_features = regions.get(name,{})
        if group_features:
            lookup={direction:visible_surface(xyz,direction) for direction in group_features}
            edges=plate_edges(xyz,"robot" if scale<1 else "vehicle")
        else:
            edges=[]
        for corners,chart in zip(xyz,uv):
            cut=raster(chart,SIZE)
            if cut is None:
                continue
            y,x,w,inverse=cut
            used[y,x]+=1
            if not group_features:
                continue
            lower=corners.min(axis=0)
            upper=corners.max(axis=0)
            if upper[2] < minimum_z.get(name, -np.inf):
                continue
            tangent_delta=corners[1:]-corners[0]
            n=np.cross(*tangent_delta)
            n/=max(1e-10,np.linalg.norm(n))
            chosen={}
            for direction,paths in group_features.items():
                axes,depth,sign=VIEW[direction]
                if sign*n[depth]<(.43 if direction=="roof" else .66):
                    continue
                for path,width in paths:
                    if (path.min(0)-width*4 > upper[list(axes)]).any() or (path.max(0)+width*4 < lower[list(axes)]).any():
                        continue
                    chosen.setdefault(direction,[]).append((path,width))
            near_edges=[edge for edge in edges if not ((edge.min(axis=0)>upper+.07).any() or (edge.max(axis=0)<lower-.07).any())]
            if not chosen and not near_edges:
                continue
            points=corners[0]+w@tangent_delta
            # Top and side bakes only touch their outward visible plate.
            above_floor=points[:,2] >= minimum_z.get(name, -np.inf)
            for direction,paths in chosen.items():
                axes=VIEW[direction][0]
                selected=lookup[direction](points) & above_floor
                marks=np.where(selected)[0]
                if not len(marks):
                    continue
                targets=points[marks]
                author=[(axes,[path],width) for path,width in paths]
                write_layer(y[marks],x[marks],targets,author,near_edges,scale,inverse,tangent_delta,layers)
            if near_edges:
                write_layer(y[above_floor],x[above_floor],points[above_floor],[],near_edges,scale,inverse,tangent_delta,layers)
            placed[name]+=len(points)
    layers[used>1]=0
    occupancy=used>0
    for _ in range(4):
        old=occupancy.copy()
        for dv,du in ((0,1),(1,0),(0,-1),(-1,0)):
            y,x=np.nonzero((~occupancy)&np.roll(old,(dv,du),axis=(0,1)))
            keep=(y-dv>=0)&(y-dv<SIZE)&(x-du>=0)&(x-du<SIZE)
            y,x=y[keep],x[keep]
            layers[y,x]=layers[y-dv,x-du]
            occupancy[y,x]=True
    return layers, placed, int((used>1).sum())


def write_layer(y,x,p,author,edges,scale,inverse,delta,layers):
    height,groove,wear=detail_layers(p,author,edges,scale)
    valid=(groove>.004)|(wear>.004)|(np.abs(height)>.00002)
    y,x,p=y[valid],x[valid],p[valid]
    if not len(p):
        return
    tangent,bitangent=inverse.T@delta
    tangent/=max(np.linalg.norm(tangent),1e-9)
    bitangent-=tangent*(tangent@bitangent)
    # Texture arrays are top-down. The tangent frame uses +V up.
    bitangent/= -max(np.linalg.norm(bitangent),1e-9)
    h=height[valid]
    g,w=groove[valid],wear[valid]
    new=np.maximum(g,w)
    old=np.maximum(layers[y,x,3],layers[y,x,4])
    better=new>old
    y,x,p=y[better],x[better],p[better]
    if not len(p):
        return
    def derivative(axis):
        step=axis*.004
        return (detail_layers(p+step,author,edges,scale)[0]-
                detail_layers(p-step,author,edges,scale)[0])/.008
    layers[y,x]=np.column_stack((h[better],derivative(tangent),derivative(bitangent),g[better],w[better]))


def read_texture(path,size=SIZE):
    with Image.open(path) as img:
        original=img.convert("RGBA")
        if original.size==(size,size):
            return np.array(original)
        color=original.convert("RGB").resize((size,size),Image.Resampling.BICUBIC)
        alpha=original.getchannel("A").resize((size,size),Image.Resampling.BILINEAR)
        color.putalpha(alpha)
        return np.array(color)


def uint8(values):
    return np.rint(np.clip(values,0,255)).astype(np.uint8)


def write_textures(stem, source, approved, out):
    model_file=GAME/"objects3d"/(stem+".glb")
    if stem=="robot-insinyur" and (source/(stem+".glb")).is_file():
        model_file=source/(stem+".glb")
    path=source/(stem+"-tex1.png")
    base=read_texture(path)
    out.mkdir(parents=True,exist_ok=True)
    if stem==APPROVED:
        with Image.open(approved/"tex1.png") as image:
            rgba=np.array(image.convert("RGBA"))
        assert rgba.shape==base.shape and np.array_equal(base[:,:,3],rgba[:,:,3])
        assert np.array_equal(base[base[:,:,3]>0],rgba[base[:,:,3]>0])
        for channel in ("normal","height-detail"):
            (out/(channel+".png")).write_bytes((approved/(channel+".png")).read_bytes())
        changed=np.any(base!=rgba,axis=2)
        count={"texel_berubah":int(changed.sum()),"bake":"approved candidate"}
    else:
        tex2_path=GAME/"unittextures"/(stem+"-tex2.png")
        if stem=="robot-insinyur" and (source/(stem+"-tex2.png")).is_file():
            tex2_path=source/(stem+"-tex2.png")
        tex2=read_texture(tex2_path)
        model_path=None
        remap=None
        if stem=="robot-insinyur":
            from uv_panel_robot_insinyur import remap_roof
            model_path=out/(stem+".glb")
            remap=remap_roof(model_file,model_path,GAME,base,tex2,SIZE,raster)
            Image.fromarray(tex2).save(out/"tex2.png")
        layers,parts,overlap=bake_layers(stem,model_path)
        protected=(base[:,:,3]>0)|(tex2[:,:,0]>4)|(tex2[:,:,3]<230)
        layers[protected]=0
        h,gx,gy,groove,wear=layers.transpose(2,0,1)
        changed=(groove>.004)|(wear>.004)
        rgb=base[:,:,:3][changed].astype(np.float32)
        g,e=groove[changed,None],wear[changed,None]
        # Baked cavity contrast survives at RTS zoom with the stock Recoil material.
        dark=rgb*(1-.54*g)
        edge=np.maximum(np.array([145,147,140]),rgb+16)
        color=dark*(1-.28*e)+edge*.28*e
        rgba=base.copy()
        rgba[:,:,:3][changed]=uint8(color)
        assert np.array_equal(rgba[protected],base[protected])
        assert (groove>.25).sum()>80,(stem,int((groove>.25).sum()))
        n=np.stack((-gx,-gy,np.ones_like(gx)),axis=2)
        n/=np.sqrt(np.sum(n*n,axis=2,keepdims=True))
        Image.fromarray(uint8((n+1)*127.5)).save(out/"normal.png")
        depth=np.rint(np.clip(.5+h/.024,0,1)*65535).astype(np.uint16)
        Image.fromarray(depth).save(out/"height-detail.png")
        count={"texel_berubah":int(np.count_nonzero(np.any(base!=rgba,axis=2))),
               "texel_celah":int((groove>.25).sum()),"texel_aus":int((wear>.20).sum()),
               "uv_tumpang_tindih_dilindungi":overlap,"bagian":dict(parts)}
        if remap:
            count.update(uv_atap=remap,model_hasil_sha256=sha256(model_path.read_bytes()).hexdigest())
    assert np.array_equal(base[:,:,3],rgba[:,:,3])
    assert count["texel_berubah"]>300,(stem,count)
    live=out/"tex1.png"
    Image.fromarray(rgba).save(live)
    count.update(asal_sha256=sha256(path.read_bytes()).hexdigest(),model_sha256=sha256(model_file.read_bytes()).hexdigest(),
                 hasil_sha256=sha256(live.read_bytes()).hexdigest(), resolusi=SIZE)
    (out/"cek.json").write_text(json.dumps(count,indent=2)+"\n",encoding="utf8")
    print(stem,count["texel_berubah"],count.get("texel_celah","approved"),flush=True)
    return stem,count


def call(args):
    return write_textures(*args)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source",type=Path,required=True)
    parser.add_argument("--approved",type=Path,default=ROOT/".cache/uji-bake-panel-tank-ringan-f2/tekstur")
    parser.add_argument("--output",type=Path,default=OUT/"kandidat")
    parser.add_argument("--jobs",type=int,default=2)
    parser.add_argument("units",nargs="*")
    parsed=parser.parse_args()
    stems=parsed.units or STEMS
    assert set(stems)<=set(STEMS)
    args=[(stem,parsed.source,parsed.approved,parsed.output/stem) for stem in stems]
    with ProcessPoolExecutor(max_workers=parsed.jobs) as workers:
        result=dict(workers.map(call,args))
    if len(stems)==len(STEMS):
        (parsed.output/"cek-bake.json").write_text(json.dumps(result,indent=2)+"\n",encoding="utf8")

if __name__=="__main__":
    main()
