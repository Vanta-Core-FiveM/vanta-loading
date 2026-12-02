// vanta-loading: shows the server's text (handed over by server/main.lua from config.lua) and the loading
// progress FiveM reports. All text is set as text. No external scripts, fonts or images.
(() => {
    const $ = (id) => document.getElementById(id);

    // What the server sent (window.nuiHandoverData), or sample text in a normal browser
    const fallback = {
        serverName: 'Vanta Core',
        tagline: 'Loading the city. Hang tight, this only takes a moment.',
        tips: ['Hold F1 for the radial menu.', 'Press TAB for your inventory and HOME for the scoreboard.', 'L locks and unlocks your vehicle.'],
        tipInterval: 7,
        keybinds: [{ key: 'TAB', label: 'Inventory' }, { key: 'F1', label: 'Radial menu' }, { key: 'M', label: 'Phone' }, { key: 'HOME', label: 'Scoreboard' }, { key: 'L', label: 'Vehicle locks' }, { key: 'G', label: 'Engine' }],
        music: false,
        musicVolume: 0.05,
        playerName: 'Preview <b>Player</b>',
    };
    const handover = window.nuiHandoverData && window.nuiHandoverData.vantaLoading ? window.nuiHandoverData : null;
    const cfg = handover || fallback;
    const text = (v, max) => String(v == null ? '' : v).slice(0, max || 300);

    $('serverName').textContent = text(cfg.serverName, 60);
    document.title = text(cfg.serverName, 60);
    $('tagline').textContent = text(cfg.tagline);
    $('welcome').textContent = cfg.playerName ? `Welcome, ${text(cfg.playerName, 32)}` : 'Welcome';

    const keys = $('keys');
    (Array.isArray(cfg.keybinds) ? cfg.keybinds : []).slice(0, 16).forEach((k) => {
        const row = document.createElement('div');
        row.className = 'ld__key';
        const cap = document.createElement('span');
        cap.className = 'v-kbd';
        cap.textContent = text(k.key, 6);
        const label = document.createElement('span');
        label.textContent = text(k.label, 40);
        row.append(cap, label);
        keys.appendChild(row);
    });
    if (!keys.children.length) keys.parentElement.style.display = 'none';

    // Tips, one after another
    const tips = (Array.isArray(cfg.tips) ? cfg.tips : []).map((t) => text(t));
    let tipIndex = 0;
    const showTip = () => {
        if (!tips.length) { $('tip').parentElement.style.visibility = 'hidden'; return; }
        const p = $('tip');
        p.classList.add('is-fading');
        setTimeout(() => {
            p.textContent = tips[tipIndex % tips.length];
            tipIndex += 1;
            p.classList.remove('is-fading');
        }, 350);
    };
    showTip();
    setInterval(showTip, Math.max(3, Number(cfg.tipInterval) || 7) * 1000);

    // Progress from FiveM's loading events
    const PHASES = { INIT_CORE: 'Starting up', INIT_BEFORE_MAP_LOADED: 'Loading the map', MAP: 'Loading the map', INIT_AFTER_MAP_LOADED: 'Loading the city', INIT_SESSION: 'Joining the session' };
    let shown = 0;
    const setProgress = (fraction) => {
        const pct = Math.max(shown, Math.min(100, Math.round((Number(fraction) || 0) * 100)));
        shown = pct;
        $('bar').style.width = `${pct}%`;
        $('pct').textContent = `${pct}%`;
    };
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.eventName === 'loadProgress') setProgress(d.loadFraction);
        if (d.eventName === 'startInitFunctionOrder' && PHASES[d.type]) $('phase').textContent = PHASES[d.type];
        if (d.eventName === 'startDataFileEntries') $('phase').textContent = 'Loading game files';
    });

    // Music (players can turn it off; remembered while the screen is up)
    const audio = $('audio');
    const mute = $('mute');
    const setMusic = (on) => {
        mute.textContent = on ? 'Music on' : 'Music off';
        if (on) audio.play().catch(() => { mute.textContent = 'Music off'; });
        else audio.pause();
    };
    if (cfg.music) {
        audio.volume = Math.max(0, Math.min(1, Number(cfg.musicVolume) || 0));
        setMusic(true);
        mute.addEventListener('click', () => setMusic(audio.paused));
    } else {
        mute.style.display = 'none';
    }

    if (!handover) {
        // Browser preview: fake progress
        let f = 0;
        const t = setInterval(() => { f += 0.07; setProgress(f); if (f >= 1) clearInterval(t); }, 600);
    }
})();
