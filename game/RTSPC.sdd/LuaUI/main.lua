local aturan = VFS.Include("gamedata/skenario.lua")
if not aturan then return end
local hud = VFS.Include("LuaUI/hud.lua")
local batangHp = VFS.Include("LuaUI/batang_hp.lua")
local fogPerang = VFS.Include("LuaUI/fog_perang.lua")
local formasi = VFS.Include("LuaUI/formasi.lua")
local pilihTempur = VFS.Include("LuaUI/pilih_tempur.lua")
local awanBayang = VFS.Include("LuaUI/awan_bayang.lua")
local baca = Spring.GetGameRulesParam
-- Warna kubu untuk HUD = warna tim pertama di kubu itu (pilihan menu skirmish), cadangan biru/merah.
local warnaTim = {
    [0] = {0.40, 0.76, 1.00},
    [1] = {1.00, 0.52, 0.43},
}
for kubu = 0, 1 do
    local tim = (Spring.GetTeamList(kubu) or {})[1]
    if tim then
        local r, g, b = Spring.GetTeamColor(tim)
        if r then warnaTim[kubu] = {r, g, b} end
    end
end
-- Kursor buatan sendiri ada di anims/ (tools/buat_kursor.py). Attack Move (Fight) dipetakan eksplisit ke
-- cursorfight; kursor lain dimuat engine menurut nama file.
if Spring.AssignMouseCursor then
    Spring.AssignMouseCursor("Fight", "cursorfight", true)
    Spring.AssignMouseCursor("Area attack", "cursorareaattack", true)
