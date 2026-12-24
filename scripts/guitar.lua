local Guitar = {}
local BASS_COLOR = Color(0.34, 0.78, 1.0, 1.0, 0.12, 0.08, 0.28)

function Guitar.OnFireTear(_, tear, mod, tuning)
    if not tear or not tear.SpawnerEntity then return end
    local player = tear.SpawnerEntity:ToPlayer()
    if not player or not player:HasCollectible(mod.BassGuitar) then return end

    local averageFrequency = tuning.GetAverageFrequency(player)
    local lowFrequency = tuning.GetLowStringFrequency(player)
    local lowBoost = math.max(1.0, math.min(1.65, 48 / math.max(12, lowFrequency)))
    local pitchBoost = math.max(0.85, math.min(1.35, 72 / math.max(25, averageFrequency)))

    tear.CollisionDamage = tear.CollisionDamage * (1.45 * pitchBoost * lowBoost)
    tear.Velocity = tear.Velocity * 0.92
    tear.Scale = math.max(1.15, math.min(1.8, tear.Scale * 1.35 * lowBoost))
    tear.TearFlags = tear.TearFlags | TearFlags.TEAR_PIERCING
    tear.Color = BASS_COLOR
    tear:GetData().BassGuitarShot = true
end

function Guitar.OnEvaluateCache(_, player, cacheFlag, mod)
    if not player:HasCollectible(mod.BassGuitar) then return end
    if cacheFlag == CacheFlag.CACHE_DAMAGE then
        player.Damage = player.Damage * 1.18
    elseif cacheFlag == CacheFlag.CACHE_TEARCOLOR then
        player.TearColor = BASS_COLOR
    end
end

return Guitar
