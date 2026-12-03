local sp = Spring
local root = "LuaMenu/"
local profiles = VFS.Include(root .. "profil_ai.lua", nil, VFS.MENU)
local maps = {
    {key = "bukit", name = "Central Hill", info = "mapinfo-bukit-tengah.lua", size = 2048, z = 316, depth = 1416},
    {key = "sungai", name = "River Valley", info = "mapinfo-lembah-sungai.lua", size = 4096, z = 0, depth = 4096},
    {key = "pinus", name = "Pine Crossing", info = "mapinfo-lintasan-pinus-4v4.lua", size = 4096, z = 0, depth = 3072},
    {key = "hijau", name = "Verdant Ridge", info = "mapinfo-punggung-hijau-4v4.lua", size = 8192, z = 0, depth = 6144},
    {key = "kapur", name = "Limestone Valley", info = "mapinfo-lembah-kapur-4v4.lua", size = 12288, z = 0, depth = 12288},
}
local mapPicker = {x = 819, y = 602, w = 413, h = 32}
local mapOptions = {}
for i = 1, #maps do
    mapOptions[i] = {x = mapPicker.x, y = mapPicker.y - 4 - i * mapPicker.h, w = mapPicker.w, h = mapPicker.h}
end
local chartHeight = 690 * 1416 / 2048

-- Slot pertandingan dibaca dari start script: tim, kubu (AllyTeam), dan apakah dikendalikan pemain.
local function readSlots(start)
    local ai, slots, human = {}, {}, 0
    human = tonumber(start:match("%[PLAYER0%]%s*{[^}]*Team=(%d+)")) or 0
    for team in start:gmatch("%[AI%d+%]%s*{[^}]*Team=(%d+)") do ai[tonumber(team)] = true end
    for team, body in start:gmatch("%[TEAM(%d+)%]%s*{([^}]*)}") do
        team = tonumber(team)
        slots[#slots + 1] = {team = team, ally = tonumber(body:match("AllyTeam=(%d+)")) or 0,
            human = team == human and not ai[team]}
    end
    table.sort(slots, function(a, b) return a.team < b.team end)
    return slots
end

for _, entry in ipairs(maps) do
    entry.scenario = VFS.Include(root .. entry.key .. ".lua", nil, VFS.MENU)
    entry.mapinfo = VFS.Include(root .. entry.info, nil, VFS.MENU)
    entry.start = assert(VFS.LoadFile(root .. entry.key .. "-start.txt", VFS.MENU))
    local width = chartHeight * entry.size / entry.depth
    entry.plot = {x = 68 + (690 - width) / 2, y = 126, w = width, h = chartHeight}
    entry.slots = readSlots(entry.start)
