-- hyprland.lua — main entry point
-- Replaces hyprland.conf. Switch: rename hyprland.conf -> hyprland.conf.bak,
-- then do a full logout + login (hyprctl reload does NOT switch config files).

require("lua.env")                -- Environment variables
require("lua.startup")            -- Startup applications (exec-once)
-- Monitor profile, written by monitor-watcher.service (untracked in git).
-- On a fresh clone it doesn't exist yet: fall back to the laptop-only profile.
local hypr_dir = os.getenv("HOME") .. "/.config/hypr"
local monitors = hypr_dir .. "/monitors.lua"
local f = io.open(monitors, "r")
if f then f:close() else monitors = hypr_dir .. "/Monitor_Profiles/laptop_only.lua" end
dofile(monitors)
require("lua.workspaces")         -- Workspace rules
require("lua.settings")           -- Input, misc, cursor, binds, xwayland
require("lua.theme")              -- Decorations, blur, shadows, animations
require("lua.keybinds")           -- All keybindings
require("lua.laptop_keybindings") -- Laptop fn keys, backlight, touchpad
require("lua.windowrules")        -- Window and layer rules
