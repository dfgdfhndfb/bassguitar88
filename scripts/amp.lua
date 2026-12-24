local Amp = {}
local WAVE_DURATION = 24

local function newWaveSprite()
    local sprite = Sprite()
    sprite:Load("gfx/effects/bass_wave.anm2", true)
    sprite:Play("Idle", true)
    return sprite
end

function Amp.Use(mod, player, tuning)
    local averageFrequency = tuning.GetAverageFrequency(player)
    local lowFrequency = tuning.GetLowStringFrequency(player)
    local tuningPower = math.max(0.85, math.min(2.0,
        (68 / math.max(20, averageFrequency)) * (45 / math.max(12, lowFrequency))))

    table.insert(mod.ActiveBassWaves, {
        position = Vector(player.Position.X, player.Position.Y),
        frame = 0,
        previousRadius = 0,
        maxRadius = 150 + tuningPower * 35,
        damage = player.Damage * (2.2 + tuningPower),
        source = EntityRef(player),
        hit = {},
        sprite = newWaveSprite(),
        power = tuningPower
    })
    return true
end

function Amp.Update(mod)
    local waves = mod.ActiveBassWaves
    if not waves or #waves == 0 then return end
    for waveIndex = #waves, 1, -1 do
        local wave = waves[waveIndex]
        wave.frame = wave.frame + 1
        local progress = math.min(1, wave.frame / WAVE_DURATION)
        local currentRadius = wave.maxRadius * (1 - (1 - progress) * (1 - progress))
        local enemies = Isaac.FindInRadius(wave.position, currentRadius + 48, EntityPartition.ENEMY)

        for _, entity in ipairs(enemies) do
            local npc = entity:ToNPC()
            if npc and npc:Exists() and not npc:IsDead() and npc:IsVulnerableEnemy() then
                local delta = npc.Position - wave.position
                local distance = delta:Length()
                local size = npc.Size or 10
                local crossed = distance + size >= wave.previousRadius and distance - size <= currentRadius
                if crossed and not wave.hit[npc.InitSeed] then
                    wave.hit[npc.InitSeed] = true
                    npc:TakeDamage(wave.damage, 0, wave.source, 0)
                    if distance > 0 then npc.Velocity = npc.Velocity + delta:Resized(5.5 + wave.power * 2.0) end
                end
            end
        end

        wave.previousRadius = currentRadius
        if wave.frame >= WAVE_DURATION then table.remove(waves, waveIndex) end
    end
end

function Amp.Render(mod)
    for _, wave in ipairs(mod.ActiveBassWaves or {}) do
        local progress = math.min(1, wave.frame / WAVE_DURATION)
        local radius = wave.maxRadius * (1 - (1 - progress) * (1 - progress))
        local alpha = math.max(0, 1 - progress)
        wave.sprite.Scale = Vector(radius / 64, radius / 64)
        wave.sprite.Color = Color(0.48, 0.88, 1.0, alpha, 0.10, 0.20, 0.35)
        wave.sprite:Render(Isaac.WorldToScreen(wave.position))
    end
end

return Amp
