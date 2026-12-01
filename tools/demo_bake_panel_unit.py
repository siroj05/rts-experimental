"""Open a local bake review with the game roster patrolling on Central Hill."""
import argparse
import subprocess
from uuid import uuid4

from uji_bake_panel_unit import ENGINE, OUT, fixture

PATROL = '''
local units = {}
local directions = {{0,-1},{1,0},{-1,0},{0,1}}
local function patrolTarget(unit,x,z)
    local def = Spring.GetUnitDefID(unit)
    for _,distance in ipairs({125,85,56}) do
        for _,v in ipairs(directions) do
            local valid = true
            for j=1,5 do
                local px,pz=x+v[1]*distance*j/5,z+v[2]*distance*j/5
                if not Spring.TestMoveOrder(def,px,Spring.GetGroundHeight(px,pz),pz,0,0,0,true,true,true) then
                    valid = false
                    break
                end
            end
            if valid then return x+v[1]*distance,z+v[2]*distance end
        end
    end
    return x,z-56
end

function gadget:GameFrame(frame)
    if frame==7 then
        for _,unit in ipairs(Spring.GetAllUnits()) do
            local i=Spring.GetUnitRulesParam(unit,"bake_fixture_index")
            if i then
                local x,y,z=Spring.GetUnitPosition(unit)
                local tx,tz=patrolTarget(unit,x,z)
                local ty=Spring.GetGroundHeight(tx,tz)
                units[#units+1]={id=unit,x=x,z=z,index=i}
                Spring.GiveOrderToUnit(unit,CMD.PATROL,{tx,ty,tz},0)
                Spring.GiveOrderToUnit(unit,CMD.PATROL,{x,y,z},{"shift"})
            end
        end
        assert(#units==#keys)
    elseif frame==190 then
        local count=0
        for _,row in ipairs(units) do
            local x,_,z=Spring.GetUnitPosition(row.id)
            local travelled=math.sqrt((x-row.x)^2+(z-row.z)^2)/8
            if travelled>.25 then count=count+1 end
            Spring.Echo(string.format("PANEL_MOVE %s %.2f m from start",keys[row.index],travelled))
        end
        Spring.Echo(string.format("PANEL_DEMO %d/%d patrolling units moved",count,#units))
    end
end
'''

UI = '''
local originalUpdate = Update
local initialised = false
local steps = {{frame=31, index=18, distance=240, label="Light Tank F2"},
               {frame=112, index=12, distance=350, label="Medium Tank F2"},
               {frame=195, index=7, distance=245, label="Engineer Bot F1"},
               {frame=290, index=7, distance=770, label="Engineer Bot F1 / LOD"}}
local step = 1
local current
local verifying = -- VERIFY --
local didCapture, didScreenshot
local function frameCamera()
    for _,unit in ipairs(Spring.GetAllUnits()) do
        if Spring.GetUnitRulesParam(unit,"bake_fixture_index")==current.index then
            local x,y,z=Spring.GetUnitViewPosition(unit)
            if not x then return end
            local view=Spring.GetCameraState()
            view.px,view.py,view.pz=x,y,z
            view.dist=current.distance
            view.rx,view.ry=math.rad(142),math.rad(-28)
            Spring.SetCameraState(view,0)
            if verifying and current.distance==770 and not didCapture and Spring.GetGameFrame()>=current.frame+22 then
                assert(Spring.GetUnitEngineDrawMask(unit)%2==0,"Engineer Bot LOD didn't activate")
                didCapture=true
                Spring.Echo("PANEL_DEMO Engineer Bot LOD verified")
            end
            return
        end
    end
end

function Update(...)
    if originalUpdate then originalUpdate(...) end
    local frame=Spring.GetGameFrame()
    if frame<20 then return end
    if not initialised then
        initialised=true
        Spring.SendCommands({"viewspring","togglelos"})
        Spring.WarpMouse(260,180)
        return
    end
    local nextStep=steps[step]
    if nextStep and frame>=nextStep.frame then
        current=nextStep
        didCapture=false
        didScreenshot=false
        step=step+1
        Spring.Echo("PANEL_DEMO "..current.label)
    end
    if current and frame<current.frame+65 then
        frameCamera()
        if verifying and not didScreenshot and frame>=current.frame+36 then
            didScreenshot=true
            Spring.SendCommands("screenshot png")
        end
    end
    if verifying and frame>=365 then
        Spring.Echo("PANEL_DEMO complete")
        Spring.SendCommands("quitforce")
    end
end
'''


def prepare(run, verify):
    fixture(run, "demo")
    game = run / "games/RTSPC.sdd"
    gadget = game / "LuaRules/Gadgets/uji_bake_panel.lua"
    source = gadget.read_text(encoding="ascii")
    # Keep the fixture's roster and spawner. Replace its frame dispatcher.
    source = source.replace("function gadget:GameFrame(frame)", "local function spawn(frame)", 1)
    source = source.replace("    return Game.mapSizeX *", """    -- Move the two middle spawns away from the impassable faces of the hill.
    if i==8 then return Game.mapSizeX*.22,Game.mapSizeZ*.47 end
    if i==13 then return Game.mapSizeX*.78,Game.mapSizeZ*.55 end
    return Game.mapSizeX *""", 1)
    patrol = PATROL.replace("if frame==7 then", "if frame==7 then\n        spawn(frame)", 1)
    gadget.write_text(source + patrol, encoding="ascii")

    ui = game / "LuaUI/main.lua"
    active = ui.read_text(encoding="utf8").split("local function position(i)", 1)[0]
    # The static fixture starts its appendix with the roster, followed by position().
    active = active.rsplit("local keys = {", 1)[0]
    ui.write_text(active + UI.replace("-- VERIFY --", str(verify).lower()), encoding="utf8")
    config = run / "springsettings.cfg"
    state = config.read_text(encoding="ascii")
    config.write_text(state.replace("RTSPCUnitLOD=0", "RTSPCUnitLOD=1"), encoding="ascii")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    run = OUT / ("demo-" + uuid4().hex[:8])
    prepare(run, args.verify)
    log = run / "uji.log"
    command = [ENGINE / "spring.exe", "--isolation", "--isolation-dir", run,
               "--write-dir", run, "--only-local", "--window", run / "start.txt"]
    with log.open("wb") as stream:
        process = subprocess.Popen(command, cwd=run, stdin=subprocess.DEVNULL,
                                   stdout=stream, stderr=subprocess.STDOUT)
        if args.verify:
            try:
                process.wait(timeout=50)
            except subprocess.TimeoutExpired:
                process.terminate()
                process.wait(timeout=8)
    if args.verify:
        output = log.read_text(encoding="utf8", errors="replace")
        for line in output.splitlines():
            if "PANEL_DEMO" in line or "PANEL_MOVE" in line or "LUA_ERRRUN" in line:
                print(line)
        assert "LUA_ERRRUN" not in output and "[TexMemPool::AllocRaw] failed" not in output
        assert "PANEL_DEMO 18/18" in output and "Engineer Bot LOD verified" in output
        assert "PANEL_DEMO complete" in output
        assert len(list((run / "screenshots").glob("*.png")))==4
    print(run)


if __name__ == "__main__":
    main()
