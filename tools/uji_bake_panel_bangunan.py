"""Capture an A/B contact sheet for the building panel bake in Recoil."""

import argparse
from pathlib import Path
import re
import shutil
import subprocess

from PIL import Image, ImageDraw, ImageFont

from bake_panel_bangunan import BUILDINGS, OUT
from uji_bake_panel_unit import fixture
from uji_visual import ENGINE

VIEWS = {
    "inti-komando": (695, 27), "inti-komando-f2": (835, 30),
    "pabrik-kendaraan": (690, 26), "pabrik-kendaraan-f2": (710, 26),
    "pabrik-robot": (640, 22), "pabrik-robot-f2": (660, 23),
    "gudang": (480, 16), "gudang-f2": (630, 18),
    "gardu": (315, 13), "gardu-f2": (365, 17),
    "menara-pertahanan": (365, 24), "menara-pertahanan-f2": (355, 24),
    "tiang-relay": (325, 29), "tiang-relay-f2": (365, 36),
    "ekstraktor-besi": (565, 56), "pompa-minyak": (320, 16), "radar": (375, 42),
}

UI = '''
-- KEYS --
-- GRID --
-- VIEWS --
local original = Update
local phase, index, started = 0, 1, nil
function Update(...)
    if original then original(...) end
    if Spring.GetGameFrame()<22 or phase==4 then return end
    if phase==0 then
        Spring.SendCommands({"viewspring","togglelos"})
        if not Spring.IsGUIHidden() then Spring.SendCommands("hideinterface") end
        Spring.WarpMouse(260,180)
        -- GPU ASSERTIONS --
        phase,started=1,Spring.GetTimer()
    elseif phase==1 and Spring.DiffTimers(Spring.GetTimer(),started)>.24 then
        local x,z=position(index)
        local setup=views[index]
        local view=Spring.GetCameraState()
        view.px,view.py,view.pz=x,Spring.GetGroundHeight(x,z)+setup[2],z
        view.dist,view.rx,view.ry=setup[1],math.rad(142),math.rad(-34)
        assert(Spring.SetCameraState(view,0))
        phase,started=2,Spring.GetTimer()
    elseif phase==2 and Spring.DiffTimers(Spring.GetTimer(),started)>.95 then
        Spring.Echo("PANEL_BUILDING shot " .. keys[index]:gsub("_","-"))
        Spring.SendCommands("screenshot png")
        phase,started=3,Spring.GetTimer()
    elseif phase==3 and Spring.DiffTimers(Spring.GetTimer(),started)>.66 then
        index=index+1
        if index>#keys then
            phase=4
            Spring.Echo("PANEL_BUILDING complete")
            Spring.SendCommands("quitforce")
        else
            phase=1
            started=Spring.GetTimer()
        end
    end
end
'''

CHECK = '''
        local seen = {}
        for _,id in ipairs(Spring.GetAllUnits()) do
            local i=Spring.GetUnitRulesParam(id,"bake_fixture_index")
            if i then
                local def=Spring.GetUnitDefID(id)
                local tex=assert(gl.TextureInfo("%" .. def .. ":0"))
                assert(tex.xsize==2048 and tex.ysize==2048,keys[i])
                seen[i]=1
            end
        end
        for i=1,#keys do assert(seen[i],keys[i]) end
        Spring.Echo("PANEL_BUILDING 17 GPU atlases 2048 x 2048")
'''


def capture(mode, run):
    if run.exists():
        raise FileExistsError(run)
    view_data = "local views = {"+",".join("{%d,%d}" % VIEWS[key] for key in BUILDINGS)+"}"
    ui = UI.replace("-- VIEWS --",view_data).replace("-- GPU ASSERTIONS --","" if mode=="before" else CHECK)
    fixture(run, "bangunan", stems=BUILDINGS, ui_source=ui)
    game = run/"games/RTSPC.sdd"
    for key in BUILDINGS:
        target = game/"unittextures"/(key+"-tex1.png")
        if mode == "candidate":
            shutil.copy2(OUT/"kandidat"/key/"tex1.png",target)
        elif mode == "before":
            shutil.copy2(OUT/"cadangan-tex1"/target.name,target)
    log=run/"uji.log"
    with log.open("wb") as stream:
        process=subprocess.Popen([ENGINE/"spring.exe","--isolation","--isolation-dir",run,
                                  "--write-dir",run,"--only-local","--window",run/"start.txt"],
                                 cwd=run,stdout=stream,stderr=subprocess.STDOUT)
        try:
            process.wait(timeout=100)
        except subprocess.TimeoutExpired:
            process.terminate()
            process.wait(timeout=8)
    output=log.read_text(encoding="utf8",errors="replace")
    names=re.findall(r"PANEL_BUILDING shot (\S+)",output)
    shots=sorted((run/"screenshots").glob("*.png"))
    assert "LUA_ERRRUN" not in output and "[TexMemPool::AllocRaw] failed" not in output
    assert "PANEL_BUILDING complete" in output
    assert mode=="before" or "17 GPU atlases 2048 x 2048" in output
    assert set(names)==set(BUILDINGS) and len(shots)==len(names)==len(BUILDINGS)
    for name,png in zip(names,shots):
        png.rename(run/(name+".png"))
    print(f"{mode}: {len(shots)} screenshots in {run}",flush=True)


def contact_sheet(before, after):
    fonts=Path("C:/Windows/Fonts")
    heading=ImageFont.truetype(str(fonts/"segoeuib.ttf"),21)
    small=ImageFont.truetype(str(fonts/"segoeui.ttf"),15)
    for faction, count, suffix in (("Fraksi 1 dan bangunan bersama",10,1),("Fraksi 2",7,2)):
        stems=[key for key in BUILDINGS if key.endswith("-f2")== (suffix==2)]
        assert len(stems)==count
        width,height=652,329
        sheet=Image.new("RGB",(3*width,54+((count+2)//3)*height),"#1b2023")
        draw=ImageDraw.Draw(sheet)
        draw.text((16,10),f"{faction} / Detail panel bangunan 2K",font=heading,fill="white")
        for i,key in enumerate(stems):
            x,y=(i%3)*width,(i//3)*height+51
            draw.text((x+15,y),key.removesuffix("-f2").replace("-"," ").title(),font=heading,fill="white")
            for j,(label,folder) in enumerate((("Sebelum",before),("Sesudah",after))):
                im=Image.open(folder/(key+".png")).convert("RGB")
                cx,cy=im.width//2,im.height//2
                px=x+15+j*318
                draw.text((px,y+30),label,font=small,fill="#c6d2d3")
                crop=im.crop((cx-191,cy-217,cx+191,cy+125))
                crop.thumbnail((302,270),Image.Resampling.LANCZOS)
                sheet.paste(crop,(px,y+49))
        sheet.save(OUT/f"fraksi-{suffix}-sebelum-sesudah.jpg",quality=95)


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("mode",choices=("before","candidate","active","sheet"))
    p.add_argument("name")
    args=p.parse_args()
    if args.mode=="sheet":
        contact_sheet(OUT/"sebelum",OUT/args.name)
    else:
        capture(args.mode,OUT/args.name)
