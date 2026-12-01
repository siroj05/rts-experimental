"""Build the Verdant Ridge colour candidate from the approved terrain."""
from hashlib import sha256
import json, os, re, shutil, struct, subprocess
from zipfile import ZIP_DEFLATED, ZipFile

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from buat_punggung_hijau import DEPTH, HIGH, IRON, LOW, PACKAGES, ROOT, STEM, WIDTH, fields, forest, smooth

OUT = ROOT / ".cache/warna-verdant-ridge"
ORIGINAL = ROOT / "maps" / f"{STEM}.sdz"
SMF = f"maps/{STEM}.smf"
SMT = f"maps/{STEM}.smt"


def palette(source, target):
    z, x = np.ogrid[:769,:1025]
    altitude, _, cliffs, sand, _, _ = fields(x,z)
    woods = Image.new("L",(1024,768))
    draw = ImageDraw.Draw(woods)
    for x,z,_,_ in forest():
        x,z = x/8,z/8
        draw.ellipse((x-4,z-4,x+4,z+4),fill=255)
    woods = woods.filter(ImageFilter.GaussianBlur(12))

    maps = [Image.fromarray(a.astype(np.float32)) for a in (altitude,cliffs,sand)]
    rng = np.random.default_rng(16409)
    variation = [Image.fromarray(rng.integers(0,256,(n*3//4,n),dtype="uint8")) for n in (64,256,1024)]
    output = Image.new("RGB",(WIDTH,DEPTH))
    x = np.arange(WIDTH)[None,:]
    for row in range(0,DEPTH,96):
        end = min(row+96,DEPTH)
        z = np.arange(row,end)[:,None]

        def band(im, method):
            box = (0,row/DEPTH*im.height,im.width,end/DEPTH*im.height)
            return np.asarray(im.resize((WIDTH,end-row),method,box),dtype=np.float32)

        height, cliff, sediment = (band(im,Image.Resampling.BILINEAR) for im in maps)
        broad, medium, fine = (band(im,Image.Resampling.BICUBIC)/255-.5 for im in variation)
        sandy = smooth((sediment+medium*.24+fine*.16-.10)/.8)
        rocky = smooth((cliff+medium*.08+fine*.05-.09)/.44)
        forest_weight = smooth(band(woods,Image.Resampling.BILINEAR)/107)
        bright = smooth((broad*.55+medium*.21+.16*np.cos(x/420-z/287)+.07)/.34)
        grass = np.array([10.,14.,6.])+bright[...,None]*np.array([16.,10.,5.])
        grass += forest_weight[...,None]*np.array([-17.,-15.,-4.])
        delta = grass*((1-sandy)*(1-rocky)*smooth((height+.25)/1.4))[...,None]
        delta += (sandy*(1-rocky))[...,None]*np.array([12.,9.,4.])
        delta += rocky[...,None]*np.array([-2.,0.,3.])
        for px,pz in IRON:
            if row-42 < pz < end+42:
                ore = smooth((35+fine*16-np.hypot(x-px,z-pz))/21)
                delta *= 1-ore[...,None]
        old = np.array(source.crop((0,row,WIDTH,end)),dtype=np.float32)
        output.paste(Image.fromarray(np.rint(np.clip(old+delta,0,255)).astype(np.uint8)),(0,row))
    output.save(target)


def tile_slice(data):
    header = struct.unpack_from("<16s7i2f7i",data)
    w,h = header[3:5]
    start = header[12]
    count,tiles = struct.unpack_from("<ii",data,start)
    assert count==1 and tiles>0
    marker = data.index(b"\0",start+12)
    assert data[start+12:marker]==(STEM+".smt").encode("ascii")
    return slice(start,marker+1+4*(w//4)*(h//4))


def lighting(info):
    values = {
        "bladeColor":"0.40, 0.48, 0.29",
        "groundAmbientColor":"0.33, 0.36, 0.42",
        "groundDiffuseColor":"1.00, 0.97, 0.90",
    }
    for key,value in values.items():
        info, count = re.subn(rf"({key}\s*=\s*\{{)[^}}]+",rf"\g<1>{value}",info)
        assert count==1,key
    return info


def build():
    work = OUT/"kompilasi"
    (work/"resources").mkdir(parents=True,exist_ok=True)
    base = ROOT/".cache"/STEM
    with Image.open(base/"warna.bmp") as image:
        assert image.size==(WIDTH,DEPTH)
        palette(image,work/"warna.bmp")
    compiler = PACKAGES["PyMapConv"]
    for name in ("tinggi.raw","tipe.bmp","besi.bmp","pohon.lua","rumput.bmp","minimap.bmp"):
        shutil.copy2(base/name,work/name)
    for name in ("nvdxt.exe","resources/geovent.bmp"):
        shutil.copy2(compiler/name,work/name)
    env = {k:v for k,v in os.environ.items() if k.casefold()!="nodefaultcurrentdirectoryinexepath"}
    log = work/"kompilasi.log"
    with log.open("wb") as stream:
        subprocess.run([compiler/"pymapconv.exe","-t","warna.bmp","-a","tinggi.raw","-y","tipe.bmp","-m","besi.bmp",
                        "-k","pohon.lua","-r","rumput.bmp","-p","minimap.bmp","-o",STEM+".smf",
                        "-n",str(LOW),"-x",str(HIGH),"-q","1"],
                       cwd=work,stdout=stream,stderr=subprocess.STDOUT,env=env,timeout=420,
                       creationflags=subprocess.CREATE_NO_WINDOW)
    assert "All Done!" in log.read_text(errors="replace"),log
    pack(work)


def pack(work):
    with ZipFile(ORIGINAL) as archive:
        start = archive.read(SMF)
        previous_smt = archive.read(SMT)
        config = archive.read("mapinfo.lua").decode("utf8")
    baked = (work/(STEM+".smf")).read_bytes()
    a,b = tile_slice(start),tile_slice(baked)
    new_tiles = baked[b]
    new_smt = (work/(STEM+".smt")).read_bytes()
    assert len(start[a])==len(new_tiles) and previous_smt!=new_smt
    # Keep the original SMF except the tiled colour index.
    final = start[:a.start]+new_tiles+start[a.stop:]
    assert final[:a.start]==start[:a.start] and final[a.stop:]==start[a.stop:]
    with ZipFile(OUT/ORIGINAL.name,"w",ZIP_DEFLATED) as archive:
        archive.writestr("mapinfo.lua",lighting(config))
        archive.writestr(SMF,final)
        archive.writestr(SMT,new_smt)
    (OUT/"cek.json").write_text(json.dumps({
        "ukuran":[WIDTH,DEPTH],"sha256_arsip_asli":sha256(ORIGINAL.read_bytes()).hexdigest(),
        "sha256_map_diluar_indeks_tile":sha256(start[:a.start]+start[a.stop:]).hexdigest(),
        "rentang_indeks_tile":[a.start,a.stop]},indent=2)+"\n",encoding="utf8")
    print(OUT/ORIGINAL.name,flush=True)


if __name__=="__main__":
    build()
