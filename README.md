# jwm-config

Portable JWM setup: window manager config, theme, custom title-button icons,
wallpaper, and the small helper configs that go with it. Uses `$HOME` paths, so
it works for any user without editing after cloning.

## What's inside

| Path | Installs to |
|---|---|
| `jwmrc` | `~/.jwmrc` |
| `themes/*.xml` | `~/.config/jwm/themes/` |
| `icons/aero/`, `icons/monolith/`, `icons/papirus/`, `icons/porcelain/`, `icons/xp/`, `icons/win9x/` (PNG + SVG sources) | `~/.config/jwm/icons/` |
| `assets/wallpaper.jpg` | `~/.config/jwm/wallpaper.jpg` |
| `extras/jwm-autostart.sh` | `~/.local/bin/jwm-autostart.sh` |
| `extras/screenshot-tool.sh` | `~/.local/bin/screenshot-tool.sh` |
| `extras/theme-selector.sh` | `~/.local/bin/theme-selector.sh` |
| `extras/theme-default.xml` | `~/.config/jwm/theme.xml` (only if missing) |
| `extras/rofi-config.rasi` | `~/.config/rofi/config.rasi` |
| `extras/volumeicon` | legacy reference (not installed by default) |

The applications menu uses `xdgmenumaker -n -i -f jwm` (available on both Arch and
Debian) instead of `xdg_menu`. Its output can contain a raw `&` (for example in
`2>&1`), which JWM reports as `invalid entity`. The include in `jwmrc` already
pipes the output through `sed` to escape ampersands into XML entities; the `&`
is written as `\x26` in the config so JWM doesn't trip over it while parsing
`jwmrc` itself.

## Dependencies

Arch:

```sh
sudo pacman -S jwm rofi xterm thunar pasystray cbatticon network-manager-applet \
  scrot xclip libnotify tango-icon-theme liberation-fonts playerctl wireplumber \
  i3lock imagemagick xorg-xrandr
yay -S xdgmenumaker          # AUR
sudo pacman -S python-xdg gtk3   # xdgmenumaker needs pyxdg + GTK 3 introspection
```

Debian / Ubuntu:

```sh
sudo apt install jwm rofi xterm thunar pasystray cbatticon network-manager-gnome \
  scrot xclip libnotify-bin tango-icon-theme fonts-liberation xdgmenumaker \
  python3-xdg gir1.2-gtk-3.0 playerctl wireplumber \
  i3lock imagemagick x11-xserver-utils
```

`wireplumber` provides `wpctl` for the volume/media key bindings; `playerctl`
is optional for play/pause/next/previous keys.

## Install

```sh
git clone git@github.com:merazi/jwm-config.git ~/jwm-config
cd ~/jwm-config
chmod +x install.sh
./install.sh
jwm -restart
```

`install.sh` backs up the existing `~/.jwmrc` to `~/.jwmrc.bak`, copies
everything into place, and runs `jwm -p` to validate before you restart.

## Update

```sh
cd ~/jwm-config && git pull && ./install.sh && jwm -restart
```

## Themes

Six themes ship with this config:

- `win9x.xml` (default): Windows 9x look — silver `#c0c0c0` chrome, beveled
  "motif" edges, a deep-purple-to-orchid active title bar (`#2d005c:#8e44ad`),
  gray inactive title bars, indigo (`#4b0082`) menu/pager highlights,
  pale-yellow tooltips, and 16px pixel-style buttons (`icons/win9x/`). The task
  bar sits at the bottom with a Start button, a Programs menu, and a Run...
  entry. For a solid purple title bar, change the active `Background` in
  `themes/win9x.xml` from `#2d005c:#8e44ad` to `#2d005c`.
- `monolith.xml`: pure grayscale, flat surfaces, hairline borders, a compact
  title bar, and transparent thin-line buttons (`icons/monolith/`).
- `porcelain.xml`: clean light theme with porcelain-white chrome, a calm blue
  gradient on focused title bars and selections, rounded 5px window corners,
  gently raised tray/task buttons, and warm ivory tooltips (`icons/porcelain/`).
- `papirus.xml`: light theme designed to pair with the Papirus icon theme
  (default `Papirus` variant: light app icons, dark panel icons). Light
  porcelain window chrome with Papirus blue focused title bars and selections,
  a dark charcoal taskbar, and macOS-style traffic-light title buttons on the
  left (close, minimize, maximize) with the menu button on the right
  (`icons/papirus/`).
- `aero.xml`: Windows 7-inspired glass look — bright blue gradient title bars,
  glossy 22x18 capsule title buttons, a dark gradient taskbar, pale-blue Aero
  start-menu selection, and a glassy Start orb (`icons/aero/`). JWM has no
  compositor blur, so the glass effect is gradient- and highlight-based.
- `neutral-dark.xml`: slightly warmer blue-gray neutrals with shaded,
  glass-like buttons (`icons/xp/`).

Press `Super+t` (or Start → Theme...) to pick a theme with rofi. The selector
writes both the theme include and its matching icon path to
`~/.config/jwm/theme.xml`, validates the config with `jwm -p`, and restarts JWM.
`install.sh` only creates that file on first install, so your choice survives
updates. To switch back to the default, delete `~/.config/jwm/theme.xml` and run
`./install.sh`. `neutral-dark` uses the `xp` icon folder; any other theme uses
the folder with the same name.

The Win9x theme shares one icon file per button for focused and unfocused
windows, since Win9x buttons look the same in both states. To edit the icons,
change the SVGs in the theme's `src/` folder and re-render, for example from
`icons/win9x/`:

```sh
rsvg-convert -w 18 -h 18 src/<name>.svg -o <name>.png
```

The Start button flag is rendered at 16x16 and uses silver/purple tones instead
of the classic four colors. The theme uses Liberation
Sans 8 as a stand-in for MS Sans Serif; if you have the real MS fonts installed,
replace `Liberation Sans-8` with `MS Sans Serif-8` in the theme file.

## Notes

- Super/Windows key is the main modifier. `Super+1`/`Super+2` switch desktops,
  `Super+Left`/`Right` snap windows to screen halves, `Super+r` opens rofi,
  `Super+t` picks a theme, `Super+l` locks the screen (same action is in the JWM
  root menu). Locking needs `~/.local/bin/lock-screen.sh` plus `i3lock`,
  ImageMagick, and `xrandr`.
- Volume/mute/mic-mute media keys are bound in JWM via `wpctl` (PipeWire/
  WirePlumber), which works well with `pasystray`.
- Media play/pause/next/previous keys use `playerctl` (optional dependency).
- Brightness keys use `brightnessctl`; add your user to the `video` group if
  needed.
- Startup tray applets are launched through `~/.local/bin/jwm-autostart.sh`
  with `pgrep` guards to avoid duplicates on JWM restart.
- Global window options include `tiled` and `aerosnap`; adjust the `Group`
  section in `jwmrc` if specific apps need different behavior.
- `install.sh` copies every theme and icon folder, so adding your own theme XML
  to `themes/` makes it show up in the rofi picker after re-installing.
