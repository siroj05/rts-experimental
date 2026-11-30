-- Klik kanan biasa dan drag membagi tujuan per unit. Ctrl dan Alt memakai perintah grup Recoil.
local M = {}
local sp = Spring
local moveCommands = {[CMD.MOVE] = true, [CMD.FIGHT] = true, [CMD.PATROL] = true}
local stroke, queuedCommand
local samplePixels = 5

local function mobileUnits()
    local units = {}
    for _, id in ipairs(sp.GetSelectedUnits()) do
        local ud = UnitDefs[sp.GetUnitDefID(id)]
        if ud and ud.canMove and not ud.isFactory and not ud.isBuilding and ud.speed > 0 then
            units[#units + 1] = id
        end
    end
    return units
end

local function ground(x, y)
    local kind, p = sp.TraceScreenRay(x, y, true)
    if kind == "ground" and p then
        return {p[1], math.max(0, sp.GetGroundHeight(p[1], p[3])), p[3]}
    end
end

function M.MousePress(x, y, button)
    if stroke or sp.GetSpectatingState() or sp.IsAboveMiniMap(x, y) then return false end
    local _, explicit = sp.GetActiveCommand()
    local cmd = explicit
    if button == 3 and not cmd then
        local _, default = sp.GetDefaultCommand()
        if default ~= CMD.MOVE then return false end
        cmd = default
        local kind = sp.TraceScreenRay(x, y, false)
        if kind ~= "ground" then return false end
    elseif (button ~= 1 and button ~= 3) or not moveCommands[cmd] then
        return false
    end
    if #mobileUnits() < 2 then return false end
    local pos = ground(x, y)
    if not pos then return false end
    stroke = {button = button, cmd = cmd, explicit = explicit, x = x, y = y,
        pixels = 0, points = {pos}, lengths = {0}}
    return true
end

local function sample(x, y, force)
    local dx, dy = x - stroke.x, y - stroke.y
    local pixels = math.sqrt(dx * dx + dy * dy)
    if not force and pixels < samplePixels then return end
    local pos = ground(x, y)
    if not pos then return end
    local i = #stroke.points
    local last = stroke.points[i]
    dx, dy = pos[1] - last[1], pos[3] - last[3]
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < .05 then return end
    stroke.points[i + 1] = pos
    stroke.lengths[i + 1] = stroke.lengths[i] + distance
    stroke.pixels, stroke.x, stroke.y = stroke.pixels + pixels, x, y
end

function M.MouseMove(x, y, button)
    if stroke and button == stroke.button then sample(x, y, false) end
end

local function isDrag(s)
    local threshold = sp.GetConfigInt("MouseDragFrontCommandThreshold", 10)
    return s.pixels >= math.max(6, threshold) and #s.points > 1
end

local function slots(s, count)
    local points, lengths = s.points, s.lengths
    local result, segment = {}, 1
    local length = lengths[#lengths]
    for i = 1, count do
        local target = length * (i - 1) / (count - 1)
        while segment < #points - 1 and lengths[segment + 1] < target do segment = segment + 1 end
        local a, b = points[segment], points[segment + 1]
        local t = (target - lengths[segment]) / (lengths[segment + 1] - lengths[segment])
        local x, z = a[1] + (b[1] - a[1]) * t, a[3] + (b[3] - a[3]) * t
        result[i] = {x, math.max(0, sp.GetGroundHeight(x, z)), z}
    end
    return result
end

local function commandStart(unit, queued)
    if queued then
        local queue = sp.GetUnitCommands(unit, -1) or {}
        for i = #queue, 1, -1 do
            local cmd = queue[i]
            if moveCommands[cmd.id] and #cmd.params >= 3 then return cmd.params[1], cmd.params[3] end
        end
    end
    local x, _, z = sp.GetUnitPosition(unit)
    return x, z
end

-- Proyeksikan posisi awal tiap unit ke garis. Urutannya menentukan slot di kurva.
local function orderUnits(s, units, queued)
    local ordered, points, lengths = {}, s.points, s.lengths
    local first, last = points[1], points[#points]
    local axisX, axisZ = last[1] - first[1], last[3] - first[3]
    for _, id in ipairs(units) do
        local x, z = commandStart(id, queued)
        if x then
            local nearest, along = math.huge, 0
            for i = 1, #points - 1 do
                local a, b = points[i], points[i + 1]
                local dx, dz = b[1] - a[1], b[3] - a[3]
                local t = math.max(0, math.min(1, ((x - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz)))
                local delta = (x - a[1] - t * dx)^2 + (z - a[3] - t * dz)^2
                if delta < nearest then
                    nearest = delta
                    along = lengths[i] + t * (lengths[i + 1] - lengths[i])
                end
            end
            ordered[#ordered + 1] = {id = id, along = along, tie = x * axisX + z * axisZ}
        end
    end
    table.sort(ordered, function(a, b)
        if a.along ~= b.along then return a.along < b.along end
        if a.tie ~= b.tie then return a.tie < b.tie end
        return a.id < b.id
    end)
    return ordered
end

local function orderSlots(command, ordered, destinations, flags, restoreSpeed)
    local units, orders, selection = {}, {}, nil
    for i, item in ipairs(ordered) do
        local move = restoreSpeed and sp.GetUnitMoveTypeData(item.id)
        if move and move.maxWantedSpeed < move.maxSpeed - .01 then
            -- Perintah berpasangan tidak memulihkan batas laju dari Ctrl + Move.
            selection = selection or sp.GetSelectedUnits()
            sp.SelectUnitArray({item.id})
            sp.GiveOrder(command, destinations[i], flags)
        else
            units[#units + 1] = item.id
            orders[#orders + 1] = {command, destinations[i], flags}
        end
        if #units == 100 or (i == #ordered and #units > 0) then
            sp.GiveOrderArrayToUnitArray(units, orders, true)
            units, orders = {}, {}
        end
    end
    if selection then sp.SelectUnitArray(selection) end
end

local function clickFormation(units, target, queued)
    local ordered, defs, sumX, sumZ, footprint = {}, {}, 0, 0, 0
    for _, id in ipairs(units) do
        local x, z = commandStart(id, queued)
        local defID = sp.GetUnitDefID(id)
        local def = UnitDefs[defID]
        if x and def then
            ordered[#ordered + 1] = {id = id, x = x, z = z}
            defs[defID] = true
            sumX, sumZ = sumX + x, sumZ + z
            footprint = math.max(footprint, def.xsize, def.zsize)
        end
    end
    local count = #ordered
    if count < 2 then return end

    local tx, _, tz = unpack(target)
    local fx, fz = tx - sumX / count, tz - sumZ / count
    local length = math.sqrt(fx * fx + fz * fz)
    if length < Game.squareSize then fx, fz = 0, 1 else fx, fz = fx / length, fz / length end
    for _, item in ipairs(ordered) do
        item.depth, item.side = item.x * fx + item.z * fz, item.x * fz - item.z * fx
    end
    table.sort(ordered, function(a, b)
        if a.depth ~= b.depth then return a.depth > b.depth end
        return a.id < b.id
    end)

    local spacing = (footprint + 2) * Game.squareSize
    local margin = footprint * Game.squareSize / 2
    local function walkable(x, z)
        if x < margin or z < margin or x > Game.mapSizeX - margin or z > Game.mapSizeZ - margin then return end
        local y = sp.GetGroundHeight(x, z)
        -- TestMoveOrder hanya bisa memvalidasi posisi yang terlihat oleh tim.
        if sp.IsPosInLos(x, y, z) then
            for defID in pairs(defs) do
                if not sp.TestMoveOrder(defID, x, y, z) then return end
            end
        end
        return {x, math.max(0, y), z}
    end

    -- Isi kisi dari titik klik. Uji lintasan di antara sel agar slot tidak melompati dinding atau lereng.
    local cells, seen = {}, {}
    local function add(col, row, previous)
        local key = col .. ":" .. row
        if seen[key] then return end
        local side, depth = col * spacing, row * spacing
        local x, z = tx + side * fz + depth * fx, tz - side * fx + depth * fz
        local pos = walkable(x, z)
        if not pos then seen[key] = true; return end
        if previous then
            for step = 1, 3 do
                local t = step / 4
                if not walkable(previous[1] + (x - previous[1]) * t, previous[3] + (z - previous[3]) * t) then return end
            end
        end
        seen[key] = true
        cells[#cells + 1] = {col = col, row = row, pos = pos}
    end
    for radius = 0, 3 do
        for offset = -radius, radius do
            add(offset, -radius)
            if #cells == 0 then add(offset, radius) end
            if #cells == 0 then add(-radius, offset) end
            if #cells == 0 then add(radius, offset) end
            if #cells > 0 then break end
        end
        if #cells > 0 then break end
    end
    if #cells == 0 then return end
    local head = 1
    while head <= #cells and #cells < count do
        local cell = cells[head]
        add(cell.col - 1, cell.row, cell.pos)
        add(cell.col + 1, cell.row, cell.pos)
        add(cell.col, cell.row + 1, cell.pos)
        add(cell.col, cell.row - 1, cell.pos)
        head = head + 1
    end
    for i = #cells, count + 1, -1 do cells[i] = nil end
    table.sort(cells, function(a, b)
        if a.row ~= b.row then return a.row > b.row end
        return a.col < b.col
    end)

    local destinations = {}
    local i = 1
    while i <= #cells do
        local row, first = cells[i].row, i
        local line = {}
        while i <= #cells and cells[i].row == row do
            line[#line + 1] = ordered[i]
            destinations[i] = cells[i].pos
            i = i + 1
        end
        table.sort(line, function(a, b)
            if a.side ~= b.side then return a.side < b.side end
            return a.id < b.id
        end)
        for index, item in ipairs(line) do ordered[first + index - 1] = item end
    end
    for index = #cells + 1, count do destinations[index] = target end
    return ordered, destinations
end

function M.Cancel()
    stroke = nil
end

function M.KeyRelease()
    if not queuedCommand then return end
    local _, _, _, shift = sp.GetModKeyState()
    if shift then return end
    local _, active = sp.GetActiveCommand()
    if active == queuedCommand then sp.SetActiveCommand(0) end
    queuedCommand = nil
end

function M.MouseRelease(x, y, button, blocked)
    if not stroke or button ~= stroke.button then return end
    if blocked or sp.IsAboveMiniMap(x, y) then return M.Cancel() end
    sample(x, y, true)
    local s = stroke
    stroke = nil
    local alt, ctrl, meta, rawShift = sp.GetModKeyState()
    local shift = rawShift ~= (sp.GetInvertQueueKey and sp.GetInvertQueueKey() or false)
    local flags = (shift and CMD.OPT_SHIFT or 0) + (meta and CMD.OPT_META or 0) + (button == 3 and CMD.OPT_RIGHT or 0)
    local target = s.points[#s.points]
    local units = mobileUnits()
    local ordered, destinations, restoreSpeed
    if isDrag(s) then
        ordered = orderUnits(s, units, shift)
        if #ordered >= 2 then destinations = slots(s, #ordered) end
    elseif button == 3 and not s.explicit and not (alt or ctrl or meta) then
        ordered, destinations = clickFormation(units, target, shift)
        if destinations then
            restoreSpeed = true
            local factories = {}
            for _, id in ipairs(sp.GetSelectedUnits()) do
                local def = UnitDefs[sp.GetUnitDefID(id)]
                if def and def.isFactory then factories[#factories + 1] = id end
            end
            if #factories > 0 then sp.GiveOrderToUnitArray(factories, s.cmd, target, flags) end
        end
    end
    if destinations then
        orderSlots(s.cmd, ordered, destinations, flags, restoreSpeed)
    elseif button == 1 or not s.explicit then
        if alt then flags = flags + CMD.OPT_ALT end
        if ctrl then flags = flags + CMD.OPT_CTRL end
        sp.GiveOrder(s.cmd, target, flags)
    end
    if s.explicit then
        if not shift or button == 3 then
            sp.SetActiveCommand(0)
        elseif rawShift then
            queuedCommand = s.explicit
        end
    end
end

function M.DrawWorld()
    if not stroke or not isDrag(stroke) then return end
    local points = stroke.points
    gl.Color(.37, .90, .76, .88)
    gl.BeginEnd(GL.LINE_STRIP, function()
        for _, p in ipairs(points) do gl.Vertex(p[1], p[2] + 3, p[3]) end
    end)
    local count = #mobileUnits()
    if count < 2 then return end
    for _, p in ipairs(slots(stroke, count)) do
        gl.DrawGroundCircle(p[1], p[2] + 3, p[3], 6, 12)
    end
end

return M
