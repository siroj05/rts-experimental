-- Mengirim koordinat layar ke driver uji_formasi_bar.py dan memeriksa antrean perintah Recoil.
SHOTS = {{f = 1e9}}
local sp = Spring
local group = {}
local states = {"klik", "klik-shift", "ctrl", "klik-lepas-ctrl", "alt", "garis", "kurva", "shift-kurva", "fight",
    "satu-unit", "kurva-tiba"}
local line = {{458, 1810}, {550, 1810}, {642, 1810}, {734, 1810}, {826, 1810}}
local curve = {{458, 1795}, {550, 1850}, {642, 1915}, {734, 1850}, {826, 1795}}
local queueCurve = {{465, 1880}, {555, 1930}, {645, 1993}, {735, 1930}, {825, 1880}}
local step, arm, submitted, before, finish, preview = 1, 90
local arrival, goals
local paced, cheated, spawned

local function done(ok, detail)
    sp.Echo("FORMASI_UJI " .. (ok and "LULUS " or "GAGAL ") .. detail)
    sp.Echo("VISUAL, SELESAI")
    sp.SendCommands("quitforce")
    preUpdate = nil
end

local function camera()
    local state = sp.GetCameraState()
    state.px, state.py, state.pz = 640, sp.GetGroundHeight(640, 1790), 1790
    state.dist, state.height = 700, 700
    sp.SetCameraState(state, 0)
end

