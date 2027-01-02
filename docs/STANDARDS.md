# Standards

Which standards this repo follows (standards skill). The rules in [DESIGN.md](DESIGN.md) win where they are stricter; the IDs below are the standards behind them.

## Applies
- **Accessibility (configs and themes):** WCAG 2.2 AA via WCAG2ICT, only these: `wcag:1.4.1` (color never alone), `wcag:1.4.3` and `wcag:1.4.11` (contrast, hover included), `wcag:2.4.7` (visible focus), `wcag:2.1.1` (everything by keyboard).
- **CLI (scripts people run, e.g. `wallctl`):** clig.dev, POSIX Utility Syntax Guidelines.
- **Files:** XDG Base Directory Specification, for where configs and scripts read and write.
- **Notifications:** [Desktop Notifications Specification](https://specifications.freedesktop.org/notification/latest/), mainly its urgency levels. Not in the standards skill, so it has no IDs; what it means here is in [DESIGN.md](DESIGN.md#notifications).
- **Security (all scripts):** CWE: `cwe:CWE-78` and `cwe:CWE-77` (scripts run commands), `cwe:CWE-22` (paths from arguments and configs), `cwe:CWE-20` (input from files, arguments and other programs), `cwe:CWE-200` (no secrets in files, logs or output), `cwe:CWE-367` and `cwe:CWE-732` (writing files, then renaming them).

## Proof tools
- Contrast: `theme/build --check` computes it with the ux skill's formula for the pairs listed in `theme/palette.toml`; pairs not listed there are computed the same way by hand. It also runs the skill's `colors check`, which only reports. The color meanings in the README are the skill's color roles; `[roles]` in `theme/palette.toml` maps them to palette colors.
- Scripts and formatting: checked before every commit by pre-commit (`.pre-commit-config.yaml`), with the tools below (in the `dev` package group). Style settings in `.editorconfig` and `ruff.toml`.
- `pre-commit`: `pre-commit run --all-files` runs the checks below.
- `gitleaks`: `gitleaks git --pre-commit --staged` finds secrets (`cwe:CWE-200`).
- `shellcheck`: `shellcheck FILE...` checks shell scripts (`cwe:CWE-78`).
- `shfmt`: `shfmt -d FILE...` checks shell formatting.
- `ruff`: `ruff check` and `ruff format --check` check Python.
- `stylua`: `stylua --check FILE...` checks Lua formatting.
- Configs: applied with `config-reload` (README, "Apply changes") and checked on screen; stow changes dry-run first.

## Not applicable
- The rest of WCAG: no audio, video, forms or text content.
- The qa process (no `docs/QA.md`): configs can't be tested in a container; see "Look and behavior" in CLAUDE.md.
