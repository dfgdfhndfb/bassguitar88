local Tuning = {}

-- Frequencies are calculated with equal temperament (A4 = 440 Hz).
-- Default setup is a standard four-string bass: E1-A1-D2-G2.
local DEFAULT_STRINGS = {
    { name = "E", octave = 1, midi = 28 },
    { name = "A", octave = 1, midi = 33 },
    { name = "D", octave = 2, midi = 38 },
    { name = "G", octave = 2, midi = 43 }
}

local function midiToFrequency(midi)
    return 440 * (2 ^ ((midi - 69) / 12))
end

function Tuning.CreateDefault()
    local result = { strings = {} }
    for i, stringData in ipairs(DEFAULT_STRINGS) do
        result.strings[i] = {
            name = stringData.name,
            octave = stringData.octave,
            midi = stringData.midi,
            semitoneOffset = 0,
            frequency = midiToFrequency(stringData.midi),
            note = stringData.name .. tostring(stringData.octave)
        }
    end
    return result
end

function Tuning.GetPlayerTuning(player)
    local data = player:GetData()
    if not data.BassTuning then
        data.BassTuning = Tuning.CreateDefault()
    end

    for _, stringData in ipairs(data.BassTuning.strings) do
        stringData.frequency = midiToFrequency(stringData.midi + stringData.semitoneOffset)
        stringData.note = stringData.name .. tostring(stringData.octave)
    end

    return data.BassTuning
end

function Tuning.SetStringSemitones(player, stringIndex, semitones)
    local tuning = Tuning.GetPlayerTuning(player)
    local stringData = tuning.strings[stringIndex]
    if not stringData then
        return false
    end

    -- Deliberately supports deep drop tunings; there is no artificial E-string floor.
    stringData.semitoneOffset = math.max(-36, math.min(24, math.floor(semitones)))
    stringData.frequency = midiToFrequency(stringData.midi + stringData.semitoneOffset)
    return true
end

function Tuning.GetAverageFrequency(player)
    local tuning = Tuning.GetPlayerTuning(player)
    local total = 0
    for _, stringData in ipairs(tuning.strings) do
        total = total + stringData.frequency
    end
    return total / math.max(1, #tuning.strings)
end

function Tuning.GetLowStringFrequency(player)
    local tuning = Tuning.GetPlayerTuning(player)
    local lowest = math.huge
    for _, stringData in ipairs(tuning.strings) do
        lowest = math.min(lowest, stringData.frequency)
    end
    return lowest
end

return Tuning
