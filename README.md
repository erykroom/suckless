# My dwm setup

Laptop: Dell Latitude 5420, Manjaro. No display manager.

## How the session starts

1. **Autologin on tty1**: `/etc/systemd/system/getty@tty1.service.d/autologin.conf`
   (agetty `--autologin erykroom`).
2. **zsh login** reads `~/.zprofile`, which runs `exec startx` on tty1 only.
3. **`~/.xinitrc`** sets up the environment only:
   - sources `/etc/X11/xinit/xinitrc.d/*.sh` (exports DISPLAY to systemd/dbus, which dunst and portals need)
   - `xrdb -merge ~/.Xresources` (gruvbox colors, cursor theme)
   - `xset r rate 300 50` (key repeat)
   - `FLAMESHOT_USE_PORTAL=false`
   - `exec dwm`
4. **dwm** (autostart patch) runs `~/.dwm/autostart.sh`:
   - `autorandr --change` picks the monitor profile (profiles are in `~/.config/autorandr/`)
   - `xwallpaper` sets the wallpaper (`~/Pictures/wallpapers/343.png`)
   - starts slstatus, xbindkeys, udiskie, xss-lock (+ betterlockscreen) and Slack.
     Each starts only if it isn't already running, so restarting dwm doesn't duplicate them.

If X or dwm exits, getty logs in again and X comes back up. So quitting dwm restarts the whole session.

## Where things are

| What | Where |
|---|---|
| dwm source + config (the live build, dwm 6.8) | `~/.config/suckless/dwm-6.8/` (`config.h`) |
| status bar (slstatus) | `~/.config/suckless/slstatus/` (`config.h`, `nettype.sh`, `volume.sh`) |
| dmenu (live build) | `~/.config/suckless/dmenu/` (separate git checkout, ignored by this repo) |
| installed binaries | `/usr/local/bin/` (`dwm`, `slstatus`, `dmenu*`, `volume.sh`) |
| apps started with dwm | `~/.dwm/autostart.sh` |
| media / volume / brightness keys | `~/.xbindkeysrc` |
| notifications | dunst, `~/.config/dunst/dunstrc` (started by D-Bus on first notification) |
| lock screen | betterlockscreen, `~/.config/betterlockscreen/betterlockscreenrc` |
| wifi menu | networkmanager_dmenu, `~/.config/networkmanager-dmenu/config.ini` |
| terminal | kitty, `~/.config/kitty/kitty.conf` |
| monitor profiles | `~/.config/autorandr/` |

## Rebuilding

```sh
cd ~/.config/suckless/dwm-6.8       # or ../slstatus, ../dmenu
sudo make clean install
```

Then press `Mod+Shift+r` to restart dwm in place (windows stay open).
`kill -HUP $(pidof dwm)` does the same from a terminal.
slstatus needs `pkill slstatus; slstatus &` (or just restart dwm).
`volume.sh` is not installed by `make`: after editing it, `sudo cp slstatus/volume.sh /usr/local/bin/`.

Edit `config.h`, not `config.def.h`. `config.def.h` is kept as a copy of `config.h`.

## dwm patches applied

The patch files are in `dwm-6.8/patches/`. Most were written for older dwm versions; the code was moved
from 6.4 to 6.8 by hand (Dec 2026). These are in the code:

- **autostart**: runs `~/.dwm/autostart.sh`
- **attachbottom**: new windows go to the bottom of the stack, not to master
- **bottomstack**: the `TTT` and `===` layouts
- **center**: `iscentered` rule column; dialogs float centered
- **movestack**: move a window up or down the stack (`movestack.c`)
- **pertag**: each tag keeps its own layout / mfact / nmaster
- **restartsig**: restart dwm in place
- **status2d**: colors in the status text
- **statusallmons**: status shown on every monitor
- **notitle**: no window title in the bar
- **Cycle**: `Mod+Left/Right` moves to the previous/next tag

One local fix on top: dwm 6.8 ignores SIGCHLD, and programs started from `autostart.sh` would inherit that
(slstatus then shows n/a for its shell commands). `runautostart()` resets SIGCHLD to default while it runs the scripts.

## Keys (Mod = Super)

| Key | Action |
|---|---|
| `Mod+Return` | kitty |
| `Mod+p` | dmenu_run |
| `Mod+s` | chromium |
| `Mod+a` | ranger in kitty |
| `Mod+w` | wifi menu (networkmanager_dmenu) |
| `Mod+x` | KeePassXC |
| `Mod+Tab` | SpeedCrunch |
| `Mod+Shift+p` | flameshot screenshot |
| `Mod+Shift+l` | lock screen |
| `Mod+j / k` | focus next / previous window |
| `Mod+Shift+j / k` | move window down / up the stack |
| `Mod+h / l` | shrink / grow master |
| `Mod+i / d` | more / fewer master windows |
| `Mod+t / f / m / b / o` | tile / float / monocle / bottomstack / bottomstack horizontal |
| `Mod+Space` | toggle last layout |
| `Mod+Shift+Space` | toggle floating for a window |
| `Mod+Shift+c` | close window |
| `Mod+1..5` | view tag |
| `Mod+Shift+1..5` | move window to tag |
| `Mod+Ctrl+1..5` | add tag to view |
| `Mod+0` | view all tags |
| `Mod+c` | back to previous tag |
| `Mod+Left / Right` | previous / next tag |
| `Mod+, / .` | focus other monitor |
| `Mod+Shift+, / .` | move window to other monitor |
| `Mod+Shift+b` | toggle bar |
| `Mod+Shift+r` | restart dwm |

Mouse: `Mod+drag` moves a window, `Mod+right-drag` resizes it, `Mod+middle-click` toggles floating.

From `~/.xbindkeysrc`:

| Key | Action |
|---|---|
| brightness keys | `xbacklight` ±10 (from acpilight) |
| volume / mute keys | `pactl` |
| `Ctrl+Alt+Down / Up` | mpc toggle / stop |
| `Ctrl+Alt+Left / Right`, media keys | mpc prev / next |
| `Shift+Left / Right` | mpc seek ∓1s |

## Status bar (slstatus)

slstatus updates every second and shows, left to right:

- the current mpd song (only while it's playing or paused)
- CPU %
- temperature (`thermal_zone0`)
- RAM %
- free space on `/home`
- network type from `slstatus/nettype.sh` (WiFi / Eth / VPN / NoNet)
- wifi SSID and signal (`wlp0s20f3`)
- volume from `volume.sh` (installed copy in `/usr/local/bin`)
- battery % and time left (`BAT0`)
- date and time

The interface names are hardcoded in `config.h` and `nettype.sh`. Change them there if the hardware changes.

## Not in use (leftovers)

- `~/.config/suckless/dwm/`: an old clone of someone else's dwm fork. Nothing uses it.
- `~/.config/suckless/st/`: st terminal, not used (kitty is).
- `~/.config/dwmbar/`, `~/.dmenurc`, and in `/usr/local/bin`: `clock.sh`, `cpuicon.sh`, `hdd.sh`,
  `homeicon.sh`, `ip.sh`, `memicon.sh`, `neticon.sh`, `vpnicon.sh`, `volicon.sh`, `sigdwmblocks`,
  `dwm-statusbar.sh`, `xgetrootname`. These are from older status bar setups (dwmbar, dwmblocks). Nothing in the
  current setup calls them.
