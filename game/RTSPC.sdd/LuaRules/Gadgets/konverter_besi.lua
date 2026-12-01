function gadget:GetInfo()
    return {name = "Iron Converter", desc = "Converts energy above a reserve into iron", enabled = true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local sp = Spring
local interval = 15
local detik = interval / Game.gameSpeed
local opsi = sp.GetModOptions()
local cadanganAI = VFS.Include("LuaRules/ai/ekonomi_konverter.lua").cadanganEnergi
local timAI = {}
local tarif = {}
for _, nama in ipairs({"konverter_besi", "konverter_besi_f2"}) do
    local def = UnitDefNames[nama]
    local params = def.customParams
    tarif[def.id] = {
        energi = tonumber(params.konversi_energi) * detik,
        besi = tonumber(params.konversi_besi) * detik,
        cadangan = tonumber(params.cadangan_energi),
    }
end
local konverter = {}

local function tampil(unit, kondisi, segmen)
    if kondisi.segmen == segmen then return end
    kondisi.segmen = segmen
    local env = sp.UnitScript.GetScriptEnv(unit)
    sp.UnitScript.CallAsUnit(unit, env.SetConversionIndicator, segmen)
end

function gadget:UnitFinished(unit, unitDef)
    if tarif[unitDef] then konverter[unit] = {segmen = 0, tarif = tarif[unitDef]} end
end

function gadget:Initialize()
    if opsi.lawanuji == "1" and opsi.ekonomi == "1" then
        for _, tim in ipairs(sp.GetTeamList()) do
            local _, _, _, dikendalikanAI = sp.GetTeamInfo(tim, false)
            timAI[tim] = dikendalikanAI
        end
    end
    for _, unit in ipairs(sp.GetAllUnits()) do
        if not sp.GetUnitIsBeingBuilt(unit) then self:UnitFinished(unit, sp.GetUnitDefID(unit)) end
    end
end

function gadget:UnitDestroyed(unit) konverter[unit] = nil end

function gadget:GameFrame(frame)
    local bayar = frame % interval == 0
    for unit, kondisi in pairs(konverter) do
        local aktif = sp.GetUnitIsActive(unit) and not sp.GetUnitIsStunned(unit)
        if aktif and bayar then
            local biaya = kondisi.tarif
            local tim = sp.GetUnitTeam(unit)
            local stokEnergi = sp.GetTeamResources(tim, "energy")
            local stokBesi, kapasitasBesi = sp.GetTeamResources(tim, "metal")
            local porsi = 0
            if timAI[tim] then
                porsi = math.min(1, (stokEnergi - cadanganAI) / biaya.energi, (kapasitasBesi - stokBesi) / biaya.besi)
            elseif stokEnergi >= biaya.cadangan + biaya.energi and stokBesi + biaya.besi <= kapasitasBesi then
                porsi = 1
            end
            if porsi > 0 and sp.UseUnitResource(unit, "e", biaya.energi * porsi) then
                sp.AddUnitResource(unit, "m", biaya.besi * porsi)
                kondisi.mulai = kondisi.mulai or frame
            else
                kondisi.mulai = nil
            end
        elseif not aktif then
            kondisi.mulai = nil
        end
        local segmen = kondisi.mulai and (math.floor((frame - kondisi.mulai) * 4 / Game.gameSpeed) % 4 + 1) or 0
        tampil(unit, kondisi, segmen)
    end
end
