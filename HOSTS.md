# Per-machine settings (desktop, laptop)

All configs are shared. What differs per machine type lives in a file named after the
hostname prefix, picked automatically. Same `stow` on every machine.

- Type = hostname up to the first `-`: `desktop-*` → `desktop`, `laptop-*` → `laptop`.

| Program  | Shared                         | Per machine                                   |
|----------|--------------------------------|-----------------------------------------------|
| Hyprland | `hypr/.config/hypr/hyprland.lua` | `hypr/.config/hypr/hosts/<type>.lua`         |
| waybar   | `waybar/.config/waybar/base.jsonc` + `style.css` | `waybar/.config/waybar/hosts/<type>.jsonc` |

## Hyprland
`hyprland.lua` loads `hosts/<type>.lua` at the very top (errors in it show up in
Hyprland's error bar). The host file can call `hl.*` directly (monitors, env, devices,
any `hl.config` override) and returns a table the shared config reads:

- `primary_monitor`: XWayland primary output (xrandr) and cursor start monitor
- `workspace_monitor(i)`: monitor for workspace 1-9 (persistent workspace rules)

Missing file or missing field: that part is simply not set.

## waybar
Hyprland starts `~/.config/waybar/launch.sh`, which runs waybar with
`hosts/<type>.jsonc` (fallback: `config.jsonc`, the same as the laptop). A host file includes
`base.jsonc` and overrides only what differs, e.g. `height` or `group/system`; values in the
host file win.
Restart waybar with `launch.sh`, not plain `waybar` (that would use the fallback).

## Shell
`~/bashrc/local.sh` is untracked (gitignored) and only for values that differ per
machine. `.bashrc` sources it with the other scripts in `~/bashrc/`. Create it by hand
on each machine:

- `NAS_MUSIC_DIR`: music folder on the NAS, used by `nas-sync` (`functions.sh`)

## Setting up a laptop
1. `hostnamectl hostname` must start with `laptop-` (`sudo hostnamectl hostname laptop-<name>`).
2. Pull the dotfiles and stow as usual (`hypr`, `waybar`, ...).
3. Monitors: `hosts/laptop.lua` has a placeholder rule (preferred mode, auto position,
   scale 1). Check `hyprctl monitors`, then set output name (usually `eDP-1`), mode and scale.
4. Touchpad: `hosts/laptop.lua` uses the device name `synps/2-synaptics-touchpad`.
   Check the real name with `hyprctl devices`.

## Adding a machine
- Same type: name it `desktop-…` or `laptop-…`. If its monitors differ, set their output names
  in `hosts/<type>.lua` and `hosts/<type>.jsonc` (check with `hyprctl monitors`).
  `hosts/desktop.lua` also sets NVIDIA variables: remove them on a desktop with another GPU.
- New type: copy a host file to `hosts/<newtype>.lua` / `.jsonc` and adjust.