end
local levels = {"easy", "normal", "hard", "expert"}
local setting = "RTSPCSkirmishDifficulty"
local mapSetting = "RTSPCSkirmishMap"
-- Fraksi (✅ user 2026-11-28: integrasi Fraksi 2) disalurkan sebagai modoption fraksi_<tim>=2.
local factionSetting = {you = "RTSPCSkirmishFaction", ai = "RTSPCSkirmishEnemyFaction"}
local factionNames = {"Faction I", "Faction II"}
-- Pengaturan per slot (✅ user 2026-12-03: "team itu dipilihnya per team mulai dari team siapa, tingkat kesulitan, dan
-- warna"): disimpan per peta sebagai "tim:tingkat:fraksi:warna,...".
local slotSetting = "RTSPCSkirmishSlots_"
-- Palet warna tim usulan Claude, ✅ disetujui user 2026-12-03 ("gua setuju palet warna usulan lu"): delapan warna
-- yang saling beda di atas rumput, tanah, dan salju, tanpa hijau supaya tidak tenggelam di medan. Nilai dikirim apa
-- adanya ke RgbColor start script.
local palette = {
    {name = "Blue", rgb = {0.23, 0.60, 1.00}},
    {name = "Red", rgb = {0.95, 0.26, 0.22}},
    {name = "Teal", rgb = {0.10, 0.80, 0.72}},
    {name = "Orange", rgb = {1.00, 0.56, 0.14}},
    {name = "Gold", rgb = {0.98, 0.84, 0.22}},
    {name = "Violet", rgb = {0.62, 0.40, 0.98}},
    {name = "Pink", rgb = {1.00, 0.45, 0.72}},
    {name = "White", rgb = {0.93, 0.94, 0.96}},
}
-- Tema gelap seperti HUD, acuan Sanctuary: Shattered Sun (✅ user 2026-12-03: "terapin di menu skirmish").
local ink = {0.90, 0.90, 0.93, 1}
local mutedInk = {0.55, 0.61, 0.66, 1}
local background = {0.04, 0.05, 0.06, 1}
local line = {0.20, 0.23, 0.26, 1}
local paper = {0.08, 0.09, 0.11, 1}
local tile = {0.11, 0.13, 0.15, 1}
local hoverTile = {0.14, 0.20, 0.27, 1}
local activeTile = {0.12, 0.31, 0.48, 1}
local actionHover = {0.18, 0.42, 0.64, 1}
local blue = {0.24, 0.56, 0.84, 1}
local mine = {0.62, 0.66, 0.70, 1}
local hqDark, hqLight = {0.08, 0.09, 0.10, 1}, {1, 1, 1, 1} -- teks "HQ" di atas warna tim terang / gelap
local exit = {x = 1154, y = 657, w = 78, h = 36}
local deploy = {x = 819, y = 74, w = 413, h = 64}
local display, body
local onMenu, pending = false, false
local selectedMap = 1
local mapFocus
local colorFocus -- tim yang palet warnanya sedang terbuka
local pressed
local keys = {}
local config = {} -- config[mapKey][team] = {level, faction, color}
-- math.random di Recoil tidak mengikuti math.randomseed, dan angka Lua-nya float (os.time() terbulatkan ±128 detik).
-- Jadi warna acak memakai LCG modulus kecil (hasil kali < 2^24, tetap eksak di float) yang di-seed jam dan os.clock.
local acakState = 1
local function acak(n)
    acakState = acakState * 171 % 30269
    return acakState % n + 1
end
local function seedAcak()
    local t = os.date and os.date("*t") or {}
    local seed = ((t.sec or 0) + 60 * (t.min or 0) + 3600 * (t.hour or 0) + math.floor(os.clock() * 1000)) % 30268
    acakState = seed + 1
    for _ = 1, 3 do acak(2) end
end

local function inside(x, y, r)
    return x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h
end

local function rect(x, y, w, h, color)
    gl.Color(color)
    gl.Rect(x, y, x + w, y + h)
end

local function segment(x, y, a, b, color)
    gl.Color(color)
    gl.BeginEnd(GL.LINES, function()
        gl.Vertex(x, y)
        gl.Vertex(a, b)
    end)
end

local function diamond(x, y, r, color)
    gl.Color(color)
    gl.BeginEnd(GL.TRIANGLE_FAN, function()
        gl.Vertex(x, y - r)
        gl.Vertex(x + r, y)
        gl.Vertex(x, y + r)
        gl.Vertex(x - r, y)
    end)
end

local function chevron(x, y, dir, color)
    segment(x - 3 * dir, y + 5, x + 2 * dir, y, color)
    segment(x + 2 * dir, y, x - 3 * dir, y - 5, color)
end

local function printText(font, message, x, y, size, color, align)
    font:SetTextColor(color)
    font:Print(message, x, y, size, align or "")
end

local function letter(message, x, y, size, color, align)
    printText(body, message, x, y, size, color, align)
end

local function title(message, x, y, size, color, align)
    printText(display, message, x, y, size, color, align)
end

local function swatchColor(i)
    local c = palette[i].rgb
    return {c[1], c[2], c[3], 1}
end

local function light(i)
    local c = palette[i].rgb
    return .3 * c[1] + .55 * c[2] + .15 * c[3] > .62
end

local function viewport()
    local w, h = sp.GetViewGeometry()
    local s = math.min(w / 1280, h / 720)
    return s, (w - 1280 * s) / 2, (h - 720 * s) / 2, w, h
end

local function boardPoint(x, y)
    local s, ox, oy = viewport()
    return (x - ox) / s, (y - oy) / s
end

local function coord(entry, x, z)
    local plot = entry.plot
    return plot.x + x * plot.w / entry.size, plot.y + plot.h - (z - entry.z) * plot.h / entry.depth
end

local function humanAlly(entry)
    for _, slot in ipairs(entry.slots) do if slot.human then return slot.ally end end
    return 0
end

-- Pengaturan slot: dibaca dari config per peta; kalau belum ada, pakai pilihan lama (satu tingkat dan fraksi per kubu)
-- dengan biru untuk kubu pemain dan merah untuk lawan.
local function slotConfig(entry)
    if config[entry.key] then return config[entry.key] end
    local level = 2
    local previous = sp.GetConfigString(setting, "normal")
    if previous == "brutal" then previous = "expert" end
    for i, key in ipairs(levels) do if key == previous then level = i end end
    local you = sp.GetConfigInt(factionSetting.you, 1) == 2 and 2 or 1
    local enemy = sp.GetConfigInt(factionSetting.ai, 1) == 2 and 2 or 1
    local mine = humanAlly(entry)
    local result = {}
    for _, slot in ipairs(entry.slots) do
        local own = slot.ally == mine
        result[slot.team] = {level = level, faction = own and you or enemy, color = own and 1 or 2}
    end
    for team, l, f, c in sp.GetConfigString(slotSetting .. entry.key, ""):gmatch("(%d+):(%d+):(%d+):(%d+)") do
        local r = result[tonumber(team)]
        if r then
            r.level = math.max(1, math.min(#levels, tonumber(l)))
            r.faction = tonumber(f) == 2 and 2 or 1
            r.color = math.max(1, math.min(#palette, tonumber(c)))
        end
    end
    -- Warna AI diacak tiap menu dibuka, saling beda dan beda dari warna pemain; pemain bawaan biru dan pilihannya
    -- disimpan (✅ user 2026-12-03: "warna tim acak, tapi kalau gua default biru").
    local warnaPemain = 1
    for _, slot in ipairs(entry.slots) do if slot.human then warnaPemain = result[slot.team].color end end
    local sisa = {}
    for i = 1, #palette do if i ~= warnaPemain then sisa[#sisa + 1] = i end end
    for i = #sisa, 2, -1 do
        local j = acak(i)
        sisa[i], sisa[j] = sisa[j], sisa[i]
    end
    local k = 0
    for _, slot in ipairs(entry.slots) do
        if not slot.human then
            k = k + 1
            result[slot.team].color = sisa[(k - 1) % #sisa + 1]
        end
    end
    config[entry.key] = result
    return result
end

local function saveConfig(entry)
    local parts = {}
    for _, slot in ipairs(entry.slots) do
        local c = config[entry.key][slot.team]
        parts[#parts + 1] = ("%d:%d:%d:%d"):format(slot.team, c.level, c.faction, c.color)
    end
    sp.SetConfigString(slotSetting .. entry.key, table.concat(parts, ","))
end

-- Tata letak daftar tim: kubu pemain dulu, lalu kubu lawan. Kolom: nama, fraksi, tingkat AI, warna.
local columns = {name = 831, faction = {x = 930, w = 92}, level = {x = 1028, w = 118}, color = {x = 1152, w = 80}}
local rowH, rowGap, headerH, groupGap = 27, 3, 22, 8
local function slotLayout(entry)
    local mine = humanAlly(entry)
    local groups = {{ally = mine, label = "TEAM 1", slots = {}}, {label = "TEAM 2", slots = {}}}
    for _, slot in ipairs(entry.slots) do
        local g = slot.ally == mine and groups[1] or groups[2]
        g.slots[#g.slots + 1] = slot
    end
    local rows, headers = {}, {}
    local y = 470
    for gi, g in ipairs(groups) do
        y = y - headerH
        headers[#headers + 1] = {label = g.label, y = y, n = #g.slots, mine = gi == 1}
        local ai = 0
        for _, slot in ipairs(g.slots) do
            y = y - rowH
            if not slot.human then ai = ai + 1 end
            rows[#rows + 1] = {slot = slot, y = y, name = slot.human and "You" or ("AI " .. (gi == 1 and "Ally " or "") .. ai),
                faction = {x = columns.faction.x, y = y, w = columns.faction.w, h = rowH},
                levelPrev = {x = columns.level.x, y = y, w = columns.level.w / 2, h = rowH},
                levelNext = {x = columns.level.x + columns.level.w / 2, y = y, w = columns.level.w / 2, h = rowH},
                color = {x = columns.color.x, y = y, w = columns.color.w, h = rowH}}
            y = y - rowGap
        end
        y = y - groupGap
    end
    return rows, headers
end

local function paletteRect(row)
    local w, h = #palette * 26 + 8, 34
    return {x = 1232 - w, y = row.y - h - 2, w = w, h = h}
end

local function terrain(entry)
    local plot, map = entry.plot, entry.scenario
    rect(46, 88, 733, 540, line)
    rect(47, 89, 731, 538, paper)
    gl.Color(1, 1, 1, 1)
    gl.Texture(root .. entry.key .. ".jpg")
    gl.TexRect(plot.x, plot.y, plot.x + plot.w, plot.y + plot.h)
    gl.Texture(false)

    local grid = {0.20, 0.23, 0.25, 0.20}
    local step = entry.size / 8
    for x = 0, entry.size, step do
        local px = coord(entry, x, entry.z)
        segment(px, plot.y, px, plot.y + plot.h, grid)
        segment(px, plot.y + plot.h, px, plot.y + plot.h + 5, mutedInk)
        if x % (2 * step) == 0 then letter(tostring(x / 8), px, 611, 10, mutedInk, "c") end
    end
    for z = math.ceil((entry.z + 1) / step) * step, entry.z + entry.depth - 1, step do
        local _, py = coord(entry, 0, z)
        segment(plot.x, py, plot.x + plot.w, py, grid)
        segment(plot.x - 5, py, plot.x, py, mutedInk)
    end

    -- Relief, flags, and mineral sites share the same world-to-chart transform.
    for _, deposit in ipairs(map.ladang) do
        local x, y = coord(entry, deposit[1], deposit[2])
        diamond(x, y, 5, hqDark)
        diamond(x, y, 3.5, mine)
    end
    local cfg = slotConfig(entry)
    for team = 0, #map.awal - 1 do
        local startPos = entry.mapinfo.teams[team].startPos
        local x, y = coord(entry, startPos.x, startPos.z)
        local c = cfg[team] and cfg[team].color or 1
        diamond(x, y, 16, ink)
        diamond(x, y, 15, swatchColor(c))
        title("HQ", x, y - 5, 13, light(c) and hqDark or hqLight, "c")
        if #map.awal == 2 or team == 0 then
            local caption = team == 0 and "YOUR HQ" or "ENEMY HQ"
            rect(x - 33, y - 38, 66, 17, paper)
            letter(caption, x, y - 34, 12, ink, "c")
        end
    end
    local x, y = 734, 570
    rect(x - 11, y - 20, 22, 49, paper)
    title("N", x, y + 13, 15, ink, "c")
    gl.Color(ink)
    gl.BeginEnd(GL.TRIANGLES, function()
        gl.Vertex(x, y + 7)
        gl.Vertex(x - 5, y - 9)
        gl.Vertex(x + 5, y - 9)
    end)
    segment(x, y - 9, x, y - 16, ink)

    local scale = plot.w / 4
    segment(68, 113, 68 + scale, 113, ink)
    for i = 0, 4 do
        local tick = 68 + scale * i / 4
        segment(tick, 109, tick, 116, ink)
    end
    letter((entry.size / 32) .. " m", 78 + scale, 109, 11, ink)
    diamond(563, 109, 3.5, mine)
    letter("Iron", 574, 104, 14, ink)
end

local function startMatch()
    if pending then return end
    pending = true
end

local function drawMapPicker(mx, my)
    local r = mapPicker
    local active = mapFocus or inside(mx, my, r)
    rect(r.x, r.y, r.w, r.h, active and activeTile or tile)
    rect(r.x, r.y, r.w, 1, active and blue or line)
    letter("MAP", r.x + 13, r.y + 10, 14, mutedInk)
    segment(r.x + 56, r.y + 8, r.x + 56, r.y + r.h - 8, line)
    letter(maps[selectedMap].name, r.x + 69, r.y + 9, 17, ink)
    local x, y = r.x + r.w - 17, r.y + r.h / 2
    local d = mapFocus and -1 or 1
    segment(x - 5, y + 2 * d, x, y - 3 * d, ink)
    segment(x, y - 3 * d, x + 5, y + 2 * d, ink)
    if not mapFocus then return end

    local bottom = mapOptions[#mapOptions].y
    rect(r.x - 1, bottom - 1, r.w + 2, r.y - 2 - bottom, line)
    for i, option in ipairs(mapOptions) do
        local hover = inside(mx, my, option)
        local fill = hover and actionHover or (i == mapFocus and activeTile or paper)
        rect(option.x, option.y, option.w, option.h, fill)
        rect(option.x, option.y, option.w, 1, line)
        letter(maps[i].name, option.x + 69, option.y + 9, 17, ink)
        if i == selectedMap then rect(x - 3, option.y + option.h / 2 - 3, 6, 6, blue) end
    end
end

local function drawTeams(entry, mx, my)
    local cfg = slotConfig(entry)
    local rows, headers = slotLayout(entry)
    local block = mapFocus or colorFocus
    letter("FACTION", columns.faction.x + columns.faction.w / 2, 478, 11, mutedInk, "c")
    letter("AI LEVEL", columns.level.x + columns.level.w / 2, 478, 11, mutedInk, "c")
    letter("COLOR", columns.color.x + columns.color.w / 2, 478, 11, mutedInk, "c")
    for _, h in ipairs(headers) do
        title(h.label, 821, h.y + 5, 16, ink)
        letter(h.mine and "Your side" or "Opponents", 879, h.y + 6, 12, mutedInk)
        rect(819, h.y + 1, 413, 1, line)
    end
    for _, row in ipairs(rows) do
        local c = cfg[row.slot.team]
        rect(819, row.y, 413, rowH, row.slot.human and activeTile or tile)
        rect(819, row.y, 4, rowH, swatchColor(c.color))
        letter(row.name, columns.name, row.y + 8, 15, ink)

        local f = row.faction
        rect(f.x, f.y + 3, f.w, f.h - 6, (not block and inside(mx, my, f)) and actionHover or paper)
        letter(factionNames[c.faction], f.x + f.w / 2, f.y + 8, 14, ink, "c")

        local l = columns.level
        if row.slot.human then
            letter("Player", l.x + l.w / 2, row.y + 8, 14, mutedInk, "c")
        else
            local hoverPrev = not block and inside(mx, my, row.levelPrev)
            local hoverNext = not block and inside(mx, my, row.levelNext)
            rect(l.x, row.y + 3, l.w, rowH - 6, (hoverPrev or hoverNext) and hoverTile or paper)
            if hoverPrev then rect(l.x, row.y + 3, l.w / 2, rowH - 6, actionHover) end
            if hoverNext then rect(l.x + l.w / 2, row.y + 3, l.w / 2, rowH - 6, actionHover) end
            chevron(l.x + 10, row.y + rowH / 2, -1, c.level > 1 and ink or line)
            chevron(l.x + l.w - 10, row.y + rowH / 2, 1, c.level < #levels and ink or line)
            letter(profiles[levels[c.level]].nama, l.x + l.w / 2, row.y + 8, 14, ink, "c")
        end

        local s = row.color
        local open = colorFocus == row.slot.team
        rect(s.x, s.y + 3, s.w, s.h - 6, (open or (not block and inside(mx, my, s))) and actionHover or paper)
        rect(s.x + 8, s.y + 8, 40, s.h - 16, ink)
        rect(s.x + 9, s.y + 9, 38, s.h - 18, swatchColor(c.color))
        local x, y = s.x + s.w - 14, s.y + s.h / 2
        local d = open and -1 or 1
        segment(x - 4, y + 2 * d, x, y - 2 * d, ink)
        segment(x, y - 2 * d, x + 4, y + 2 * d, ink)
    end
    if colorFocus then
        for _, row in ipairs(rows) do
            if row.slot.team == colorFocus then
                local p = paletteRect(row)
                rect(p.x - 1, p.y - 1, p.w + 2, p.h + 2, line)
                rect(p.x, p.y, p.w, p.h, paper)
                for i = 1, #palette do
                    local r = {x = p.x + 4 + (i - 1) * 26, y = p.y + 5, w = 24, h = 24}
                    if i == cfg[colorFocus].color or inside(mx, my, r) then rect(r.x - 2, r.y - 2, r.w + 4, r.h + 4, ink) end
                    rect(r.x, r.y, r.w, r.h, line)
                    rect(r.x + 1, r.y + 1, r.w - 2, r.h - 2, swatchColor(i))
                end
            end
        end
    end
end

function ActivateMenu()
    if not display then
        display = assert(gl.LoadFont(root .. "fonts/BarlowCondensed-Bold.ttf", 84, 0, 0))
        body = assert(gl.LoadFont(root .. "fonts/Barlow-Medium.ttf", 38, 0, 0))
        keys = {up = sp.GetKeyCode("up"), down = sp.GetKeyCode("down"),
            left = sp.GetKeyCode("left"), right = sp.GetKeyCode("right"),
            enter = sp.GetKeyCode("return"), numpadEnter = sp.GetKeyCode("numpad_enter"),
            escape = sp.GetKeyCode("escape"), space = sp.GetKeyCode("space")}
    end
    onMenu, pending, pressed = true, false, nil
    mapFocus, colorFocus = nil, nil
    config = {}
    seedAcak()
    sp.SetWMCaption("RTS PC | Skirmish")
    local lastMap = sp.GetConfigString(mapSetting, maps[1].key)
    selectedMap = 1
    for i, entry in ipairs(maps) do if entry.key == lastMap then selectedMap = i end end
end

function ActivateGame()
    onMenu, pending = false, false
    sp.SetWMCaption("RTS PC")
end

function Shutdown()
    if display then gl.DeleteFont(display) end
    if body then gl.DeleteFont(body) end
end

function Update()
    if not onMenu or not pending then return end
    local entry = maps[selectedMap]
    local cfg = slotConfig(entry)
    local script = entry.start
    -- Tingkat bawaan pertandingan = tingkat AI pertama; tiap AI juga mendapat tingkat_ai_<tim> sendiri.
    local extra, default = "", nil
    for _, slot in ipairs(entry.slots) do
        local c = cfg[slot.team]
        if not slot.human then
            default = default or levels[c.level]
            extra = extra .. ("tingkat_ai_%d=%s;"):format(slot.team, levels[c.level])
        end
        if c.faction == 2 then extra = extra .. "fraksi_" .. slot.team .. "=2;" end
        local rgb = palette[c.color].rgb
        script = script:gsub("(%[TEAM" .. slot.team .. "%]%s*{[^}]-RgbColor=)[^;]*",
            "%1" .. ("%.2f %.2f %.2f"):format(rgb[1], rgb[2], rgb[3]))
    end
    local found
    script, found = script:gsub("ekonomi=1;", "ekonomi=1;tingkat_ai=" .. (default or "normal") .. ";kembali_menu=1;" .. extra)
    assert(found == 1, "Skirmish start script is missing its economy setting")
    sp.SetConfigString(setting, default or "normal")
    sp.SetConfigString(mapSetting, entry.key)
    saveConfig(entry)
    onMenu, pending = false, false
    sp.Reload(script)
end

function DrawScreen()
    if not onMenu then return end
    local scale, ox, oy, w, h = viewport()
    rect(0, 0, w, h, background)
    local mx, my = boardPoint(sp.GetMouseState())
    gl.PushMatrix()
    gl.Translate(ox, oy, 0)
    gl.Scale(scale, scale, 1)

    title("RTS PC", 47, 662, 32, ink)
    segment(143, 661, 143, 686, line)
    letter("OFFLINE SKIRMISH", 160, 668, 15, mutedInk)
    rect(47, 642, 1185, 1, line)
    rect(exit.x, exit.y, exit.w, exit.h, inside(mx, my, exit) and hoverTile or tile)
    letter("Exit", 1203, 668, 17, ink, "r")
    segment(1212, 671, 1220, 679, mutedInk)
    segment(1212, 679, 1220, 671, mutedInk)

    local entry = maps[selectedMap]
    terrain(entry)
    title(entry.name:upper(), 819, 553, 42, ink)
    local sisi = #entry.scenario.awal / 2
    title("DEATHMATCH", 821, 524, 18, ink)
    letter("Destroy every enemy Command Core", 925, 525, 13, mutedInk)
    letter(("%d vs %d"):format(sisi, sisi), 1230, 525, 15, mutedInk, "r")
    rect(819, 514, 413, 1, line)
    drawTeams(entry, mx, my)

    local hovered = inside(mx, my, deploy) and not colorFocus
    rect(deploy.x, deploy.y, deploy.w, deploy.h, hovered and actionHover or activeTile)
    rect(deploy.x, deploy.y, 3, deploy.h, blue)
    title("START MATCH", deploy.x + 18, deploy.y + 19, 34, ink)
    letter("ENTER", deploy.x + deploy.w - 46, deploy.y + 24, 14, ink, "r")
    local x, y = deploy.x + deploy.w - 24, deploy.y + 31
    segment(x - 9, y, x + 6, y, ink)
    segment(x + 6, y, x, y + 6, ink)
    segment(x + 6, y, x, y - 6, ink)

    rect(47, 66, 1185, 1, line)
    local metres = entry.size / 8
    letter(("%d × %d m"):format(metres, entry.z == 0 and entry.depth / 8 or metres), 47, 39, 14, mutedInk)
    letter("Space  Map list     ← →  Change map     ↑ ↓  All AI level", 1232, 39, 14, mutedInk, "r")
    drawMapPicker(mx, my)
    gl.PopMatrix()
    gl.Color(1, 1, 1, 1)
end

local function actionAt(x, y)
    x, y = boardPoint(x, y)
    if inside(x, y, mapPicker) then return "map" end
    if mapFocus then
        for i, r in ipairs(mapOptions) do if inside(x, y, r) then return {map = maps[i].key} end end
        return "dismiss"
    end
    local entry = maps[selectedMap]
    local rows = slotLayout(entry)
    if colorFocus then
        for _, row in ipairs(rows) do
            if row.slot.team == colorFocus then
                local p = paletteRect(row)
                for i = 1, #palette do
                    if inside(x, y, {x = p.x + 4 + (i - 1) * 26, y = p.y + 5, w = 24, h = 24}) then
                        return {pick = i}
                    end
                end
                if inside(x, y, row.color) then return "dismiss" end
            end
        end
        return "dismiss"
    end
    for _, row in ipairs(rows) do
        local team = row.slot.team
        if inside(x, y, row.faction) then return {faction = team} end
        if not row.slot.human and inside(x, y, row.levelPrev) then return {level = team, step = -1} end
        if not row.slot.human and inside(x, y, row.levelNext) then return {level = team, step = 1} end
        if inside(x, y, row.color) then return {color = team} end
    end
    if inside(x, y, deploy) then return "start" end
    if inside(x, y, exit) then return "exit" end
end

local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k, v in pairs(b) do if a[k] ~= v then return false end end
    return true
end

function IsAbove()
    return onMenu
end

function MousePress(x, y, button)
    if not onMenu or button ~= 1 then return false end
    pressed = actionAt(x, y)
    return pressed ~= nil
end

function MouseRelease(x, y, button)
    local action = pressed
    pressed = nil
    if not onMenu or button ~= 1 or not action or not same(action, actionAt(x, y)) then return end
    local entry = maps[selectedMap]
    local cfg = slotConfig(entry)
    if action == "map" then
        colorFocus = nil
        if mapFocus then mapFocus = nil else mapFocus = selectedMap end
    elseif action == "dismiss" then mapFocus, colorFocus = nil, nil
    elseif action == "start" then startMatch()
    elseif action == "exit" then sp.Quit()
    elseif action.map then
        for i, e in ipairs(maps) do if e.key == action.map then selectedMap = i end end
        mapFocus = nil
    elseif action.faction then
        cfg[action.faction].faction = 3 - cfg[action.faction].faction
        saveConfig(entry)
    elseif action.level then
        local c = cfg[action.level]
        c.level = math.max(1, math.min(#levels, c.level + action.step))
        saveConfig(entry)
    elseif action.color then
        colorFocus = action.color
    elseif action.pick then
        cfg[colorFocus].color = action.pick
        colorFocus = nil
        saveConfig(entry)
    end
end

function KeyPress(key, _, repeatKey)
    if not onMenu then return false end
    if colorFocus then
        if key == keys.escape and not repeatKey then colorFocus = nil end
        return true
    end
    if mapFocus then
        if key == keys.up or key == keys.down then
            mapFocus = math.max(1, math.min(#maps, mapFocus + (key == keys.up and -1 or 1)))
        elseif not repeatKey then
            if key == keys.enter or key == keys.numpadEnter then
                selectedMap, mapFocus = mapFocus, nil
            elseif key == keys.escape or key == keys.space then
                mapFocus = nil
            end
        end
        return true
    end
    if key == keys.up or key == keys.down then
        -- Naik/turunkan tingkat semua AI sekaligus (tombol atas = lebih mudah, seperti daftar lama).
        local entry = maps[selectedMap]
        local cfg = slotConfig(entry)
        for _, slot in ipairs(entry.slots) do
            local c = cfg[slot.team]
            if not slot.human then c.level = math.max(1, math.min(#levels, c.level + (key == keys.up and -1 or 1))) end
        end
        saveConfig(entry)
    elseif key == keys.left or key == keys.right then
        selectedMap = math.max(1, math.min(#maps, selectedMap + (key == keys.left and -1 or 1)))
    elseif key == keys.space and not repeatKey then
        mapFocus = selectedMap
    elseif (key == keys.enter or key == keys.numpadEnter) and not repeatKey then
        startMatch()
    elseif key == keys.escape and not repeatKey then
        sp.Quit()
    else
        return false
    end
    return true
end
