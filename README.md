# dotfiles

Arch Linux + Hyprland, Tokyo Lantern (a Tokyo Night variant) everywhere, managed with [GNU Stow](https://www.gnu.org/software/stow/).

> **No guarantee:** this is my personal setup, shared as is. I can't guarantee that it works on
> other machines. Read the configs before using them and back up your own files first.

**Contents:** [Overview](#overview) · [Theme](#theme) · [Wallpaper](#wallpaper) ·
[Keybindings](#keybindings) · [Machines](#machines) · [Extras](#extras) · [Install](#install) ·
[Updating](#updating) · [License](#license) · [Credits](#credits)

## Overview

| Role | Program |
|---|---|
| Compositor | [Hyprland](https://github.com/hyprwm/Hyprland) |
| Bar | [waybar](https://github.com/Alexays/Waybar) |
| Launcher | [hyprlauncher](https://github.com/hyprwm/hyprlauncher) |
| Terminal / shell | [alacritty](https://github.com/alacritty/alacritty), bash + [starship](https://github.com/starship/starship) + [atuin](https://github.com/atuinsh/atuin) (history), [tmux](https://github.com/tmux/tmux) |
| Editor | [neovim](https://github.com/neovim/neovim), [VSCodium](https://github.com/VSCodium/vscodium) |
| Browser | [LibreWolf](https://codeberg.org/librewolf) |
| Files | [thunar](https://gitlab.xfce.org/xfce/thunar) |
| Notifications | [swaync](https://github.com/ErikReider/SwayNotificationCenter) (no pop-ups, bell in waybar) |
| Clipboard | [cliphist](https://github.com/sentriz/cliphist) + [nwg-clipman](https://github.com/nwg-piotr/nwg-clipman) |
| Screenshots | [hyprshot](https://github.com/Gustash/Hyprshot) + [satty](https://github.com/gabm/Satty) |
| Night light | [hyprsunset](https://github.com/hyprwm/hyprsunset) on a schedule (`hyprsunset.conf`), switch in the swaync panel |
| Lock / idle | [hyprlock](https://github.com/hyprwm/hyprlock) + [hypridle](https://github.com/hyprwm/hypridle) |
| Login | [SDDM](https://github.com/sddm/sddm) |
| Wallpaper | [hyprpaper](https://github.com/hyprwm/hyprpaper) + wallctl ([rofi](https://github.com/davatorium/rofi) picker) |
| Theme | Tokyo Lantern, see [Theme](#theme); GTK: [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) in its colors |

## Theme

All apps use one palette, Tokyo Lantern: [theme/palette.toml](theme/palette.toml). It is this repo's
own variant of Tokyo Night: tokyonight.nvim's "night" style with dimmed text lifted to 4.5:1
contrast (comments, line numbers, hints, placeholders, terminal bright black).

Each color has one meaning, in every app (names as in the palette). The meanings are the color
roles of the agent setup's ux skill; `[roles]` in the palette maps them to palette colors.

| Meaning | Color |
|---|---|
| Focus, "where you are" (accent) | `magenta` |
| Workspace visible on the other monitor | `magenta` outline on the gray box |
| New, waiting, in progress, window wants attention | `blue` |
| Critical, error | `red` |
| Caution (performance mode, Caps Lock, low battery) | `yellow`, icon only |
| Saving power, charging, success | `green`, icon only |
| Item markers | `cyan`, icons only |

In waybar, a state is a colored icon on the module's gray box; filled boxes are for focus and alerts.

- Change colors in `theme/palette.toml`, then run `theme/build`. It writes each app's color file
  from its template in `theme/templates/`, which mirrors the repo's paths, and prints what changed.
  Files with a template are generated: edit the template, never the file.
- `theme/build --check` checks contrast, that the generated files are current and that no
  other config has a hand-written color. It runs before every commit. It also runs the ux
  skill's `colors check` on the palette and prints its findings without failing.
- GTK: `gtk.css` in `gtk-3.0` and `gtk-4.0` sets the colors of the adw-gtk3 theme (GTK3 and
  GTK4 apps) and of libadwaita apps, and lifts dim text to 4.5:1. Flatpak apps and Firefox keep
  their own colors.
- After a change: run `config-reload` ([Apply changes](#apply-changes)) and restart GTK apps.

## Wallpaper

- Images live in `~/Pictures/wallpapers`. Desktop, lock screen and login screen all use the link
  `active` in that folder.
- `wallctl` opens a thumbnail picker, `wallctl <image>` switches directly.
- No image there: plain Tokyo Lantern background.
- I use [this Frieren artwork](https://www.pixiv.net/en/artworks/116555120) by 黒羽鏡夜, whose work I love.
  If you are interested, check out [their pixiv page](https://www.pixiv.net/en/users/91542816).

## Keybindings

All Hyprland keybindings: [KEYBINDINGS.md](KEYBINDINGS.md), generated from the config.

## Machines

Desktop and laptop share everything except a few per-machine settings, picked by hostname
prefix (`desktop-…`, `laptop-…`): see [HOSTS.md](HOSTS.md).

## Extras

- AI agent setup (instructions, skills, Claude Code settings): a separate repository,
  `agent-setup`, installed on its own. The pre-commit link check comes from it and is skipped
  when it isn't installed.
- `vscodium/`: VSCodium settings only. Extensions are installed separately (Install, "Optional").

## Install

1. Hostname: must start with `desktop-` or `laptop-`. The prefix picks the per-machine settings
   (monitors, GPU variables, bar modules; see [Machines](#machines)); with any other hostname
   they are not applied.
   ```sh
   sudo hostnamectl hostname desktop-<name>
   ```
2. Repo and packages:
   ```sh
   git clone <repo-url> ~/dotfiles
   ```
   The lists in `packages/` use Arch package names. `core.txt` holds everything the setup
   needs; the other files are optional groups.
   Groups: `apps` (desktop apps, office, TeX), `dev` (compilers, containers, VMs, linters),
   `gaming` (Steam, Lutris, Wine), `media` (players, recording, music tagging), `nvidia`.
   `nvidia` is only for NVIDIA GPUs and holds the 580xx driver branch: check that it fits your card.
   Private packages can go in `packages/local.txt` (gitignored). On other distributions, install
   the matching packages with your own package manager.

   On Arch, `packages/install.sh` installs them. It needs the AUR helper `yay` and the `core`
   and `extra` repositories, plus `multilib` for the `gaming` and `nvidia` groups. It checks
   this before installing; `packages/install.sh --check` checks only.
   ```sh
   cd ~/dotfiles
   packages/install.sh
   ```
   This installs `core`. Add groups as you like, e.g. `packages/install.sh dev gaming`.
3. Configs: each folder mirrors `$HOME` (e.g. `hypr/.config/hypr/` -> `~/.config/hypr/`).
   Move existing configs away first, stow refuses to overwrite them. Create the folders below
   first, so stow links the files inside them instead of the whole folder; otherwise files the
   apps write there would land in the repo.
   ```sh
   mkdir -p ~/.config/{git,gtk-3.0,gtk-4.0,VSCodium/User} \
            ~/.config/systemd/user/swaync.service.d ~/.local/bin ~/Pictures/{wallpapers,screenshots}
   stow alacritty atuin bashrc bat btop config-reload git gtk-3.0 gtk-4.0 hypr nvim \
        qt5ct qt6ct starship swaync tmux vimrc vscodium wallctl waybar
   ```
   Remove links again: `stow -D <folder>`. Backups (`*.bak-*`) are skipped, see `.stowrc`.
   Git name and email go in `~/.config/git/local`, outside the repo:
   ```sh
   git config --file ~/.config/git/local user.name "Your Name"
   git config --file ~/.config/git/local user.email "you@example.com"
   ```

   Build bat's theme cache (again if bat later reports an incompatible cache): `bat cache --build`
4. Services:
   ```sh
   systemctl --user daemon-reload
   systemctl --user enable hypridle.service swaync.service hyprpolkitagent.service
   sudo systemctl enable NetworkManager.service sddm.service power-profiles-daemon.service
   ```
5. System files for the Qt colors and the login screen (needs sudo). The login screen theme is
   a link to this repo, so changes apply at the next login:
   ```sh
   sudo cp qt5ct/.config/qt5ct/colors/TokyoLantern.conf /usr/share/qt5ct/colors/
   sudo cp qt6ct/.config/qt6ct/colors/TokyoLantern.conf /usr/share/qt6ct/colors/
   sudo ln -s ~/dotfiles/sddm/tokyo-lantern /usr/share/sddm/themes/tokyo-lantern
   ln -s ~/Pictures/wallpapers/active ~/dotfiles/sddm/tokyo-lantern/background.jpg
   sudo mkdir -p /etc/sddm.conf.d
   printf '[Theme]\nCurrent=tokyo-lantern\nCursorTheme=Adwaita\nCursorSize=32\n' | sudo tee /etc/sddm.conf.d/theme.conf
   ```
   Test the login screen without logging out:
   `sddm-greeter-qt6 --test-mode --theme ~/dotfiles/sddm/tokyo-lantern`
6. GTK settings for GTK4 apps and portals:
   ```sh
   gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
   gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
   gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
   gsettings set org.gnome.desktop.interface cursor-size 32
   gsettings set org.gnome.desktop.interface font-name 'Noto Sans 10'
   gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11'
   gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
   ```
7. tmux plugins: get the plugin manager, then inside tmux press the prefix `Ctrl+S`, then `Shift+I`:
   ```sh
   git clone https://github.com/tmux-plugins/tpm ~/.local/share/tmux/plugins/tpm
   ```
8. Optional, tmux-sessionizer (`Ctrl+F` in bash, prefix then `f` in tmux: pick a project folder,
   open it as a tmux session):
   ```sh
   git clone https://github.com/ThePrimeagen/tmux-sessionizer ~/.local/scripts/tmux-sessionizer
   ln -s ~/.local/scripts/tmux-sessionizer/tmux-sessionizer ~/.local/bin/tmux-sessionizer
   ```
9. Wallpaper: put images in `~/Pictures/wallpapers` and pick one with `wallctl` (see
   [Wallpaper](#wallpaper)). The login screen runs as the `sddm` user and reads the wallpaper
   and its theme from your home folder, so these folders must let others pass through:
   `chmod o+x ~ ~/Pictures ~/Pictures/wallpapers`. Other local users can then open files in
   your home folder whose exact path they know, but can't list them. The repo itself is
   readable as cloned.
10. Log out and pick Hyprland in SDDM.

Optional, with the `dev` group:
- Check commits for secrets, formatting and lint errors: `pre-commit install`. Neovim and
  VSCodium already format on save with the same tools. GTK CSS (GTK, waybar, swaync) is left as
  written, since formatters rewrite the generated theme files: Neovim gives it its own filetype,
  and this repo's `.vscode/settings.json` turns off CSS formatting in VSCodium.
- VSCodium extensions, listed in `packages/vscodium-extensions.list`:
  ```sh
  xargs -n1 codium --install-extension < packages/vscodium-extensions.list
  ```

## Updating

`git pull`, then run the `stow` command from Install, step 3 again with `-R`. It adds links for new files and removes links to deleted ones. Then run `config-reload`.

### Apply changes

`config-reload` reloads every running app below and rebuilds bat's theme cache; apps that
aren't running are skipped. It prints one line per app, and the `sudo cp` commands when the Qt
color files in `/usr/share` are out of date. GTK apps need a restart by hand.

To reload a single app:
- waybar: `pkill waybar; setsid ~/.config/waybar/launch.sh >/dev/null 2>&1 &`
- Hyprland: `hyprctl reload`
- swaync: `~/.config/hypr/scripts/nightlight swaync-config && swaync-client -R -rs -sw` (it reads a runtime copy of `config.json`)
- hypridle: `systemctl --user restart hypridle.service`
- bat theme: `bat cache --build`
- tmux: `tmux source-file ~/.config/tmux/tmux.conf`

## License

- This repo: [0BSD](LICENSE), use it for anything, no conditions.
- The alacritty, bat and btop theme files and their templates in `theme/templates/` are modified
  from tokyonight.nvim and keep its license (Apache-2.0, `LICENSE-tokyonight` next to the theme
  files and in `theme/`).

## Credits

- Colors: [Tokyo Night](https://github.com/enkia/tokyo-night-vscode-theme) by enkia and
  [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) by Folke Lemaitre (Apache-2.0).
  Tokyo Lantern, the palette here, is this repo's own variant of tokyonight.nvim's "night" style.
- VSCodium and neovim use those themes as they are, with this palette's overrides on top.
- GTK theme: [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) (LGPL-2.1), installed as a
  package; only its colors are set from here.
