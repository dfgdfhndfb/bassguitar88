local Amp = {}

function Amp.Use(mod, player, tuning)
    local averageFrequency = tuning.GetAverageFrequency(player)
    local lowFrequency = tuning.GetLowStringFrequency(player)

    -- Lower tunings emphasize the shockwave's damage; the result remains capped.
    local tuningPower = math.max(0.8, math.min(1.8, 70 / math.max(18, averageFrequency)))
    local lowEndPower = math.max(1.0, math.min(1.5, 48 / math.max(12, lowFrequency)))
    local damage = player.Damage * (2.5 + tuningPower * lowEndPower)

    local projectileCount = 12
    local speed = 8 + tuningPower

    for i = 0, projectileCount - 1 do
        local angle = (360 / projectileCount) * i
        local velocity = Vector.FromAngle(angle):Resized(speed)
        local entity = Isaac.Spawn(
            EntityType.ENTITY_TEAR,
            TearVariant.BLUE,
            0,
            player.Position,
            velocity,
            player
        )

        local tear = entity:ToTear()
        if tear then
            tear.CollisionDamage = damage
            tear.FallingSpeed = -8
            tear.FallingAcceleration = 0.5
            tear.Scale = 1.1 + tuningPower * 0.15
            tear.Color = Color(0.25, 0.65, 1.0, 1.0, 0.08, 0.12, 0.3)
        end
    end

    return true
end

return Amp
