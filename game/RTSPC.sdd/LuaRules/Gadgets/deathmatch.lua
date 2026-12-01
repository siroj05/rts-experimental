function gadget:GetInfo()
    return {name = "Deathmatch", desc = "Ends the match when a side loses all Command Cores", layer = 2, enabled = true}
end

if not gadgetHandler:IsSyncedCode() then return false end

local aturan = VFS.Include("gamedata/skenario.lua")
if not aturan then return false end

local sp = Spring
local langkah = Game.gameSpeed / 2
local pakaiMarkas = sp.GetModOptions().ekonomi == "1"
local markasSemua = VFS.Include("gamedata/fraksi.lua").semua("inti_komando")
local kubu = {[0] = {}, [1] = {}}
local selesai = false

local function jumlahTersisa(ally)
    local jumlah = 0
    for _, team in ipairs(kubu[ally]) do
        if pakaiMarkas then
            for _, def in ipairs(markasSemua) do jumlah = jumlah + sp.GetTeamUnitDefCount(team, def) end
        else
            -- Skenario uji cepat memulai pertandingan dengan kendaraan tempur saja.
            jumlah = jumlah + sp.GetTeamUnitCount(team)
        end
    end
    return jumlah
end

function gadget:GameStart()
    for i in ipairs(aturan.awal) do
        local team = i - 1
        local ally = sp.GetTeamAllyTeamID(team)
        if kubu[ally] then kubu[ally][#kubu[ally] + 1] = team end
    end
    for ally = 0, 1 do
        local tersisa = jumlahTersisa(ally)
        sp.SetGameRulesParam("deathmatch_awal_" .. ally, tersisa)
        sp.SetGameRulesParam("deathmatch_sisa_" .. ally, tersisa)
    end
    sp.SetGameRulesParam("deathmatch_pemenang", -1)
end

function gadget:GameFrame(frame)
    if selesai or frame == 0 or frame % langkah ~= 0 then return end
    local biru, merah = jumlahTersisa(0), jumlahTersisa(1)
    sp.SetGameRulesParam("deathmatch_sisa_0", biru)
    sp.SetGameRulesParam("deathmatch_sisa_1", merah)
    if biru > 0 and merah > 0 then return end
    selesai = true
    local pemenang = biru == 0 and (merah == 0 and -2 or 1) or 0
    sp.SetGameRulesParam("deathmatch_pemenang", pemenang)
    sp.GameOver(pemenang == -2 and {0, 1} or {pemenang})
end
