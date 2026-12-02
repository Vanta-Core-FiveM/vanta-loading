-- vanta-loading server: hands the loading screen its text from config.lua as the player connects
-- (the screen reads it from window.nuiHandoverData). Only config text and the player's own name are sent.

Loading = {}

--- The player's name made safe to show: no control characters or markup, short.
local function cleanName(name)
    name = tostring(name or ''):gsub('[%c<>&"\']', ''):gsub('^%s+', ''):gsub('%s+$', '')
    return name:sub(1, 32)
end
Loading.CleanName = cleanName

function Loading.Handover(name)
    local tips = {}
    for i, tip in ipairs(Config.Tips) do tips[i] = tostring(tip) end
    local keys = {}
    for i, k in ipairs(Config.Keybinds) do keys[i] = { key = tostring(k.key), label = tostring(k.label) } end
    return {
        vantaLoading = true,
        serverName = tostring(Config.ServerName),
        tagline = tostring(Config.Tagline or ''),
        tips = tips,
        tipInterval = tonumber(Config.TipInterval) or 7,
        keybinds = keys,
        music = Config.Music == true,
        musicVolume = math.max(0, math.min(1, tonumber(Config.MusicVolume) or 0)),
        playerName = Config.ShowPlayerName and cleanName(name) or nil,
    }
end

AddEventHandler('playerConnecting', function(name, _, deferrals)
    deferrals.handover(Loading.Handover(name))
end)
