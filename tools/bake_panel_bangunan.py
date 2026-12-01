"""Bake roof seams, access panels, and edge wear onto the active buildings' UVs."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from hashlib import sha256
import json
from pathlib import Path

import numpy as np
from PIL import Image

from bake_panel_unit import GAME, ROOT, SIZE, bake_layers, read_texture, rectangle, uint8

OUT = ROOT / ".cache/bake-panel-bangunan-2k"

# Each entry describes a part and its lowest paintable height, then the
# projection and outline in model metres. Front is +Y.
BUILDINGS = {
    "inti-komando": [
        ("model",4.30,"roof",(-2.9,2.75,-.4,4.11),.072),
        ("model",4.30,"roof",(1.3,-2.44,3.7,-.98),.064),
        ("model",1.0,"right",(-2.9,1.2,-.65,2.42),.045),
    ],
    "pabrik-kendaraan": [
        ("model",6.55,"roof",(-3.8,1.0,-1.4,4.35),.075),
        ("model",6.55,"roof",(1.45,-3.80,3.75,-.66),.075),
        ("model",1.15,"left",(-3.5,1.3,-.6,2.92),.055),
    ],
    "pabrik-robot": [
        ("model",5.40,"roof",(-3.85,.95,-1.36,3.90),.070),
        ("model",5.40,"roof",(-1.08,-4.67,1.36,-2.01),.074),
        ("model",2.05,"right",(-3.85,2.20,-2.18,3.63),.052),
    ],
    "gudang": [
        ("model",3.6,"roof",(-2.4,-3.75,.30,-1.52),.068),
        ("model",.92,"roof",(-4.9,1.46,-3.15,2.47),.045),
        ("model",.92,"right",(-3.39,1.14,-1.23,2.73),.055),
    ],
    "gardu": [
        ("model",2.65,"roof",(-.70,.66,.39,1.16),.042),
        ("model",.82,"right",(-.90,1.13,.69,2.01),.031),
    ],
    "menara-pertahanan": [
        ("turret",5.16,"roof",(-.71,-1.29,.39,-.55),.037),
        ("badan",1.20,"right",(-1.40,1.44,-.38,2.41),.046),
    ],
    "tiang-relay": [
        ("model",1.34,"roof",(.60,1.04,1.22,1.35),.025),
        ("model",1.0,"right",(.80,1.11,1.50,1.57),.025),
    ],
    "ekstraktor-besi": [
        ("model",2.86,"roof",(1.52,.74,2.90,1.93),.047),
        ("model",2.86,"roof",(.82,-2.66,1.77,-1.80),.038),
        ("model",1.4,"right",(-1.84,1.53,-.32,2.44),.043),
    ],
    "pompa-minyak": [
        ("model",.12,"roof",(1.06,.43,1.63,1.56),.038),
        ("model",.12,"roof",(-1.61,-1.89,-1.00,-.61),.038),
        ("pompa_lengan",2.70,"roof",(-.22,-1.29,.20,-.36),.027),
    ],
    "radar": [
        ("parabola",3.85,"front",(1.16,4.96,1.83,6.30),.039),
        ("parabola",3.85,"front",(-1.86,6.36,-1.08,7.83),.042),
        ("badan",.60,"right",(-.38,.91,.47,1.96),.033),
    ],
    "inti-komando-f2": [
        ("badan",4.78,"roof",(-7.43,1.15,-4.26,4.16),.081),
        ("badan",4.78,"roof",(4.10,-4.51,7.00,-1.43),.081),
        ("badan",1.30,"right",(-2.70,1.51,-.22,3.20),.059),
    ],
    "pabrik-kendaraan-f2": [
        ("badan",5.47,"roof",(-6.42,.82,-4.44,4.41),.073),
        ("badan",5.47,"roof",(4.58,-4.77,6.39,-1.18),.073),
        ("badan",1.30,"right",(-3.6,1.44,-1.45,3.1),.052),
    ],
    "pabrik-robot-f2": [
        ("badan",3.65,"roof",(-5.83,2.14,-4.08,4.58),.067),
        ("badan",3.65,"roof",(4.04,-4.71,5.78,-2.08),.066),
        ("badan",1.25,"left",(-2.09,1.57,.43,3.07),.053),
    ],
    "gudang-f2": [
        ("badan",3.5,"roof",(-5.39,-4.39,-3.14,-1.42),.073),
        ("badan",3.5,"roof",(3.08,-4.35,5.46,-1.51),.073),
        ("badan",.96,"right",(-4.25,1.05,-1.65,2.63),.057),
    ],
    "gardu-f2": [
        ("badan",2.74,"roof",(-1.99,.93,-.38,2.09),.052),
        ("badan",2.74,"roof",(.37,-.33,1.92,.51),.048),
        ("badan",.91,"right",(-.13,1.15,1.68,2.22),.041),
    ],
    "menara-pertahanan-f2": [
        ("turret",5.81,"roof",(-.92,-1.48,-.24,-.51),.042),
        ("badan",1.15,"right",(-1.23,1.38,-.45,2.30),.039),
    ],
    "tiang-relay-f2": [
        ("badan",6.9,"roof",(-2.12,-.31,-1.20,.54),.042),
        ("badan",6.9,"roof",(1.15,-.29,2.16,.53),.042),
        ("badan",.90,"right",(-.48,1.09,.54,2.13),.032),
    ],
}


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def job(stem, source, output):
    source_color = source / f"{stem}-tex1.png"
    model = GAME / "objects3d" / f"{stem}.glb"
    color = read_texture(source_color)
    material = read_texture(GAME / "unittextures" / f"{stem}-tex2.png")
    regions, minimum_z = {}, {}
    for part, floor, view, outline, width in BUILDINGS[stem]:
        regions.setdefault(part, {}).setdefault(view, []).append((rectangle(outline),width))
        minimum_z[part] = min(minimum_z.get(part, floor), floor)
    height_scale = 1.5 if stem.startswith(("inti-komando","pabrik","gudang")) else .95
    relief, parts, overlap = bake_layers(stem, regions=regions, minimum_z=minimum_z, relief_scale=height_scale)
    protected = (color[:,:,3] > 0) | (material[:,:,0] > 4) | (material[:,:,3] < 230)
    relief[protected] = 0
    height, gx, gy, groove, wear = relief.transpose(2,0,1)
    selected = (groove > .004) | (wear > .004)
    g, e = groove[selected,None], wear[selected,None]
    old = color[:,:,:3][selected].astype(np.float32)
    dark = old * (1 - .55*g)
    bright = np.maximum(np.array([136,141,136]), old+12)
    after = color.copy()
    after[:,:,:3][selected] = uint8(dark*(1-.26*e) + bright*.26*e)
    assert np.array_equal(color[:,:,3],after[:,:,3])
    assert np.array_equal(color[protected],after[protected])
    groove_pixels = int((groove>.25).sum())
    assert groove_pixels > 80, (stem, groove_pixels)
    target = output/stem
    target.mkdir(parents=True, exist_ok=True)
    tex1 = target/"tex1.png"
    Image.fromarray(after).save(tex1)
    n = np.stack((-gx,-gy,np.ones_like(gx)),axis=2)
    n /= np.sqrt(np.sum(n*n,axis=2,keepdims=True))
    Image.fromarray(uint8((n+1)*127.5)).save(target/"normal.png")
    depth = np.rint(np.clip(.5+height/.035,0,1)*65535).astype(np.uint16)
    Image.fromarray(depth).save(target/"height-detail.png")
    audit = dict(model_sha256=digest(model), asal_sha256=digest(source_color), hasil_sha256=digest(tex1),
                 resolusi=SIZE, texel_celah=groove_pixels, texel_aus=int((wear>.20).sum()),
                 texel_berubah=int(np.count_nonzero(np.any(color!=after,axis=2))),
                 uv_tumpang_tindih_dilindungi=overlap, bagian=dict(parts))
    (target/"cek.json").write_text(json.dumps(audit,indent=2)+"\n",encoding="utf8")
    print(stem, audit["texel_berubah"], groove_pixels, flush=True)
    return stem,audit


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=OUT/"kandidat")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("buildings", nargs="*")
    args=parser.parse_args()
    names=args.buildings or BUILDINGS
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        results=dict(task.result() for task in
                     [pool.submit(job,name,args.source,args.output) for name in names])
    if set(names)==set(BUILDINGS):
        (args.output/"cek-bake.json").write_text(json.dumps(results,indent=2)+"\n",encoding="utf8")


if __name__=="__main__":
    main()
