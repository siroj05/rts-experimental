-- Satu Move grup melintasi bukit, dengan posisi awal dan tujuan tetap untuk uji A/B.
SHOTS = {{f = 1e9}}
local sp = Spring
local options = sp.GetModOptions()
local total = assert(tonumber(options.uji_pathfinding))
local corridor = options.uji_koridor == "1"
local click = options.uji_formasi_klik == "1"
local gx, gz = corridor and 1280 or 1552, corridor and 1696 or 1024
if click and corridor then gx, gz = 1440, 1460 end
local crossingX = corridor and 768 or 1350
local wallX, gapMin, gapMax = 704, 1600, 1664
local units, previous, firstEast, goals = {}, {}, {}, {}
local kinds = {"medium_tank", "medium_tank_destroyer", "tank_ringan", "pengintai", "robot_infanteri"}
local spawned, lastSpawn, nextSample = 0, -1, 0
local cheated, sent, start, midShot, t50, t90
local sightReady, cameraReady, finalCamera

local function finish(message)
    sp.Echo("PATH_UJI " .. message)
    if click then sp.Echo("FORMASI_UJI " .. (message:match("^SELESAI") and "LULUS" or "GAGAL")) end
    sp.Echo("VISUAL, SELESAI")
    preUpdate = nil
end

local function shot(index, name)
    sp.SendCommands("screenshot png")
    sp.Echo(string.format("VISUAL, SHOT, %d, %s,", index, name))
end

local function give(kind, x, z)
    local y = sp.GetGroundHeight(x, z)
    sp.SendCommands(string.format("give 1 %s 0 @%d,%.1f,%d", kind, x, y, z))
end

local function buildCorridor()
    -- Depot 128 elmo dan Relay 64 elmo. Celah z=1600..1664 di pusat dinding x=704.
    for z = 64, 1472, 128 do give("gudang", wallX, z) end
    for z = 1728, 1984, 128 do give("gudang", wallX, z) end
    give("tiang_relay", wallX, 1568)
end

local function checkCorridor()
    for z = Game.squareSize / 2, Game.mapSizeZ - 1, Game.squareSize do
        local blocked = sp.GetGroundBlocked(wallX, z) == "unit"
        if blocked ~= (z < gapMin or z >= gapMax) then return z end
    end
    sp.Echo("PATH_UJI CELAH lebar=" .. (gapMax - gapMin) .. " elmo")
end

