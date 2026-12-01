"""Capture picture pairs of the 18 living models at the same Recoil camera positions."""
from pathlib import Path
import re
import shutil
import subprocess
import sys

from bake_panel_unit import STEMS, OUT
from uji_visual import ROOT, ENGINE, GAME

GRID = """
local function position(i)
    return Game.mapSizeX * (1 + (i-1)%5)/6, Game.mapSizeZ * (1 + math.floor((i-1)/5))/5
end
"""

GADGET = """
function gadget:GetInfo()
    return {name="Panel Bake Fixture", enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return end
-- KEYS --
-- GRID --
function gadget:GameFrame(frame)
    if frame~=7 then return end
    for i,key in ipairs(keys) do
        local x,z=position(i)
        local id=assert(Spring.CreateUnit(key,x,Spring.GetGroundHeight(x,z),z,0,(i-1)%2))
        Spring.SetUnitRulesParam(id,"bake_fixture_index",i,{public=true})
        Spring.SetUnitNeutral(id,true)
        Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{0},0)
    end
    Spring.Echo("BAKE18 | fixtures " .. #keys)
end
"""

UI = """
-- KEYS --
-- GRID --
local original = Update
local phase, index, started = 0, 1, nil
function Update(...)
    if original then original(...) end
    if Spring.GetGameFrame()<20 or phase==4 then return end
    if phase==0 then
        Spring.SendCommands({"viewspring","togglelos"})
        if not Spring.IsGUIHidden() then Spring.SendCommands("hideinterface") end
        Spring.WarpMouse(260,180)
        phase,started=1,Spring.GetTimer()
    elseif phase==1 and Spring.DiffTimers(Spring.GetTimer(),started)>.23 then
        local x,z=position(index)
        local key=keys[index]
        local view=Spring.GetCameraState()
        local robot=key:sub(1,5)=="robot"
        view.px,view.py,view.pz=x,Spring.GetGroundHeight(x,z),z
        view.dist=robot and 222 or 340
        view.rx,view.ry=math.rad(142),math.rad(-32)
        assert(Spring.SetCameraState(view,0))
        phase,started=2,Spring.GetTimer()
    elseif phase==2 and Spring.DiffTimers(Spring.GetTimer(),started)>.71 then
        local x,z=position(index)
        local h=Spring.GetGroundHeight(x,z)
        local sx,sy=Spring.WorldToScreenCoords(x,h+6,z)
        Spring.Echo(string.format("BAKE18 | shot %s %.2f %.2f",
            keys[index]:gsub("_","-"),sx,sy))
        Spring.SendCommands("screenshot png")
        phase,started=3,Spring.GetTimer()
    elseif phase==3 and Spring.DiffTimers(Spring.GetTimer(),started)>.54 then
        index=index+1
        if index>#keys then
            phase=4
            Spring.Echo("BAKE18 | DONE")
            Spring.SendCommands("quitforce")
        else
            phase=1
            started=Spring.GetTimer()
        end
    end
end
"""


