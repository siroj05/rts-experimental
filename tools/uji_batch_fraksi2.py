"""Uji aset hidup dan bangkai Fraksi 2 dalam satu salinan grafis Recoil."""

from pathlib import Path
import re
import shutil
import sys
from tempfile import TemporaryDirectory

from PIL import Image, ImageDraw

import impor_unit_fraksi1 as recoil
import siapkan_batch_fraksi2 as batch
import uji_visual


RUN = "fraksi-2-batch"
MODELS = (
    ("scout_tank", "pengintai", "Scout Tank", 430, 272),
    ("medium_tank_f2", "medium_tank", "Medium Tank", 495, 272),
    ("heavy_tank_f2", "medium_tank", "Heavy Tank", 570, 272),
    ("tank_ringan_f2", "tank_ringan", "Light Tank", 430, 350),
    ("tank_insinyur_f2", "robot_insinyur", "Engineer Tank", 495, 350),
    ("medium_tank_destroyer_f2", "medium_tank_destroyer", "Medium Tank Destroyer", 570, 350),
    ("robot_infanteri_f2", "robot_infanteri", "Infantry Robot", 437, 495),
    ("robot_roket_f2", "robot_roket", "Rocket Robot", 503, 495),
    ("menara_pertahanan_f2", "menara_pertahanan", "Defense Tower", 572, 520),
    ("inti_komando_f2", "inti_komando", "Command Core", 410, 755),
    ("pabrik_kendaraan_f2", "pabrik_kendaraan", "Vehicle Factory", 610, 755),
    ("pabrik_robot_f2", "pabrik_robot", "Robot Factory", 785, 755),
)
SHOTS = (
    (100, "tank", 500, 311, 250),
    (205, "robot-menara", 502, 505, 185),
    (312, "bangunan", 595, 813, 430),
    (480, "pintu-terbuka", 704, 762, 247),
    (600, "bangkai", 530, 1320, 315),
    (720, "pintu-tertutup", 704, 762, 247),
)


def copy_checked(source, path):
    if path.exists():
        assert path.read_bytes() == source.read_bytes(), path
    else:
        shutil.copy2(source, path)


def read_parts(path):
    document, _ = recoil.load_glb(path)
    return sorted(node["name"] for node in document["nodes"])


