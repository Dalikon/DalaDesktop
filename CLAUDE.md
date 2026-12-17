# DalaDesktop

Fedora + Hyprland (Lua config) desktop: Ansible playbook (`setup.yml`, `run.sh`) and the live dotfiles.

## Layout

- `~/.config` is a symlink to `configs/` — editing anything in `~/.config` edits this repo.
- `CpToHome/` holds files symlinked into `~` (`.bashrc`, `.bash_profile`, `.gitconfig`, `.dircolors`, `.local/bin/*`).
- `AUDIT.md` is the workflow-audit tracker. Read it at the start of audit work, update it as items change. It is excluded via `.git/info/exclude` — never stage it.
- Generated, ignored: `configs/hypr/monitors.lua`, `configs/waybar/config` (written by `display-mode.sh`).
- App-rewritten state is ignored on purpose (Thunar accels/xfconf, solaar, pavucontrol, htop, …). Don't re-add it.

## Working rules

- The user commits. Stage the files for one logical change and propose a conventional message (`feat(hypr): …`, `fix(waybar): …`, `chore: …`). Check `git diff` first; split hunks when a file mixes changes.
- Keep config comments minimal: no explanatory or history comments in configs/scripts. Keep the user's own comments. Explain in chat or the commit message instead.
- `sudo` doesn't work from Claude's shell (no TTY): give the user the command to run in a terminal.

## Hyprland (0.57, Lua config)

- Entry: `configs/hypr/hyprland.lua` → `lua/*.lua` (keybinds, windowrules, settings, theme, startup, workspaces, displays, …).
- API reference: `/usr/share/hypr/stubs/hl.meta.lua` (`.luarc.json` points lua-ls at it).
- `hyprctl keyword` and string dispatches (`hyprctl dispatch workspace 2`) are broken. `hyprctl dispatch` evaluates Lua:
  - `hyprctl dispatch 'hl.dsp.focus({ workspace = "e+1" })'`
  - `hyprctl dispatch 'function() Displays.place_workspaces("DP-14", "DP-11") end'`
- In Lua: `hl.dispatch(hl.dsp.…(...))` inside functions; `hl.bind` takes dispatcher objects or functions. Every bind needs a description (`bind()` helper in `keybinds.lua`) — SUPER+H lists them live.
- hy3 is `hl.plugin.hy3.*` (nil on the first parse, so binds have built-in fallbacks). It is built locally against `hyprland-devel`, not hyprpm: after every Hyprland update run `configs/hypr/UserScripts/build-hy3.sh`, then re-login.
- Opacity values are capped at 1.0. `render.cm_auto_hdr = 0` is deliberate (the MSI monitor turned red/washed out in fullscreen video).
- Verify after edits: `hyprctl reload` then `hyprctl configerrors` (must be empty).

## Displays and workspaces

- `UserScripts/display-mode.sh [auto|laptop|dock|extend|mirror|external|reset|event]` generates `monitors.lua`, switches the waybar config, reloads, places workspaces. The monitor watcher (systemd user service) calls it with `event`. SUPER+P is the mode menu.
- Workspaces 1–5 on the main screen, 6–10 on the side screen. Don't renumber workspaces (`workspace.change_id`): waybar 0.15 can't follow it.

## Shell gotchas (Claude's Bash tool)

- `ls` is an eza alias: use `command ls`.
- zoxide replaces `cd`: `export _ZO_DOCTOR=0` silences its warning.
- After a re-login `HYPRLAND_INSTANCE_SIGNATURE` is stale: `export HYPRLAND_INSTANCE_SIGNATURE=$(command ls -t $XDG_RUNTIME_DIR/hypr/ | head -1)`.
- Don't reload kitty with SIGUSR1: it breaks tmux mouse scrolling. Kitty changes apply to new windows.
- Waybar: reload with `pkill -SIGUSR2 waybar`; it can't `include` files whose names contain `[ ]`.