end
-- Lingkaran perawatan unit untuk Command Core sendiri dan sekutu.
local defMarkas, radiusZona -- semua Command Core (Fraksi 1 dan 2)
for id, ud in pairs(UnitDefs) do
    if (ud.customParams.dasar or ud.name) == "inti_komando" then
        defMarkas = defMarkas or {}
        defMarkas[#defMarkas + 1] = id
        radiusZona = tonumber(ud.customParams.radius_zona)
    end
end
local opsi = Spring.GetModOptions()
local ekonomi = opsi.ekonomi == "1"
local function kembaliSkirmish() Spring.Reload("") end
local dariSkirmish = opsi.kembali_menu == "1" and not Spring.IsReplay()
local menuJeda = dariSkirmish and VFS.Include("LuaUI/menu_jeda.lua")
local esc = Spring.GetKeyCode("escape")
local tombolPutar = Spring.GetKeyCode("r")
local profiles = VFS.Include("gamedata/profil_ai.lua")
local ekstraktor
for id, def in pairs(UnitDefs) do
    if def.name == "ekstraktor_besi" then
        ekstraktor = id
        break
    end
end
local ladang = aturan.ladang
local siapKamera = false
local shown = false

local function mulaiUlang()
    local start = VFS.LoadFile(aturan.startScript or "gamedata/skenario/bukit-start.txt")
    if profiles[opsi.tingkat_ai] then
        start = start:gsub("ekonomi=1;", "ekonomi=1;tingkat_ai=" .. opsi.tingkat_ai .. ";")
    end
    if opsi.kembali_menu == "1" then
        start = start:gsub("ekonomi=1;", "ekonomi=1;kembali_menu=1;")
    end
    for k, v in pairs(opsi) do
        if k:match("^fraksi_%d+$") or k:match("^tingkat_ai_%d+$") then
            start = start:gsub("ekonomi=1;", "ekonomi=1;" .. k .. "=" .. v .. ";")
        end
    end
    -- Warna tim pilihan menu ikut ke pertandingan ulang.
    for _, t in ipairs(Spring.GetTeamList() or {}) do
        local r, g, b = Spring.GetTeamColor(t)
        if r then
            start = start:gsub("(%[TEAM" .. t .. "%]%s*{[^}]-RgbColor=)[^;]*", "%1" .. ("%.2f %.2f %.2f"):format(r, g, b))
        end
    end
    if not ekonomi then start = start:gsub("ekonomi=1;", "") end
    Spring.Reload(start)
end

function Update()
    if shown then
        pilihTempur.Update()
        hud.Update()
        return
    end
    if Spring.GetGameFrame() < 2 then return end
    if ekonomi and not Spring.GetSpectatingState() then
        if not siapKamera then
            Spring.SendCommands("viewta")
            siapKamera = true
            return
        end
        local tim = Spring.GetMyTeamID()
        local x, y, z = Spring.GetTeamStartPosition(tim)
        local view = Spring.GetCameraState()
        local offset = aturan.awal[tim + 1].kamera
        view.px, view.py, view.pz = x + offset[1], y, z + offset[2]
        view.height = 660
        view.angle = math.rad(37) -- Sudut dari vertikal pada kamera overhead Recoil.
        Spring.SetCameraState(view, 0)
    else
        local view = {name = "ov", px = Game.mapSizeX * 0.5, py = 0, pz = Game.mapSizeZ * 0.5}
        Spring.SetCameraState(view, 0)
    end
    hud.Initialize(mulaiUlang, dariSkirmish and kembaliSkirmish)
    fogPerang.Initialize()
    awanBayang.Initialize()
    shown = true
end

function Shutdown()
    if shown then
        hud.Shutdown()
        fogPerang.Shutdown()
        awanBayang.Shutdown()
    end
end

function LayoutButtons(_, _, _, perintah)
    hud.LayoutCommands(perintah)
    -- Sisakan deskripsi dan pintasan Recoil. Semua tombol visual digambar di HUD.
    return "", 2, 2, {}, {}, {}, {}, {}, {}, {}, {}
end

function IsAbove(x, y)
    return (menuJeda and menuJeda.terbuka) or hud.IsAbove(x, y)
end

function MousePress(x, y, button)
    if menuJeda and menuJeda.terbuka then return menuJeda.MousePress(x, y, button) end
    if hud.MousePress(x, y, button) then return true end
    return formasi.MousePress(x, y, button)
end

function MouseMove(x, y, _, _, button)
    if not (menuJeda and menuJeda.terbuka) and not hud.IsAbove(x, y) and not Spring.IsAboveMiniMap(x, y) then
        formasi.MouseMove(x, y, button)
    end
end

function MouseRelease(x, y, button)
    if menuJeda and menuJeda.terbuka then return menuJeda.MouseRelease(x, y, button) end
    formasi.MouseRelease(x, y, button, hud.IsAbove(x, y))
end

function MouseWheel(up)
    if menuJeda and menuJeda.terbuka then return true end
    return hud.MouseWheel(up)
end

function KeyRelease()
    formasi.KeyRelease()
end

function KeyPress(key, _, ulang)
    if key == esc then formasi.Cancel() end
    -- R memutar bangunan 90 derajat saat sedang memasang (✅ user 2026-11-29: "tombol r untuk rotate bangunan").
    if key == tombolPutar and shown and not (menuJeda and menuJeda.terbuka) then
        local _, cmd = Spring.GetActiveCommand()
        if cmd and cmd < 0 then
            if not ulang then Spring.SetBuildFacing((Spring.GetBuildFacing() + 1) % 4) end
            return true
        end
    end
    if not menuJeda or not shown then return false end
    if menuJeda.terbuka then return menuJeda.KeyPress(key, ulang) end
    if key ~= esc or baca("deathmatch_pemenang") ~= -1 then return false end
    if not ulang then menuJeda.Buka(mulaiUlang, kembaliSkirmish) end
    return true
end

function CommandNotify(cmd, params, options)
    if menuJeda and menuJeda.terbuka then return true end
    if cmd == CMD.ATTACK then hud.AttackFeedback(params, options) end
    if not ekonomi or cmd ~= -ekstraktor or #params < 3 then return false end
    local x, z, hadap = params[1], params[3], params[4] or 0
    for _, t in ipairs(ladang) do
        local bx, y, bz = Spring.Pos2BuildPos(ekstraktor, t[1], 0, t[2], hadap)
        if (bx - x)^2 + (bz - z)^2 <= 32^2 then
            if Spring.TestBuildOrder(ekstraktor, bx, y, bz, hadap) == 0 then
                hud.Pesan("This iron deposit is blocked.")
                return true
            end
            Spring.GiveOrder(cmd, {bx, y, bz, hadap}, options and options.coded or 0)
            return true
        end
    end
    hud.Pesan("Place the Iron Extractor on a yellow deposit marker.")
    return true
end

function DrawWorld()
    if not shown then return end
    awanBayang.DrawWorld()
    gl.DepthTest(true)
    gl.LineWidth(2)
    formasi.DrawWorld()
    if ekonomi then
        gl.Color(0.95, 0.72, 0.30, 0.95)
        for _, t in ipairs(ladang) do
            local x, y, z = Spring.Pos2BuildPos(ekstraktor, t[1], 0, t[2], 0)
            gl.DrawGroundCircle(x, y + 3, z, 19, 4)
        end
    end
    if defMarkas and radiusZona then
        gl.Color(0.30, 0.85, 0.78, 0.45)
        for _, t in ipairs(Spring.GetTeamList(Spring.GetMyAllyTeamID()) or {}) do
            for _, u in ipairs(Spring.GetTeamUnitsByDefs(t, defMarkas) or {}) do
                local x, y, z = Spring.GetUnitPosition(u)
                if x then gl.DrawGroundCircle(x, y, z, radiusZona, 96) end
            end
        end
    end
    hud.DrawRally()
    hud.DrawWeaponRanges()
    batangHp.DrawWorld()
    gl.LineWidth(1)
    gl.DepthTest(false)
    gl.Color(1, 1, 1, 1)
end

function DrawScreen(lebar, tinggi)
    if not shown then return end
    hud.Draw(lebar, tinggi, ekonomi, warnaTim)
    if menuJeda and menuJeda.terbuka then menuJeda.Draw() end
    gl.Color(1, 1, 1, 1)
end