def add_fixture(game):
    definitions = game / "gamedata"
    packages = {m["kunci"]: (p, m) for p, m in batch.catalog()}
    records, rigs = [], []
    for i, (key, template, title, x, z) in enumerate(MODELS):
        folder, manifest = packages[key]
        target = manifest["recoil"]
        for source, category in batch.model_paths(folder, manifest):
            copy_checked(source, game / category / source.name)
        script = manifest.get("skrip_game", "unit_fraksi1.lua").split("/")[-1]
        if "skrip_unit" in target:
            source = folder / target["skrip_unit"]
            script = source.name
            copy_checked(source, game / "scripts" / script)
        if "pintu" in target:
            source = folder / target["pintu"]
            copy_checked(source, definitions / source.name)
        if "rig" in target:
            source = folder / target["rig"]
            if key == "tank_insinyur_f2":
                copy_checked(source, definitions / source.name)
            row = source.read_text(encoding="utf-8").strip()
            assert row.startswith("return {") and row.endswith("}"), source
            rigs.append(f"    {key} = {row.removeprefix('return ')},\n")
        exp = sorted(read_parts(folder / target["aset"]))
        records.append(dict(kunci=key, template=template, nama=title, x=x, z=z, tim=i % 3,
                            bx=370+(i%5)*78, bz=1240+(i//5)*78, script=script,
                            aset=Path(target["aset"]).name, bangkai=Path(target["bangkai"]).name, bagian=exp))

    (definitions / "uji_batch_fraksi2.lua").write_text("return " + recoil.lua(records) + "\n", encoding="utf-8")
    rig = definitions / "rig_fraksi1.lua"
    code = rig.read_text(encoding="utf-8")
    assert code.startswith("return {")
    rig.write_text(code.replace("return {\n", "return {\n" + "".join(rigs), 1), encoding="utf-8")
    defs = definitions / "defs.lua"
    code = defs.read_text(encoding="utf-8")
    point = "return {\n    unitdefs = units"
    assert code.count(point) == 1
    defs.write_text(code.replace(point, """
for _, r in ipairs(VFS.Include("gamedata/uji_batch_fraksi2.lua")) do
    local def = {}
    for k, v in pairs(assert(units[r.template])) do def[k] = v end
    def.name, def.objectname, def.script = r.nama, r.aset, r.script
    def.corpse = r.kunci .. "_bangkai"
    def.levelGround, def.maxSlope = false, 90
    def.canAttack, def.weapons, def.buildOptions = false, {}, {}
    def.customParams, def.customparams = {}, nil
    def.activateWhenBuilt, def.onoffable = false, false
    units[r.kunci] = def
    wrecks[def.corpse] = {name = r.nama .. " Wreck", object = r.bangkai, blocking = false,
        footprintx = 1, footprintz = 1, metal = 30, damage = 150, reclaimable = true}
end
""" + point), encoding="utf-8")
    animation = game / "scripts/unit_fraksi1.lua"
    code = animation.read_text(encoding="utf-8")
    phase = "        side.phase = nextPhase"
    assert code.count(phase) == 1
    animation.write_text(code.replace(phase, phase + "\n        if GG.BatchF2Track then GG.BatchF2Track(unitID) end"),
                         encoding="utf-8")
    source = Path(__file__).with_suffix(".lua")
    shutil.copy2(source, game / "LuaRules/Gadgets/uji_batch_fraksi2.lua")


def run():
    with TemporaryDirectory(prefix="batch-fraksi-2-", dir=batch.REPO/".cache") as directory:
        work = Path(directory)
        game = work / "RTSPC.sdd"
        shutil.copytree(batch.GAME, game)
        add_fixture(game)
        start = (batch.REPO / "uji/bukit-1v1.txt").read_text(encoding="ascii")
        start = start.replace("lawanuji=1", "lawanuji=0")
        start = start.replace("[ALLYTEAM0]", """
        [TEAM2]{TeamLeader=0;AllyTeam=1;RgbColor=1 0.74 0.18;StartPosX=1650;StartPosZ=1350;}
        [AI1]{Name=Visual Team;ShortName=NullAI;Version=0.1;Team=2;Host=0;}
        [ALLYTEAM0]""")
        script = work / "start.txt"
        script.write_text(start, encoding="ascii")
        hook = work / "visual.lua"
        hook.write_text("SHOTS = " + recoil.lua([dict(f=f,nama=n,target="titik",x=x,z=z,jarak=d)
                                                for f,n,x,z,d in SHOTS]), encoding="utf-8")
        uji_visual.GAME = game
        sys.argv = [sys.argv[0], str(script), RUN, "--hook", str(hook), "--lebar", "1280", "--tinggi", "720",
                    "--spectator", "--batas", "145", "--cfg", "UnitIconDist=1000", "TextureMemPoolSize=1024"]
        assert uji_visual.main() == 0

    scratch = batch.REPO / ".cache/uji-visual" / RUN
    log = (scratch / "uji.log").read_text(encoding="utf-8",errors="replace")
    assert "VISUAL, SELESAI" in log and f"BATCH_F2, PASS, {len(MODELS)}, {len(MODELS)}" in log
    assert not re.search(r"(?im)^.*(?:\[error\]| Error:|could not load model|failed to load texture).*$", log), scratch
    spawned = re.findall(r"BATCH_F2, ASET, (\w+), (\d+)", log)
    assert sorted(name for name, _ in spawned) == sorted(row[0] for row in MODELS)
    for metric in ("JALAN", "TRACK", "SOKET", "PINTU_BUKA", "PINTU_TUTUP"):
        assert "BATCH_F2, " + metric in log
    report = batch.OUTPUT / "uji-recoil"
    report.mkdir(exist_ok=True)
    lines = [line for line in log.splitlines() if "BATCH_F2," in line or "VISUAL," in line]
    (report/"uji.log").write_text("\n".join(lines)+"\n", encoding="utf-8")
    shots = sorted(scratch.glob("shot-*.png"))
    assert len(shots) == len(SHOTS)
    sheet = Image.new("RGB", (1280,1146), (16,22,23))
    draw = ImageDraw.Draw(sheet)
    for i, shot in enumerate(shots):
        shutil.copy2(shot, report / shot.name)
        with Image.open(shot) as pic:
            x,y=(i%2)*640,(i//2)*382
            sheet.paste(pic.resize((640,360),Image.Resampling.LANCZOS),(x,y))
            draw.text((x+10,y+364),SHOTS[i][1].replace("-"," ").title(),fill="white")
    sheet.save(report/"barisan-recoil.jpg",quality=92)
    batch.write(batch.OUTPUT/"hasil-uji-batch.json",
                dict(lulus=True,aset_hidup=len(MODELS),bangkai=len(MODELS),warna_tim=["biru","merah","kuning"],
                     aset_teruji=[dict(kunci=k,bagian=int(n)) for k,n in spawned],
                     berkas_uji=batch.inventory(batch.OUTPUT,("hasil-uji-batch.json",))))


if __name__ == "__main__":
    run()
