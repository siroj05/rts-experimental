-- Both faction models provide the same four pairs of indicator pieces.
local gelap, nyala = {}, {}
for i = 1, 4 do
    local nama = string.format("indikator_%02d", i)
    gelap[i], nyala[i] = piece(nama), piece(nama .. "_nyala")
end

local aktif = 0

function SetConversionIndicator(segmen)
    if segmen == aktif then return end
    if aktif ~= 0 then
        Hide(nyala[aktif])
        Show(gelap[aktif])
    end
    aktif = segmen
    if aktif ~= 0 then
        Hide(gelap[aktif])
        Show(nyala[aktif])
    end
end

function script.Create()
    for i = 1, 4 do Hide(nyala[i]) end
end

function script.Deactivate() SetConversionIndicator(0) end
function script.Killed() return 1 end
