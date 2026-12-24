local Guitar = {}

function Guitar.OnTearInit(mod, tear, tuning)
    if not tear or not tear.SpawnerEntity then
        return
    end

    local player = tear.SpawnerEntity:ToPlayer()
    if not player or not player:HasCollectible(mod.BassGuitar) then
        return
    end

    -- First playable layer: normal tears are re-shaped into bass shots.
    -- Damage and projectile speed respond to the live tuning data.
    local averageFrequency = tuning.GetAverageFrequency(player)
    local lowFrequency = tuning.GetLowStringFrequency(player)
    local frequencyFactor = math.max(0.65, math.min(1.55, 75 / math.max(20, averageFrequency)))
    local lowEndFactor = math.max(1, math.min(1.4, 55 / math.max(15, lowFrequency)))

    tear.CollisionDamage = tear.CollisionDamage * (0.85 + frequencyFactor * 0.25)
    tear.Velocity = tear.Velocity * (0.9 + frequencyFactor * 0.1)
    tear.Scale = math.max(0.8, math.min(1.5, tear.Scale * (0.9 + lowEndFactor * 0.15)))
    tear.Color = Color(0.35, 0.78, 1.0, 1.0, 0.08, 0.18, 0.35)
end

return Guitar
