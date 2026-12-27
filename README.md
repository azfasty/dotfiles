<div align="center">

<img src="assets/banner.svg" width="100%" alt="dotfiles"/>

<br/>

![hyprland](https://img.shields.io/badge/hyprland-0.57+-0d0d0d?style=flat-square&logo=hyprland&logoColor=white)
![quickshell](https://img.shields.io/badge/quickshell-0.3-0d0d0d?style=flat-square&logo=qt&logoColor=white)
![arch](https://img.shields.io/badge/arch-btw-0d0d0d?style=flat-square&logo=archlinux&logoColor=white)
![license](https://img.shields.io/badge/license-mit-0d0d0d?style=flat-square)

<sub>my hyprland + quickshell rice. three full desktops in one shell, swap them live.</sub>

</div>

<br/>

<img src="assets/desk.webp" width="100%" alt="demo"/>

<table>
<tr>
<td><img src="assets/rice-capsule.jpg" alt="capsule"/></td>
<td><img src="assets/rice-mono.jpg" alt="mono"/></td>
<td><img src="assets/rice-island.jpg" alt="island"/></td>
</tr>
<tr>
<td align="center"><sub>capsule</sub></td>
<td align="center"><sub>mono</sub></td>
<td align="center"><sub>island</sub></td>
</tr>
</table>

## what's this

```toml
[rice]
wm        = "hyprland 0.57 (lua config)"
shell     = "quickshell, one process for everything"
presets   = ["capsule", "mono", "island"]
vibe      = "dark · monochrome · smooth"
terminal  = "alacritty"
files     = "thunar"
font      = "jetbrains mono nerd + inter"
```

no waybar, no rofi, no dunst. bar, launcher, notifications, osd, control center, dock, wallpaper picker, lockscreen and settings are all qml, all in one `qs` process. switching preset swaps the whole desktop without logging out.

- **capsule** · outlined pill bar, tiled control center, giant block clock, macos-ish dock with icons that tilt in 3d, album cover that flips to live lyrics, lyrics on the desktop, 3d notification stack, fullscreen concert mode in the colors of the cover, crt curve shader, wallpaper parallax, block clock lockscreen that shatters when you unlock
- **mono** · black & white terminal look. btop-style frames, fetch, graphs, character rain, 7-segment clock
- **island** · notch-style island on top, desktop widgets, the og one

wallpapers change like a water drop falling where your mouse is, capsule powers off like an old tv, and capsule + island have a file shelf: drag files to the top of the screen, drop them somewhere else later.

## install

> [!WARNING]
> this replaces `~/.config/hypr` and `~/.config/quickshell`. the script backs them up first, but still, read it before running it. that's just good practice.

```sh
git clone https://github.com/azfasty/dotfiles
cd dotfiles
./install.sh
```

that's it. what it does:

1. checks the packages below, asks before installing anything (pacman, then paru / yay for aur stuff)
2. backs up your current `hypr` + `quickshell` to `~/.local/share/rice-backup/<date>`
3. copies the config, fixes the paths for your home
4. downloads the wallpapers from wallhaven into `~/Pictures/Wallpapers`
5. if you're already in hyprland, reloads everything live. otherwise just log into hyprland

```sh
./install.sh --no-deps   # only copy the config, don't touch packages
./install.sh --restore   # rage quit, put the last backup back
```

### requirements

- **arch** (or anything arch based: cachyos, endeavour...). other distros work if you install the deps yourself
- **hyprland 0.57+**. the config is the new lua one (`hyprland.lua`), the old `hyprland.conf` syntax won't load it
- **quickshell 0.3+**

<details>
<summary><b>packages</b></summary>

<br/>

| what | packages |
|---|---|
| core | `hyprland` `hypridle` `hyprpicker` `hyprpolkitagent` `xdg-desktop-portal-hyprland` |
| shell | `quickshell` `qt6-multimedia` `qt6-svg` |
| audio / media | `pipewire` `wireplumber` `playerctl` `cava` |
| hardware | `brightnessctl` `networkmanager` `bluez` `bluez-utils` |
| screenshots / clipboard | `grim` `slurp` `wl-clipboard` `cliphist` `satty` |
| misc | `libnotify` `jq` `imagemagick` `ffmpeg` `fastfetch` `curl` |
| apps | `alacritty` `thunar` |
| look | `papirus-icon-theme` `bibata-cursor-theme` `adw-gtk-theme` `ttf-jetbrains-mono-nerd` `inter-font` |

</details>

### after installing

two things you probably want to change in `~/.config/hypr/hyprland.lua`:

```lua
-- your monitor. "preferred" works but you'll want your real refresh rate
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
-- e.g. mode = "1920x1080@144"   (hyprctl monitors to see yours)

-- keyboard layout, it's "us" by default
kb_layout = "us",   -- "fr", "de", "us,fr"...
```

## keybinds

`super` is the windows key.

<table>
<tr><td>

| keys | does |
|---|---|
| `super + q` | terminal |
| `super + e` | files |
| `super + r` | launcher |
| `super + c` | close window |
| `super + v` | float / tile |
| `super + p` | pseudo tile |
| `super + j` | toggle split |
| `super + x` | minimize |
| `super + shift + x` | bring back last minimized |
| `super + l` | lock |
| `super + m` | exit hyprland |
| `super + 1..0` | workspace |
| `super + shift + 1..0` | move window to workspace |
| `super + s` | scratchpad |
| `super + shift + s` | send to scratchpad |
| `super + arrows` | move focus |
| `super + lmb / rmb` | drag / resize |
| `super + scroll` | next / prev workspace |

</td><td>

| keys | does |
|---|---|
| `super + shift + t` | **preset picker** |
| `super + shift + p` | concert mode (fullscreen music) |
| `super + shift + f` | file shelf (capsule, island) |
| `super + w` | **wallpaper picker** (3d on capsule) |
| `super + shift + w` | random wallpaper |
| `super + tab` | workspace overview |
| `alt + tab` | 3d window switcher |
| `super + i` | open / close island |
| `super + h` | hide / show bar |
| `super + n` | notifications + calendar |
| `super + shift + n` | do not disturb |
| `super + shift + v` | clipboard history |
| `super + shift + c` | color picker |
| `super + shift + m` | mute mic |
| `print` | screenshot, screen frozen while you select (region → clipboard) |
| `shift + print` | same, without freezing the screen |
| media keys | volume, brightness, play / pause |

</td></tr>
</table>

## presets

hit `super + shift + t` and pick one. each preset keeps its own wallpaper and its own settings, so you can go capsule → mono → capsule and nothing gets lost.

from a terminal:

```sh
~/.config/quickshell/preset.sh list               # what's installed
~/.config/quickshell/preset.sh switch mono        # swap
~/.config/quickshell/preset.sh save-as mine Mine  # clone the active one to mess with it safely
~/.config/quickshell/preset.sh restart            # restart the shell after editing qml
```

every switch archives the previous state first, so you can't really brick it.

<details>
<summary><b>how it's laid out</b></summary>

<br/>

```
~/.config/quickshell/
├── shell.qml            # generated, loads the active preset
├── preset.sh            # switch / save-as / regen / restart
├── core/                # shared services: audio, network, media, notifs, sys stats...
├── shared/              # wallpaper, live wallpaper, active preset, settings
├── launcher/            # app launcher
├── dock/                # standalone dock (optional)
├── lock/                # lockscreen entry
└── presets/
    └── <id>/
        ├── Preset<Id>.qml   # entry point
        ├── preset.conf      # name + description
        ├── hypr.lua         # hyprland bits for this preset (gaps, borders...)
        ├── defaults/        # fresh settings + wallpaper
        ├── state/           # your current settings (created on install)
        └── lock/            # this preset's lockscreen

~/.config/hypr/
├── hyprland.lua         # main config + binds
├── preset.lua           # copied from the active preset
├── rice.lua             # generated by rice.sh from the settings pane
├── xdph.conf            # screenshare picker
├── shaders/             # capsule crt curve
└── scripts/             # rice.sh, screenshot, curve toggle, unminimize, share picker
```

new preset = new folder in `presets/` with a `Preset<Id>.qml`, then `preset.sh regen`.

</details>

## settings

open the control center from the bar → settings. theme, accent (auto from the wallpaper or manual), icons, cursor, animation speed, blur, rounding, gaps, transparency, desktop widgets, idle / lock / sleep timers, clipboard history, screenshot editor.

it all lands in `presets/<id>/state/rice.conf` and gets applied by `~/.config/hypr/scripts/rice.sh`, which you can also poke directly:

```sh
rice.sh set blur 0        # one setting
rice.sh set idle_lock 0   # never auto lock
rice.sh apply             # regenerate rice.lua + reload
```

## wallpapers

not shipped in the repo, they're not mine. `install.sh` grabs them from wallhaven using [`walls/list.txt`](walls/list.txt), you can rerun it anytime:

```sh
./walls/fetch.sh
```

**put your own wallpapers in `~/Pictures/Wallpapers/`** (images or videos). that's the only folder the picker looks at, they show up next time you hit `super + w`. there's also an open button in settings → appearance → wallpaper folder. the picker also sorts by color. all credit to the artists, original links are in the list.

## screen sharing

discord / obs / browsers go through `xdg-desktop-portal-hyprland` with a custom picker (`scripts/share-picker.sh`). you get a normal window / screen picker. if you `touch ~/.cache/hypr-share-auto` it always shares the whole screen without asking, handy for remote play / streaming setups.

## troubleshooting

<details>
<summary><b>shell didn't start / black screen with no bar</b></summary>

<br/>

run it in a terminal to see the error:

```sh
qs -n
```

90% of the time it's a missing qt module (`qt6-multimedia`, `qt6-svg`) or an old quickshell.

</details>

<details>
<summary><b>hyprland says config error</b></summary>

<br/>

you're probably on hyprland < 0.57, which doesn't read lua configs. update, or `./install.sh --restore`.

</details>

<details>
<summary><b>no wallpaper</b></summary>

<br/>

wallhaven was down or blocked when installing. run `./walls/fetch.sh` again, or pick your own with `super + w`.

</details>

<details>
<summary><b>wrong keyboard layout / wrong refresh rate</b></summary>

<br/>

see [after installing](#after-installing).

</details>

<details>
<summary><b>nvidia</b></summary>

<br/>

works fine on an rtx card with the `nvidia-open` driver. if you get flicker or a black screen, check the [hyprland nvidia page](https://wiki.hypr.land/Nvidia/). nothing in this rice is nvidia specific.

</details>

<details>
<summary><b>i want my old setup back</b></summary>

<br/>

```sh
./install.sh --restore
```

</details>

## credits

- [hyprland](https://github.com/hyprwm/Hyprland) · [quickshell](https://quickshell.org) · [wallhaven](https://wallhaven.cc) artists
- icons: [papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) · cursor: [bibata](https://github.com/ful1e5/Bibata_Cursor)

steal whatever you want, that's what dotfiles are for. a star is cool though.

<div align="center">
<br/>
<sub>λ · built in the dark · 0x7k2d</sub>
</div>