local function input(label, waypoints)
    local coords = {}
    for i, point in ipairs(waypoints) do
        local x, y = sp.WorldToScreenCoords(point[1], sp.GetGroundHeight(point[1], point[2]), point[2])
        coords[i] = string.format("%d:%d", math.floor(x + .5), math.floor(y + .5))
    end
    sp.Echo("FORMASI_INPUT " .. label .. " " .. table.concat(coords, ","))
    local sx, sy = coords[#coords]:match("(%d+):(%d+)")
    return {tonumber(sx), tonumber(sy)}
end

local function unique(orders)
    local seen = {}
    for _, p in ipairs(orders) do seen[string.format("%.1f,%.1f", p[1], p[3])] = true end
    local total = 0
    for _ in pairs(seen) do total = total + 1 end
    return total
end

local function speed(id)
    return sp.GetUnitMoveTypeData(id).maxWantedSpeed
end

local function inspect(label)
    local orders, first = {}, {}
    for i = 1, label == "satu-unit" and 1 or #group do
        local queue = sp.GetUnitCommands(group[i], -1)
        local queued = label == "shift-kurva" or label == "klik-shift"
        local order = queue and queue[queued and 2 or 1]
        if not order then return nil end
        if order.id ~= (label == "fight" and CMD.FIGHT or CMD.MOVE) then return false, "perintah salah " .. order.id end
        if label == "klik" and #order.params ~= 3 then return false, "Move titik harus berisi tiga koordinat" end
        orders[i] = order.params
        first[i] = queue[1].params
    end
    local total = unique(orders)
    if label == "klik" or label == "klik-shift" or label == "klik-lepas-ctrl" then
        if label == "klik-shift" and unique(first) ~= #group then return false, "perintah pertama terganti" end
        if label == "klik-lepas-ctrl" then
            for _, id in ipairs(group) do
                local move = sp.GetUnitMoveTypeData(id)
                if math.abs(move.maxSpeed - move.maxWantedSpeed) > .01 then return false, "batas Ctrl masih aktif" end
            end
        end
        return total == #group, "slot kisi=" .. total
    end
    if label == "satu-unit" then return total == 1, "Move satu unit" end
    if label == "ctrl" then
        local low, high, maxError = math.huge, 0, 0
        for i, id in ipairs(group) do
            local v = speed(id)
            if not v then return false, "maxWantedSpeed tidak tersedia" end
            low, high = math.min(low, v), math.max(high, v)
            local expectedX = before[i][1] - before[1][1]
            local expectedZ = before[i][2] - before[1][2]
            maxError = math.max(maxError, math.abs(orders[i][1] - orders[1][1] - expectedX),
                math.abs(orders[i][3] - orders[1][3] - expectedZ))
        end
        return total == #group and maxError < 7 and high - low < .01,
            string.format("slot=%d beda-posisi=%.2f kecepatan=%.2f..%.2f", total, maxError, low, high)
    end
    if label == "alt" then
        local low, high = math.huge, 0
        for _, id in ipairs(group) do
            local v = speed(id)
            low, high = math.min(low, v), math.max(high, v)
        end
        return total == #group and high - low > 1, string.format("slot=%d kecepatan=%.2f..%.2f", total, low, high)
    end
    table.sort(orders, function(a, b) return a[1] < b[1] end)
    local zLow, zHigh = math.huge, -math.huge
    for _, p in ipairs(orders) do zLow, zHigh = math.min(zLow, p[3]), math.max(zHigh, p[3]) end
    if label == "garis" then return total == #group and zHigh - zLow < 8, "slot=" .. total .. " garis lurus" end
    if label == "shift-kurva" and unique(first) ~= #group then return false, "perintah pertama terganti" end
    local ends = math.max(orders[1][3], orders[#orders][3])
    return total == #group and zHigh - ends > 58, string.format("slot=%d lengkung=%.1f elmo", total, zHigh-ends)
end

preUpdate = function()
    local frame = sp.GetGameFrame()
    if frame >= 6 and not paced then paced = true; sp.SendCommands("setspeed 1") end
    if frame >= 20 and not cheated then cheated = true; sp.SendCommands("cheat 1") end
    if frame >= 45 and not spawned then
        spawned = true
        camera()
        for i = 1, 6 do
            local name = i % 2 == 0 and "medium_tank_destroyer" or "tank_ringan"
            sp.SendCommands(string.format("give 1 %s 0 @%d,0,%d", name, 440 + i * 58, 1754 - (i % 2) * 44))
        end
    end
    if frame < arm or not spawned then return end
    if arrival then
        local near = 0
        for i, id in ipairs(group) do
            local x, _, z = sp.GetUnitPosition(id)
            local target = goals[i]
            if (x - target[1])^2 + (z - target[3])^2 <= 30^2 then near = near + 1 end
        end
        if not arrival.shot and near == #group then
            arrival.shot = frame
            sp.SendCommands("screenshot png")
            sp.Echo("VISUAL, SHOT, 2, tiba-di-kurva,")
            sp.Echo(string.format("FORMASI_CASE OK tiba %d/%d unit dalam %.2f detik", near, #group, (frame-arrival.start)/30))
        elseif arrival.shot and frame - arrival.shot > 35 then
            return done(true, #states .. " input dan 6 unit tiba di slot")
        elseif frame - arrival.start > 750 then
            return done(false, "tiba=" .. near .. "/" .. #group)
        end
        return
    end
    if #group == 0 then
        for _, id in ipairs(sp.GetTeamUnits(0)) do
            local x, _, z = sp.GetUnitPosition(id)
            if x and x > 485 and x < 800 and z >= 1700 and z <= 1765 then group[#group + 1] = id end
        end
        if #group ~= 6 then return done(false, "grup=" .. #group) end
        sp.SelectUnitArray(group)
    end
    local label = states[step]
    if not submitted then
        if label == "satu-unit" then sp.SelectUnitArray({group[1]}) end
        if label == "kurva-tiba" then sp.SelectUnitArray(group) end
        if label == "fight" then sp.SetActiveCommand("fight") end
        before = {}
        for i, id in ipairs(group) do
            local x, _, z = sp.GetUnitPosition(id)
            before[i] = {x, z}
        end
        local points = label == "garis" and line or label == "shift-kurva" and queueCurve
            or (label == "kurva" or label == "kurva-tiba" or label == "fight") and curve
            or label == "klik-shift" and {{650, 1945}} or {{625, 1865}}
        finish = input(label, points)
        submitted = frame
    end
    if label == "kurva" and not preview then
        local x, y, _, _, right = sp.GetMouseState()
        if right and math.abs(x-finish[1]) < 4 and math.abs(y-finish[2]) < 4 then
            preview = true
            sp.SendCommands("screenshot png")
            sp.Echo("VISUAL, SHOT, 1, pratinjau-kurva,")
        end
    end
    local pass, detail = inspect(label)
    if pass then
        sp.Echo("FORMASI_CASE OK " .. label .. " " .. detail)
        if label == "kurva-tiba" then
            goals = {}
            for i, id in ipairs(group) do goals[i] = sp.GetUnitCommands(id, 1)[1].params end
            arrival = {start = frame}
            return
        end
        if label ~= "klik" and label ~= "kurva" then sp.GiveOrderToUnitArray(group, CMD.STOP, {}, 0) end
        step, arm, submitted = step + 1, frame + 20, nil
    elseif frame > submitted + 125 then
        for _, id in ipairs(group) do
            local queue = sp.GetUnitCommands(id, -1)
            local order = queue and queue[1]
            sp.Echo("FORMASI_TRACE QUEUE " .. id .. " " .. (order and (order.id .. " " .. table.concat(order.params, ",")) or "kosong"))
        end
        done(false, label .. " " .. (detail or "tujuan belum diterima"))
    end
end
