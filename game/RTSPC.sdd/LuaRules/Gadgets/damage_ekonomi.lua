function gadget:GetInfo()
    return {name = "Raid Damage", desc = "Adds raider damage against economic buildings", enabled = true}
end

if not gadgetHandler:IsSyncedCode() then return end

local fraksi = VFS.Include("gamedata/fraksi.lua")
local ekonomi, bonus = {}, {}
for _, nama in ipairs({"ekstraktor_besi", "pompa_minyak", "konverter_besi"}) do
    for _, id in ipairs(fraksi.semua(nama)) do ekonomi[id] = true end
end
for id, def in pairs(WeaponDefs) do bonus[id] = tonumber(def.customParams.bonus_ekonomi) end

function gadget:UnitPreDamaged(_, def, _, damage, _, weapon)
    local kali = ekonomi[def] and bonus[weapon]
    return kali and damage * kali or damage
end
