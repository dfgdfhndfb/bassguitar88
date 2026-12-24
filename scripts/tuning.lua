local Tuning = {}
local DEFAULT_STRINGS = {
    { name = "E", midi = 28 },
    { name = "A", midi = 33 },
    { name = "D", midi = 38 },
    { name = "G", midi = 43 }
}
local NOTE_NAMES = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"}

local function midiToFrequency(midi)
    return 440 * (2 ^ ((midi - 69) / 12))
end

local function refreshString(stringData)
    local midi = stringData.midi + stringData.semitoneOffset
    stringData.note = NOTE_NAMES[(midi % 12) + 1] .. tostring(math.floor(midi / 12) - 1)
    stringData.frequency = midiToFrequency(midi)
end

function Tuning.CreateDefault()
    local result = { strings = {} }
    for i, stringData in ipairs(DEFAULT_STRINGS) do
        result.strings[i] = { name = stringData.name, midi = stringData.midi, semitoneOffset = 0 }
        refreshString(result.strings[i])
    end
    return result
end

function Tuning.GetPlayerTuning(player)
    local data = player:GetData()
    if not data.BassTuning then data.BassTuning = Tuning.CreateDefault() end
    for _, stringData in ipairs(data.BassTuning.strings) do refreshString(stringData) end
    return data.BassTuning
end

function Tuning.SetStringSemitones(player, stringIndex, semitones)
    local tuning = Tuning.GetPlayerTuning(player)
    local stringData = tuning.strings[stringIndex]
    if not stringData then return false end
    stringData.semitoneOffset = math.max(-36, math.min(24, math.floor(semitones)))
    refreshString(stringData)
    return true
end

function Tuning.GetAverageFrequency(player)
    local tuning = Tuning.GetPlayerTuning(player)
    local total = 0
    for _, stringData in ipairs(tuning.strings) do total = total + stringData.frequency end
    return total / math.max(1, #tuning.strings)
end

function Tuning.GetLowStringFrequency(player)
    local tuning = Tuning.GetPlayerTuning(player)
    local lowest = math.huge
    for _, stringData in ipairs(tuning.strings) do lowest = math.min(lowest, stringData.frequency) end
    return lowest
end

return Tuning
