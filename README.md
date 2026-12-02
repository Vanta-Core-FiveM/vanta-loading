# vanta-loading

Loading screen for [Vanta Core](https://github.com/Vanta-Core-FiveM/vanta-core) in the Vanta look. Forked from
qb-loading.

- Your server name, a tagline and "Welcome, *name*" over a slow-zooming background picture.
- Tips that change every few seconds, and the default keys as key caps.
- A progress bar fed by FiveM's own loading events, with what it's loading.
- Quiet background music the player can turn off.
- Everything is bundled: system fonts, no external scripts, fonts, icons or CDNs.

## Requirements

- [vanta-multicharacter](https://github.com/Vanta-Core-FiveM/vanta-multicharacter) (or anything else that calls
  `ShutdownLoadingScreenNui()` when the player is ready). The screen stays up until then
  (`loadscreen_manual_shutdown`); vanta-core also closes it when a character loads.

## Installation

Put this folder in your `resources` directory and add it early in your config:

```cfg
ensure vanta-loading
```

Remove `qb-loading` if you had it (this resource also answers to that name). Only one loading screen can run.

Everything you'd want to change is in `config.lua`: `Config.ServerName`, `Config.Tagline`, `Config.Tips`,
`Config.Keybinds`, `Config.Music`, `Config.MusicVolume`, `Config.ShowPlayerName`. The server hands this to the
screen as each player connects (`deferrals.handover`), so there's nothing to edit in `html/`. Swap
`assets/images/1.png` (background) and `assets/audio/noncopyright.mp3` (music) for your own.

## Security

### Changes from qb-loading

1. **The loading screen ran code from five outside sites:** jQuery (Google), Vue and Quasar (jsDelivr, with Vue
   unpinned as `vue@3`), Font Awesome Pro and Google Fonts. Every player's game loaded whatever those sites
   served at that moment, so a hijacked or changed package would run in every client's loading screen, and every
   player's IP was sent to those sites. Now everything is in the resource, and the page uses system fonts.
2. The Font Awesome Pro kit link was another project's licence, used without one.
3. Text (server name, tips, keys) was hard-coded in the page, and the player's name is now cleaned on the server
   and set as text, never as HTML.
4. Removed the 1.8 MB video nobody saw (it was commented out), the QBCore logo and the key images.

## Testing

```sh
lua tools/test_server.lua
```

24 checks: the handover (config text, the cleaned player name, music settings, only expected fields), no
`http(s)://` or `@import` anywhere in the page, no `innerHTML`, every asset the page uses exists and is in the
manifest, and manual shutdown is on.

## Credits

Based on qb-loading by Kakarot and the QBCore Framework team; their history is kept in this repository's git log.
Background picture and music from qb-loading.

## License

GPL-3.0, like qb-loading (see LICENSE).
