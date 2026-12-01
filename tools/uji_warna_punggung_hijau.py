"""Capture matching scenes with the original and candidate Verdant Ridge map."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess

from PIL import Image, ImageDraw, ImageFont

from buat_warna_punggung_hijau import OUT, ORIGINAL, ROOT
from uji_visual import ENGINE, GAME

CAMERAS = [
    ("padang","Padang terbuka",3980,2160,1230,55),
    ("sungai","Sungai dan tebing",3760,3070,1660,58),
    ("markas","Rumput di dekat markas",1075,2280,660,55),
    ("jauh","Tampak jauh",4050,3070,7310,78),
]

UI = '''
local old=Update
local views= -- CAMERAS --
local phase,index,timer=0,1,nil
function Update(...)
    if old then old(...) end
    if Spring.GetGameFrame()<24 or phase==4 then return end
    if phase==0 then
        Spring.SendCommands({"viewspring","togglelos"})
        if not Spring.IsGUIHidden() then Spring.SendCommands("hideinterface") end
        Spring.WarpMouse(220,190)
        phase,timer=1,Spring.GetTimer()
    elseif phase==1 and Spring.DiffTimers(Spring.GetTimer(),timer)>.28 then
        local name,x,z,d,angle=unpack(views[index])
        local c=Spring.GetCameraState()
        assert(c.name=="spring")
        c.px,c.py,c.pz=x,Spring.GetGroundHeight(x,z),z
        c.dist,c.rx,c.ry=d,math.rad(90+angle),math.rad(-19)
        assert(Spring.SetCameraState(c,0))
        phase,timer=2,Spring.GetTimer()
    elseif phase==2 and Spring.DiffTimers(Spring.GetTimer(),timer)>1.18 then
        local x,y,z=Spring.GetCameraPosition()
        Spring.Echo(string.format("WARNA_RIDGE %s %.1f %.1f %.1f",views[index][1],x,y,z))
        Spring.SendCommands("screenshot png")
        phase,timer=3,Spring.GetTimer()
    elseif phase==3 and Spring.DiffTimers(Spring.GetTimer(),timer)>.85 then
        index=index+1
        if index>#views then
            phase=4
            Spring.Echo("WARNA_RIDGE selesai")
            Spring.SendCommands("quitforce")
        else
            phase,timer=1,Spring.GetTimer()
        end
    end
end
'''


def capture(mode):
    run=OUT/mode
    run.mkdir(parents=True)
    for folder in ("base","fonts","AI/Interfaces","AI/Skirmish/NullAI"):
        shutil.copytree(ENGINE/folder,run/folder)
    (run/"maps").mkdir()
    archive = ORIGINAL if mode=="sebelum" else OUT/ORIGINAL.name
    shutil.copy2(archive,run/"maps")
    game=run/"games/RTSPC.sdd"
    shutil.copytree(GAME,game)
    (game/"LuaRules/Gadgets/lawan_skenario.lua").unlink(missing_ok=True)
    cameras="{"+",".join('{"%s",%d,%d,%d,%d}' % (n,x,z,d,a) for n,_,x,z,d,a in CAMERAS)+"}"
    with (game/"LuaUI/main.lua").open("a",encoding="utf8") as script:
        script.write("\n"+UI.replace("-- CAMERAS --",cameras))
    start=(GAME/"gamedata/skenario/hijau-start.txt").read_text(encoding="utf8")
    start=start.replace("Spectator=0","Spectator=1")
    (run/"start.txt").write_text(start,encoding="ascii")
    (run/"springsettings.cfg").write_text(
        "Fullscreen=0\nXResolutionWindowed=1600\nYResolutionWindowed=900\n"
        "WindowPosX=24\nWindowPosY=24\nWindowBorderless=1\nVSync=0\n"
        "TextureMemPoolSize=1536\nHardwareCursor=1\nWindowedEdgeMove=0\nFullscreenEdgeMove=0\n"
        "CamSpringLockCardinalDirections=0\nShowClock=0\nShowPlayerInfo=0\n",
        encoding="ascii")
    log=run/"uji.log"
    with log.open("wb") as stream:
        process=subprocess.Popen([ENGINE/"spring.exe","--isolation","--isolation-dir",run,"--write-dir",run,
                                  "--only-local","--window",run/"start.txt"],cwd=run,
                                 stdout=stream,stderr=subprocess.STDOUT)
        try:
            process.wait(timeout=90)
        except subprocess.TimeoutExpired:
            process.terminate()
            process.wait(timeout=8)
    result=log.read_text(encoding="utf8",errors="replace")
    assert "WARNA_RIDGE selesai" in result and "LUA_ERRRUN" not in result,log
    assert "[TexMemPool::AllocRaw] failed" not in result,log
    names=re.findall(r"WARNA_RIDGE (\S+) [-\d.]+ [-\d.]+ [-\d.]+",result)
    photos=sorted((run/"screenshots").glob("*.png"))
    assert len(names)==len(photos)==len(CAMERAS),(names,len(photos))
    for name,photo in zip(names,photos):
        photo.rename(run/(name+".png"))
    print(mode,len(photos),"screenshots",flush=True)


def sheet():
    reports=[(OUT/version/"uji.log").read_text(encoding="utf8",errors="replace") for version in ("sebelum","sesudah")]
    coords=r"WARNA_RIDGE (\S+ [-\d.]+ [-\d.]+ [-\d.]+)"
    assert re.findall(coords,reports[0])==re.findall(coords,reports[1]),"camera mismatch"
    image=Image.new("RGB",(1620,108+len(CAMERAS)*497),"#171b1e")
    draw=ImageDraw.Draw(image)
    fontroot=Path("C:/Windows/Fonts")
    title=ImageFont.truetype(str(fontroot/"segoeuib.ttf"),25)
    body=ImageFont.truetype(str(fontroot/"segoeui.ttf"),18)
    draw.text((15,12),"Verdant Ridge / Uji palet rumput di Recoil",font=title,fill="white")
    draw.text((15,57),"Sebelum",font=title,fill="white")
    draw.text((823,57),"Kandidat",font=title,fill="white")
    for i,(key,label,*_) in enumerate(CAMERAS):
        y=102+i*497
        draw.text((15,y),label,font=body,fill="#c9d0d2")
        for x,mode in ((15,"sebelum"),(823,"sesudah")):
            with Image.open(OUT/mode/(key+".png")) as shot:
                copy=shot.convert("RGB")
                copy.thumbnail((782,456),Image.Resampling.LANCZOS)
                image.paste(copy,(x,y+32))
    target=OUT/"banding-verdant-ridge.jpg"
    image.save(target,quality=94)
    print(target)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode",choices=("sebelum","sesudah","sheet"))
    mode=parser.parse_args().mode
    if mode=="sheet":
        sheet()
    else:
        capture(mode)
