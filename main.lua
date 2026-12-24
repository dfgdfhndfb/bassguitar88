local mod = RegisterMod("Bass Guitar Apocalypse", 1)

mod.BassGuitar = Isaac.GetItemIdByName("Bass Guitar")
mod.TuningComic = Isaac.GetItemIdByName("Tuning Comic")
mod.BassAmp = Isaac.GetItemIdByName("Bass Amp")
mod.ActiveBassWaves = {}

local Tuning = include("scripts.tuning")
local Guitar = include("scripts.guitar")
local Amp = include("scripts.amp")

mod.Tuning = Tuning

function mod:OnTearInit(tear)
    Guitar.OnTearInit(mod, tear, Tuning)
end
mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, mod.OnTearInit)

function mod:OnComicUsed(item, rng, player, useFlags, activeSlot)
    if item ~= mod.TuningComic then
        return
    end

    local data = player:GetData()
    data.BassTuningMenuOpen = not data.BassTuningMenuOpen
    return {
        Discharge = false,
        Remove = false,
        ShowAnim = true
    }
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.OnComicUsed, mod.TuningComic)

function mod:OnAmpUsed(item, rng, player, useFlags, activeSlot)
    if item ~= mod.BassAmp then
        return
    end

    Amp.Use(mod, player, Tuning)
    return true
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.OnAmpUsed, mod.BassAmp)

function mod:OnUpdate()
    Amp.Update(mod)
end
mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.OnUpdate)

function mod:RenderTuningComic()
    local player = Isaac.GetPlayer(0)
    if not player or not player:Exists() then
        return
    end

    local data = player:GetData()
    if not data.BassTuningMenuOpen then
        return
    end

    local tuning = Tuning.GetPlayerTuning(player)
    Isaac.RenderText("BASS TUNING / COMIC", 42, 48, 0.45, 0.85, 1.0, 1)
    Isaac.RenderText("String     Note       Frequency", 42, 62, 1, 1, 1, 1)

    for i, stringData in ipairs(tuning.strings) do
        local line = string.format("%d            %s       %.2f Hz", i, stringData.note, stringData.frequency)
        Isaac.RenderText(line, 42, 62 + i * 14, 1, 1, 1, 1)
    end

    Isaac.RenderText("Comic interface prototype - tuning controls are being implemented.", 42, 140, 0.75, 0.85, 1, 1)
    Isaac.RenderText("Use the Tuning Comic again to close.", 42, 154, 0.75, 0.85, 1, 1)
end
mod:AddCallback(ModCallbacks.MC_POST_RENDER, mod.RenderTuningComic)

return mod