local function spawnBatch(frame)
    lastSpawn = frame
    for i = spawned, math.min(spawned + 10, total) - 1 do
        local col, row = i % 10, math.floor(i / 10)
        if total == 50 then col, row = (i % 5) * 2 + 1, math.floor(i / 5) * 2 + 1 end
        local x, z = 200 + col * 43, 606 + row * 44
        give(kinds[i % #kinds + 1], x, z)
        spawned = spawned + 1
    end
end

local function counts(frame)
    local alive, crossed, arrived, stopped, stoppedBefore, near = 0, 0, 0, 0, 0, 0
    for _, id in ipairs(units) do
        local x, _, z = sp.GetUnitPosition(id)
        if x then
            alive = alive + 1
            if x >= crossingX then firstEast[id] = firstEast[id] or frame end
            if firstEast[id] then crossed = crossed + 1 end
            local goal = goals[id]
            if goal and (x - goal[1])^2 + (z - goal[3])^2 <= 24^2 then near = near + 1 end
            if x >= crossingX and (x - gx)^2 + (z - gz)^2 <= 280^2 then
                arrived = arrived + 1
            else
                local p = previous[id]
                if not p or (x - p.x)^2 + (z - p.z)^2 >= 8^2 then
                    previous[id] = {x = x, z = z, frame = frame}
                elseif frame - p.frame >= 5 * Game.gameSpeed then
                    stopped = stopped + 1
                    if not firstEast[id] then stoppedBefore = stoppedBefore + 1 end
                end
            end
        end
    end
    return alive, crossed, arrived, stopped, stoppedBefore, near
end

preUpdate = function()
    local f = sp.GetGameFrame()
    if not cheated and f >= 20 then
        cheated = true
        sp.SendCommands({"cheat 1", "setspeed 1"})
    end
    if f < 45 then return end
    if click and not sightReady then
        sightReady = true
        sp.SendCommands("globallos 0")
    end
    if spawned < total then
        if corridor and spawned == 0 then buildCorridor() end
        if f >= lastSpawn + 3 then spawnBatch(f) end
        return
    end
    if not sent then
        if f < lastSpawn + 30 then return end
        if not cameraReady then
            local camera = sp.GetCameraState()
            camera.px, camera.py, camera.pz = corridor and 840 or 1000, 0, corridor and 1500 or 1150
            local distance = corridor and 1550 or 2100
            camera.dist, camera.height = distance, distance
            sp.SetCameraState(camera, 0)
            cameraReady = f + Game.gameSpeed / 2
        end
        if click and f < cameraReady then return end
        local static = 0
        for _, id in ipairs(sp.GetTeamUnits(0)) do
            local name = UnitDefs[sp.GetUnitDefID(id)].name
            if name == "gudang" or name == "tiang_relay" then static = static + 1 else units[#units + 1] = id end
        end
        if #units ~= total or static ~= (corridor and 16 or 0) then
            return finish(string.format("GAGAL jumlah awal=%d penghalang=%d", #units, static))
        end
        if corridor then
            local wrongZ = checkCorridor()
            if wrongZ then return finish("GAGAL tapak celah di Z=" .. wrongZ) end
        end
        sp.SelectUnitArray(units)
        if click then
            local sx, sy = sp.WorldToScreenCoords(gx, sp.GetGroundHeight(gx, gz), gz)
            local kind, p = sp.TraceScreenRay(sx, sy, true)
            if kind ~= "ground" or not p or (p[1] - gx)^2 + (p[3] - gz)^2 > 12^2 then
                return finish("GAGAL proyeksi kamera belum cocok")
            end
            sp.Echo(string.format("FORMASI_INPUT klik-massal %d:%d", math.floor(sx + .5), math.floor(sy + .5)))
        elseif not sp.GiveOrder(CMD.MOVE, {gx, sp.GetGroundHeight(gx, gz), gz}, CMD.OPT_RIGHT) then
            return finish("GAGAL mengirim Move grup")
        end
        sent = f
        return
    end
    if not start then
        local moves = 0
        for _, id in ipairs(units) do
            local q = sp.GetUnitCommands(id, 1)
            local c = q and q[1]
            if c and c.id == CMD.MOVE and (click or (c.params[1] == gx and c.params[3] == gz)) then
                moves = moves + 1
                if click then goals[id] = c.params end
            end
        end
        if moves ~= total then
            if f >= sent + 3 * Game.gameSpeed then return finish("GAGAL Move ke target bersama=" .. moves) end
            return
        end
        if click then
            local used, invalid, duplicates, minGap = {}, 0, 0, math.huge
            for i, id in ipairs(units) do
                local p = goals[id]
                local key = string.format("%.1f:%.1f", p[1], p[3])
                if used[key] then
                    if duplicates == 0 then sp.Echo("FORMASI_CASE contoh slot duplikat=" .. key) end
                    duplicates = duplicates + 1
                end
                used[key] = true
                if not sp.TestMoveOrder(sp.GetUnitDefID(id), unpack(p)) then invalid = invalid + 1 end
                for j = 1, i - 1 do
                    local q = goals[units[j]]
                    minGap = math.min(minGap, (p[1] - q[1])^2 + (p[3] - q[3])^2)
                end
            end
            sp.Echo(string.format("FORMASI_CASE slot unik=%d jarak minimum=%.1f elmo slot terhalang=%d",
                total, math.sqrt(minGap), invalid))
            if duplicates > 0 or invalid > 0 then
                return finish(string.format("GAGAL slot duplikat=%d terhalang=%d", duplicates, invalid))
            end
        end
        start, nextSample = f, f + Game.gameSpeed
        sp.Echo("PATH_UJI MOVE " .. (click and "satu slot per unit " or "satu tujuan untuk ") .. moves .. " unit")
        sp.SelectUnitArray({})
        sp.SendCommands("setspeed 4")
        return
    end
    if f < nextSample then return end
    nextSample = f + Game.gameSpeed
    local t = (f - start) / Game.gameSpeed
    local alive, crossed, arrived, stopped, stoppedBefore, near = counts(f)
    local duration = corridor and 140 or 100
    if crossed >= total * .5 then t50 = t50 or t end
    if crossed >= total * .9 then t90 = t90 or t end
    if click and not finalCamera and t >= duration - 6 then
        finalCamera = true
        local camera = sp.GetCameraState()
        camera.px, camera.py, camera.pz = gx, sp.GetGroundHeight(gx, gz), gz
        local distance = total == 200 and 1800 or 950
        camera.dist, camera.height = distance, distance
        sp.SetCameraState(camera, 0)
    end
    if not midShot and t >= 35 then
        shot(1, corridor and "antrean-celah" or "mengitari-bukit")
        midShot = true
    elseif t >= duration then
        shot(2, "posisi-akhir")
        if click then
            local near48, worst = 0, 0
            for _, id in ipairs(units) do
                local x, _, z = sp.GetUnitPosition(id)
                if x then
                    local p = goals[id]
                    local d = math.sqrt((x - p[1])^2 + (z - p[3])^2)
                    if d <= 48 then near48 = near48 + 1 end
                    worst = math.max(worst, d)
                end
            end
            sp.Echo(string.format("FORMASI_CASE posisi akhir dalam 24 elmo dari slot=%d/%d, 48 elmo=%d, maksimum=%.1f",
                near, total, near48, worst))
            if near < total * .90 then sp.Echo("FORMASI_CASE target ketepatan 90% dalam 3 m belum tercapai") end
            if alive ~= total or crossed ~= total then return finish("GAGAL belum semua unit melewati rintangan") end
        end
        finish(string.format("SELESAI jumlah=%d hidup=%d menyeberang=%d zona=%d diam=%d diam-sebelum=%d t50=%s t90=%s durasi=%.1f",
            total, alive, crossed, arrived, stopped, stoppedBefore, t50 and string.format("%.1f", t50) or "-",
            t90 and string.format("%.1f", t90) or "-", t))
    elseif math.floor(t) % 10 < 1 then
        sp.Echo(string.format("PATH_UJI t=%.1f hidup=%d menyeberang=%d zona=%d diam=%d diam-sebelum=%d",
            t, alive, crossed, arrived, stopped, stoppedBefore))
    end
end