def fixture(run, variant, *, stems=STEMS, ui_source=UI):
    keys="local keys = {"+",".join(f'"{s.replace("-","_")}"' for s in stems)+"}"
    def expand(text):
        return text.replace("-- KEYS --",keys).replace("-- GRID --",GRID)
    for folder in ("base","fonts","AI/Interfaces","AI/Skirmish/NullAI"):
        shutil.copytree(ENGINE/folder,run/folder)
    maps=run/"maps"
    maps.mkdir()
    central=[p for p in (ROOT/"maps").glob("*.sdz") if "central" in p.name.lower() or "bukit" in p.name.lower()]
    assert len(central)==1,central
    shutil.copy2(central[0],maps)
    game = run/"games/RTSPC.sdd"
    shutil.copytree(GAME,game)
    if variant.startswith("sesudah"):
        for stem in STEMS:
            candidate=OUT/"kandidat"/stem
            shutil.copy2(candidate/"tex1.png",game/"unittextures"/(stem+"-tex1.png"))
            if (candidate/"tex2.png").exists():
                shutil.copy2(candidate/"tex2.png",game/"unittextures"/(stem+"-tex2.png"))
                shutil.copy2(candidate/(stem+".glb"),game/"objects3d"/(stem+".glb"))
    gadgets=game/"LuaRules/Gadgets"
    for file in ("mulai_skenario.lua","deathmatch.lua"):
        (gadgets/file).unlink(missing_ok=True)
    (gadgets/"uji_bake_panel.lua").write_text(expand(GADGET),encoding="ascii")
    ui=ui_source
    if variant.startswith("aktif-lod"):
        index=STEMS.index("robot-insinyur")+1
        ui=ui.replace("0, 1, nil",f"0, {index}, nil")
        ui=ui.replace("if index>#keys then",f"if index>{index} then")
        ui=ui.replace("view.dist=robot and 222 or 340","view.dist=760")
        ui=ui.replace('        Spring.WarpMouse(260,180)',"""
        Spring.WarpMouse(260,180)
        local units=Spring.GetAllUnits()
        assert(#units==#keys)
        for _, unit in ipairs(units) do
            local id=Spring.GetUnitDefID(unit)
            local texture=assert(gl.TextureInfo("%" .. id .. ":0"))
            assert(texture.xsize==2048 and texture.ysize==2048, tostring(id))
        end
        Spring.Echo("BAKE18 | 18 GPU albedo atlases 2048 x 2048")""")
        ui=ui.replace('        Spring.SendCommands("screenshot png")',"""
        for _,id in ipairs(Spring.GetAllUnits()) do
            if keys[Spring.GetUnitRulesParam(id,"bake_fixture_index")]=="robot_insinyur" then
                assert(Spring.GetUnitEngineDrawMask(id)%2==0, "Expected LOD main pass")
                Spring.Echo("BAKE18 | Engineer Bot LOD main pass active")
            end
        end
        Spring.SendCommands("screenshot png")""")
    with (game/"LuaUI/main.lua").open("a",encoding="utf8") as f:
        f.write("\n"+expand(ui))
    start=(ROOT/"uji/bukit-1v1.txt").read_text(encoding="utf8")
    start=start.replace("lawanuji=1","lawanuji=0").replace("Team=0;Spectator=0","Team=0;Spectator=1")
    (run/"start.txt").write_text(start,encoding="ascii")
    defaults=(ROOT/"config/windows-defaults.cfg").read_text(encoding="utf8")
    pool=re.search(r"(?m)^TextureMemPoolSize\s*=\s*(\d+)",defaults).group(1)
    (run/"springsettings.cfg").write_text(
        "Fullscreen=0\nXResolutionWindowed=1920\nYResolutionWindowed=1080\n"
        f"WindowPosX=8\nWindowPosY=8\nWindowBorderless=1\nVSync=0\nTextureMemPoolSize={pool}\n"
        f"UnitIconDist=300\nRTSPCUnitLOD={int(variant.startswith('aktif-lod'))}\nShowClock=0\nShowPlayerInfo=0\n"
        "HardwareCursor=1\nWindowedEdgeMove=0\nFullscreenEdgeMove=0\nCamSpringLockCardinalDirections=0\n",
        encoding="ascii")


def capture(variant):
    run=OUT/variant
    if not run.exists():
        fixture(run,variant)
    with (run/"uji.log").open("wb") as log:
        p=subprocess.Popen([ENGINE/"spring.exe","--isolation","--isolation-dir",run,
                            "--write-dir",run,"--only-local","--window",run/"start.txt"],
                           cwd=run,stdout=log,stderr=subprocess.STDOUT)
        try:
            p.wait(timeout=110)
        except subprocess.TimeoutExpired:
            p.terminate()
            p.wait(timeout=8)
    log=(run/"uji.log").read_text(encoding="utf8",errors="replace")
    names=re.findall(r"BAKE18 \| shot (\S+)",log)
    shots=sorted((run/"screenshots").glob("*.png"))
    assert "LUA_ERRRUN" not in log and "[TexMemPool::AllocRaw] failed" not in log and "BAKE18 | DONE" in log,(run,len(shots))
    if variant.startswith("aktif-lod"):
        assert "18 GPU albedo atlases" in log and "LOD main pass active" in log
    expected=1 if variant.startswith("aktif-lod") else len(STEMS)
    assert len(names)==len(shots)==expected,(run,len(names),len(shots))
    for name,picture in zip(names,shots):
        picture.rename(run/(name+".png"))
    print(variant,len(shots),"screenshots",flush=True)

if __name__=="__main__":
    capture(sys.argv[1])
