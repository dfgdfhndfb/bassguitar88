local Amp = {}

local WAVE_DURATION = 22

function Amp.Use(mod, player, tuning)
    local averageFrequency = tuning.GetAverageFrequency(player)
    local lowFrequency = tuning.GetLowStringFrequency(player)

    -- A lower average pitch and a lower lowest string both increase the amp's output.
    local averageBoost = math.max(0.8, math.min(1.7, 68 / math.max(20, averageFrequency)))
    local lowEndBoost = math.max(0.9, math.min(1.65, 45 / math.max(12, lowFrequency)))
    local tuningPower = math.max(0.75, math.min(2.1, averageBoost * lowEndBoost))

    local wave = {
        position = Vector(player.Position.X, player.Position.Y),
        frame = 0,
        previousRadius = 0,
        maxRadius = 145 + tuningPower * 32,
        damage = player.Damage * (2.0 + tuningPower * 0.85),
        source = EntityRef(player),
        hit = {}
    }

    mod.ActiveBassWaves = mod.ActiveBassWaves or {}
    table.insert(mod.ActiveBassWaves, wave)

    -- The native shockwave handles the visible circular pulse and knockback.
    -- The expanding damage ring below makes the result respond to the chosen tuning.
    local visualEntity = Isaac.Spawn(
        EntityType.ENTITY_EFFECT,
        EffectVariant.SHOCKWAVE,
        0,
        player.Position,
        Vector(0, 0),
        player
    )

    if visualEntity and visualEntity:Exists() then
        local shockwave = visualEntity:ToEffect()
        if shockwave then
            shockwave:SetRadii(12, wave.maxRadius)
        end
        visualEntity:SetColor(Color(0.40, 0.82, 1.0, 0.9, 0.08, 0.18, 0.35), WAVE_DURATION, 1, true, false)
    end

    return true
end

function Amp.Update(mod)
    local waves = mod.ActiveBassWaves
    if not waves or #waves == 0 then
        return
    end

    for waveIndex = #waves, 1, -1 do
        local wave = waves[waveIndex]
        wave.frame = wave.frame + 1

        local progress = math.min(1, wave.frame / WAVE_DURATION)
        -- Fast attack, then a smooth outward decay.
        local easedProgress = 1 - (1 - progress) * (1 - progress)
        local currentRadius = wave.maxRadius * easedProgress
        local enemies = Isaac.FindInRadius(wave.position, currentRadius + 65, EntityPartition.ENEMY)

        for _, entity in ipairs(enemies) do
            local npc = entity:ToNPC()
            if npc and npc:Exists() and not npc:IsDead() and npc:IsVulnerableEnemy() then
                local distance = (npc.Position - wave.position):Length()
                local enemySize = npc.Size or 10
                local crossedByWave = distance + enemySize >= wave.previousRadius
                    and distance - enemySize <= currentRadius

                if crossedByWave and not wave.hit[npc.InitSeed] then
                    wave.hit[npc.InitSeed] = true
                    npc:TakeDamage(wave.damage, 0, wave.source, 0)
                end
            end
        end

        wave.previousRadius = currentRadius
        if wave.frame >= WAVE_DURATION then
            table.remove(waves, waveIndex)
        end
    end
end

return Amp
