-- Everything the loading screen shows. The server sends it to the loading screen as the player connects
-- (deferrals.handover), so there's nothing to edit in html/.
Config = {}

Config.ServerName = 'Vanta Core'
Config.Tagline = 'Loading the city. Hang tight, this only takes a moment.'

-- Shown one after another
Config.Tips = {
    'Hold F1 for the radial menu: vehicle, job and citizen actions.',
    'Press TAB for your inventory and HOME for the scoreboard.',
    'Use a radio from your inventory to talk with your crew. Channels 1-10 belong to police and EMS.',
    'L locks and unlocks your vehicle, G starts the engine.',
}
Config.TipInterval = 7 -- seconds

-- Default keys, shown as key caps
Config.Keybinds = {
    { key = 'TAB', label = 'Inventory' },
    { key = 'F1', label = 'Radial menu' },
    { key = 'M', label = 'Phone' },
    { key = 'HOME', label = 'Scoreboard' },
    { key = 'L', label = 'Vehicle locks' },
    { key = 'G', label = 'Engine' },
    { key = 'B', label = 'Seat belt' },
    { key = 'LALT', label = 'Target' },
    { key = '~', label = 'Voice range' },
    { key = 'X', label = 'Hands up' },
}

Config.Music = true         -- Play html/../assets/audio/noncopyright.mp3 (players can mute it)
Config.MusicVolume = 0.05   -- 0 to 1
Config.ShowPlayerName = true -- "Welcome, <name>" with the player's FiveM name
