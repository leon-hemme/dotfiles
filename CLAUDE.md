# dotfiles

Arch Linux + Hyprland, Tokyo Lantern (a Tokyo Night variant) everywhere, managed with GNU Stow.
Setup steps: [README.md](README.md). Per-machine settings: [HOSTS.md](HOSTS.md). Standards: [docs/STANDARDS.md](docs/STANDARDS.md).
The global agent setup (instructions, skills, Claude settings) is a separate repository, `agent-setup`, with its own rules.

## Working here
- Every `hl.bind` in `hyprland.lua` has a `description`. After changing binds, regenerate `KEYBINDINGS.md` with `~/.config/hypr/scripts/keybindings --write KEYBINDINGS.md` (needs a Hyprland session; the sandbox can't reach it, so the user runs it).
- Each folder is a stow package that mirrors `$HOME`. Edit through the links in `~/.config`. Add new configs as new packages and dry-run with `stow -n -v <package>` first.
- A new file in a package whose folders aren't linked whole only appears in `$HOME` after a restow: `stow -n -v -R <package>`, then the same without `-n` (the user runs it).
- Before editing a file git doesn't track (gitignored, or outside the repo), back it up as `<file>.bak-<date>` (gitignored). Tracked files: git is the backup.
- Technical content only: no names, real hostnames (use `desktop-*`, `laptop-*`), home paths or remote URLs. Exception: credits may name people.
- Comments in configs are short section labels, plus one line with the reason where a value looks wrong but is intended. No history or version notes.
- Comments and docs name a color's meaning ("critical", "focus"), not the color, so they stay true when a color changes.
- Files outside `$HOME` (`/usr/share`, `/etc`) need sudo: give the command instead of running it.
- When I have to change a file myself, show only the changed lines and where they go (the line to replace or insert after), not the whole file.
- Waybar scripts run continuously and print JSON lines. Child processes must exit with their script (`PR_SET_PDEATHSIG`).
- With every change, update what it affects: README, HOSTS.md, package lists, `.gitignore`. `scripts/readme-check` and `link-check` (both run before every commit) catch README facts and links that no longer match the repo.
- Colors come only from `theme/palette.toml`: change them there and run `theme/build`, never in an app config. Use the palette names in configs. A file with a template in `theme/templates/` is generated: edit the template, then run `theme/build`.

Apply changes: `config-reload`, or one app's command from [README.md](README.md#apply-changes), section "Apply changes" (the user runs them; the sandbox can't reach the session).

## Look and behavior
Consistent everywhere by default. Any exception needs a reason.

- **Colors:** one meaning each, in every app: the table in [README.md](README.md#theme), section "Theme". Read it before any color change. Values in `theme/palette.toml`.
- **States vs alerts:** states are shown with a colored icon on the gray box. Filled boxes are for focus and alerts. Exception: toggle buttons in the swaync panel fill with the focus color (dark text) when on, as on phones, since their label can't color only the icon.
- **Hover:** only on things that react to click or scroll.
  - A light overlay (`box-shadow: inset 0 0 0 100px alpha(@white, 0.15)`) on top of the existing color, never a replacement color. It covers only 100 px from each edge; wider elements use `background-image: linear-gradient(alpha(@white, 0.15), alpha(@white, 0.15))`.
  - Hover areas reach the box edges with even padding; buttons and icons sit aligned, not shifted.
  - A pointer cursor where the toolkit allows it.
- **Spacing:** two spaces between icon and value. Numbers have a fixed width (`tnum` plus `min-length`, centered). 5 px gap around the bar.
- **Corners:** 3 px on small elements, 6 px on panels.
- **Tooltips:** data lines read "Label: value". Hints go small on the last line: `click: … · middle-click: … · right-click: … · scroll: …`.
- **Checking:** screenshots where possible; say what a tool can't do (GTK4 CSS has no cursor property).
- **Readability:** text at least 4.5:1 against its actual background, the hover background included, and icons at least 3:1. Tell parts apart by icon and weight, not by faint gray.
