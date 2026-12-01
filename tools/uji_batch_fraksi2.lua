function gadget:GetInfo()
    return {name = "Faction 2 asset batch fixture", layer = 99, enabled = true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local roster = VFS.Include("gamedata/uji_batch_fraksi2.lua")
local sp = Spring
local unit, wreck = {}, {}
local robots = {"robot_infanteri_f2", "robot_roket_f2"}
local factories = {"pabrik_kendaraan_f2", "pabrik_robot_f2"}
local startX, legPose, walking, closed = {}, {}, {}, {}
local tracks = 0

local function posisi(key, name)
    local id = unit[key]
    local index = assert(sp.GetUnitPieceMap(id)[name], key .. "." .. name)
    return {sp.GetUnitPiecePosition(id, index)}
end

local function delta(a, b)
    return math.abs(a[1]-b[1]) + math.abs(a[2]-b[2]) + math.abs(a[3]-b[3])
end

local function factory(key, action)
    local id = unit[key]
    local env = assert(sp.UnitScript.GetScriptEnv(id), key)
    sp.UnitScript.CallAsUnit(id, assert(env.script[action], action))
end

local function place()
    local names = {}
    for _, r in ipairs(roster) do
        local id = assert(sp.CreateUnit(r.kunci, r.x, sp.GetGroundHeight(r.x,r.z), r.z, 0, r.tim), r.kunci)
        local feature = assert(sp.CreateFeature(r.kunci .. "_bangkai",
            r.bx, sp.GetGroundHeight(r.bx,r.bz), r.bz, 0, r.tim), r.bangkai)
        unit[r.kunci], wreck[r.kunci] = id, feature
        local parts = sp.GetUnitPieceMap(id)
        for _, name in ipairs(r.bagian) do assert(parts[name] ~= nil, r.kunci .. "." .. name) end
        names[r.kunci] = true
        sp.Echo("BATCH_F2, ASET, " .. r.kunci .. ", " .. #r.bagian)
    end
    for _, k in ipairs(factories) do
        closed[k] = posisi(k, "pintu_00")
        assert(delta(posisi(k, "nano"), posisi(k, "produksi")) > 1., k)
    end
    local k = "robot_roket_f2"
    assert(delta(posisi(k, "moncong"), posisi(k, "moncong_2")) > 1., k)
    k = "menara_pertahanan_f2"
    assert(delta(posisi(k, "moncong"), posisi(k, "laras")) > 1., k)
    sp.Echo("BATCH_F2, SOKET, produksi, nano, roket kiri-kanan, dan menara")
end

local function move()
    local k = "medium_tank_f2"
    for _, key in ipairs({robots[1], robots[2], k}) do
        local id = unit[key]
        local x,_,z = sp.GetUnitPosition(id)
        startX[key] = x
        if key ~= k then legPose[key] = posisi(key, "kaki_kiri_telapak") end
        local target = x - 65
        sp.GiveOrderToUnit(id, CMD.MOVE, {target, sp.GetGroundHeight(target,z), z}, 0)
    end
end

function gadget:GameFrame(f)
    if f == 5 then
        place()
    elseif f == 32 then
        move()
    elseif f > 32 and f < 125 then
        for _, k in ipairs(robots) do
            local x = sp.GetUnitPosition(unit[k])
            if math.abs(x-startX[k]) > 2. then
                walking[k] = math.max(walking[k] or 0, delta(legPose[k], posisi(k, "kaki_kiri_telapak")))
            end
        end
    elseif f == 125 then
        for _, k in ipairs(robots) do
            assert((walking[k] or 0) > .22, k .. " walk")
            sp.Echo(("BATCH_F2, JALAN, %s, %.3f elmo"):format(k,walking[k]))
        end
        local x = sp.GetUnitPosition(unit.medium_tank_f2)
        assert(math.abs(x-startX.medium_tank_f2) > 2., "tank move")
    elseif f == 380 then
        for _, k in ipairs(factories) do factory(k, "Activate") end
    elseif f == 470 then
        for _, k in ipairs(factories) do
            local open = posisi(k,"pintu_00")
            assert(open[2] > closed[k][2] + 10., k .. " open")
            sp.Echo(("BATCH_F2, PINTU_BUKA, %s, %.3f elmo"):format(k,open[2]-closed[k][2]))
        end
    elseif f == 656 then
        for _, k in ipairs(factories) do factory(k, "Deactivate") end
    elseif f == 750 then
        for _, k in ipairs(factories) do
            local d = delta(posisi(k,"pintu_00"),closed[k])
            assert(d < .001, k .. " close")
            sp.Echo(("BATCH_F2, PINTU_TUTUP, %s, %.5f elmo"):format(k,d))
        end
        assert(tracks > 0, "track phase")
        sp.Echo(("BATCH_F2, TRACK, %d"):format(tracks))
        for _, r in ipairs(roster) do
            assert(sp.ValidUnitID(unit[r.kunci]) and FeatureDefs[sp.GetFeatureDefID(wreck[r.kunci])].name
                == r.kunci .. "_bangkai", r.kunci)
        end
        sp.Echo(string.format("BATCH_F2, PASS, %d, %d", #roster, #roster))
    end
end

GG.BatchF2Track = function(id)
    if id == unit.medium_tank_f2 then tracks = tracks + 1 end
end
