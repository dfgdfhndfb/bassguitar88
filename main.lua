local mod = RegisterMod("Bass Guitar Apocalypse", 1)

mod.BassGuitar = Isaac.GetItemIdByName("Bass Guitar")
mod.TuningComic = Isaac.GetItemIdByName("Tuning Comic")
mod.BassAmp = Isaac.GetItemIdByName("Bass Amp")
mod.ActiveBassWaves = {}

local Tuning = include("scripts.tuning")
local Guitar = include("scripts.guitar")
local Amp = include("scripts.amp")

function mod:OnFireTear(tear)
    Guitar.OnFireTear(nil, tear, mod, Tuning)
end
mod:AddCallback(ModCallbacks.MC_POST_FIRE_TEAR, mod.OnFireTear)

function mod:OnEvaluateCache(player, cacheFlag)
    Guitar.OnEvaluateCache(nil, player, cacheFlag, mod)
end
mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, mod.OnEvaluateCache)

function mod:OnComicUsed(item, rng, player)
    if item ~= mod.TuningComic then return end
    local data = player:GetData()
    data.BassTuningMenuOpen = not data.BassTuningMenuOpen
    data.BassTuningSelectedString = data.BassTuningSelectedString or 1
    return { Discharge = false, Remove = false, ShowAnim = true }
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.OnComicUsed, mod.TuningComic)

function mod:OnPlayerUpdate(player)
    local data = player:GetData()
    if not data.BassTuningMenuOpen then return end
    local controller = player.ControllerIndex
    local selected = data.BassTuningSelectedString or 1
    local tuning = Tuning.GetPlayerTuning(player)

    if Input.IsButtonTriggered(Keyboard.KEY_UP, controller) then
        selected = math.max(1, selected - 1)
    elseif Input.IsButtonTriggered(Keyboard.KEY_DOWN, controller) then
        selected = math.min(#tuning.strings, selected + 1)
    end

    local offset = tuning.strings[selected].semitoneOffset
    if Input.IsButtonTriggered(Keyboard.KEY_LEFT, controller) then
        Tuning.SetStringSemitones(player, selected, offset - 1)
    elseif Input.IsButtonTriggered(Keyboard.KEY_RIGHT, controller) then
        Tuning.SetStringSemitones(player, selected, offset + 1)
    end

    if Input.IsButtonTriggered(Keyboard.KEY_ENTER, controller) or Input.IsButtonTriggered(Keyboard.KEY_ESCAPE, controller) then
        data.BassTuningMenuOpen = false
    end
    data.BassTuningSelectedString = selected
end
mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, mod.OnPlayerUpdate)

function mod:OnAmpUsed(item, rng, player)
    if item ~= mod.BassAmp then return end
    Amp.Use(mod, player, Tuning)
    return { Discharge = true, Remove = false, ShowAnim = true }
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.OnAmpUsed, mod.BassAmp)

function mod:OnUpdate()
    Amp.Update(mod)
end
mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.OnUpdate)

function mod:RenderBassEffects()
    Amp.Render(mod)
    local player = Isaac.GetPlayer(0)
    if not player or not player:Exists() then return end
    local data = player:GetData()
    if not data.BassTuningMenuOpen then return end

    local tuning = Tuning.GetPlayerTuning(player)
    local selected = data.BassTuningSelectedString or 1
    Isaac.RenderText("BASS TUNING COMIC", 46, 38, 0.40, 0.88, 1.0, 1)
    Isaac.RenderText("UP / DOWN: select string     LEFT / RIGHT: tune", 46, 54, 1, 1, 1, 1)
    for i, stringData in ipairs(tuning.strings) do
        local marker = (i == selected) and ">" or " "
        local line = string.format("%s %d   %-3s   %+d semitones   %.2f Hz",
            marker, i, stringData.note, stringData.semitoneOffset, stringData.frequency)
        local color = (i == selected) and 1 or 0.75
        Isaac.RenderText(line, 58, 76 + (i - 1) * 18, color, 0.95, 1, 1)
    end
    Isaac.RenderText("ENTER / ESC: close comic", 46, 158, 0.85, 0.9, 1, 1)
end
mod:AddCallback(ModCallbacks.MC_POST_RENDER, mod.RenderBassEffects)

return mod
