-- Tests for vanta-loading, run with stock Lua 5.4: the server's handover, and that the page loads nothing from
-- outside the resource. Usage (from the repo root): lua tools/test_server.lua
local failures, passes = 0, 0
local realPrint = print
local function check(name, cond, detail)
    if cond then passes = passes + 1 else
        failures = failures + 1
        realPrint('FAIL ' .. name .. (detail ~= nil and (': ' .. tostring(detail)) or ''))
    end
end
print = function() end

local handlers = {}
function AddEventHandler(name, fn) handlers[name] = fn end
dofile('config.lua')
dofile('server/main.lua')

local function connect(name)
    local handed
    handlers.playerConnecting(name, function() end, { handover = function(data) handed = data end, defer = function() end, done = function() end })
    return handed
end

-- ── handover ──
local d = connect('Jordan')
check('the server hands the screen its text', d and d.vantaLoading == true)
check('server name and tagline from config', d.serverName == Config.ServerName and d.tagline == Config.Tagline)
check('tips and keys from config', #d.tips == #Config.Tips and #d.keybinds == #Config.Keybinds and d.keybinds[1].key == Config.Keybinds[1].key)
check('music settings', d.music == Config.Music and d.musicVolume >= 0 and d.musicVolume <= 1)
check('the player\'s name', d.playerName == 'Jordan')
d = connect('<img src=x onerror=alert(1)>"Bob"\n' .. string.rep('x', 80))
check('player names are cleaned of markup and kept short', not d.playerName:find('[<>"\n]') and #d.playerName <= 32, d.playerName)
Config.ShowPlayerName = false
check('no name when turned off', connect('Jordan').playerName == nil)
Config.MusicVolume = 7
check('music volume is clamped', connect('x').musicVolume == 1)
local count = 0
for k in pairs(connect('x')) do count = count + 1 end
check('only the expected fields are sent', count == 8, count) -- (no name: turned off above)

-- ── no external resources (qb loaded jQuery, Vue, Quasar, Font Awesome Pro and Google Fonts from CDNs) ──
local function read(path) local f = assert(io.open(path, 'rb')) local s = f:read('a') f:close() return s end
for _, file in ipairs({ 'html/index.html', 'html/app.js', 'html/loading.css', 'html/vanta.css' }) do
    local src = read(file)
    check(file .. ' loads nothing from the internet', not src:find('https?://') and not src:find('//[%w%-]+%.%w+/'), file)
    check(file .. ' has no @import', not src:find('@import'))
end
local html = read('html/index.html')
check('the page uses only its own files', html:find('src="app.js"') and html:find('href="vanta.css"') and not html:find('<script src="[^a]'))
check('player text is never written as HTML', not read('html/app.js'):find('innerHTML'))

-- ── every file the page uses is in the manifest and exists ──
local manifest = read('fxmanifest.lua')
for ref in (html .. read('html/loading.css')):gmatch('["%(]%.%./(assets/[^"%)]+)') do
    check('exists: ' .. ref, io.open(ref, 'rb') ~= nil)
    local dir, ext = ref:match('^(.*)/[^/]+%.(%w+)$')
    check('in the manifest: ' .. ref, manifest:find(dir .. '/*.' .. ext, 1, true) ~= nil)
end
check('the loading screen waits for vanta-multicharacter (manual shutdown)', manifest:find("loadscreen_manual_shutdown 'yes'", 1, true) ~= nil)

realPrint(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
