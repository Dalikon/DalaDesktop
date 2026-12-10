-- Keybindings
-- Sources: configs/Keybinds.conf (JaKooLit) + UserConfigs/UserKeybinds.conf
--
-- Every bind gets a description: SUPER+H / SUPER+SHIFT+K list them live from
-- `hyprctl binds -j` (UserScripts/KeyBinds.sh), so the help can't go stale.
-- Never use `hyprctl dispatch/keyword ...` strings here — they're broken in
-- Lua mode. Use hl.dsp.* objects or a Lua function instead.

local home     = os.getenv("HOME")
local scripts  = home .. "/.config/hypr/scripts"
local uscripts = home .. "/.config/hypr/UserScripts"
local mod      = "SUPER"

-- Default apps (inlined from defaults.lua)
local term  = "kitty"
local files = "thunar"

local hy3 = hl.plugin.hy3

local function bind(keys, dispatcher, desc, opts)
    opts = opts or {}
    opts.description = desc
    return hl.bind(keys, dispatcher, opts)
end

---------------------------------------------------------------------------
-- Session
---------------------------------------------------------------------------
bind("CTRL + ALT + Delete", hl.dsp.exit(),            "Exit Hyprland")
bind(mod .. " + Q",         hl.dsp.window.close(),    "Close window")
bind(mod .. " + SHIFT + Q", hl.dsp.window.kill(),     "Kill window")
bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -t -sw"),          "Notification center")
bind(mod .. " + X",         hl.dsp.exec_cmd(scripts  .. "/LockScreen.sh"),    "Lock screen")
bind(mod .. " + CTRL + X",  hl.dsp.exec_cmd(uscripts .. "/LockAndSuspend.sh"), "Lock and suspend")

---------------------------------------------------------------------------
-- Applications
---------------------------------------------------------------------------
bind(mod .. " + D",      hl.dsp.exec_cmd("pkill rofi || true && rofi -show drun -modi drun,filebrowser,run,window"), "App launcher (rofi)")
bind(mod .. " + B",      hl.dsp.exec_cmd("brave-browser --ozone-platform=wayland --enable-features=UseOzonePlatform"), "Brave")
bind(mod .. " + Return", hl.dsp.exec_cmd(term),  "Terminal")
bind(mod .. " + E",      hl.dsp.exec_cmd(files), "File manager")
bind(mod .. " + SHIFT + Return", hl.dsp.exec_cmd("[float; move 15% 5%; size 70% 60%] " .. term), "Floating terminal")
bind(mod .. " + M",      hl.dsp.exec_cmd("wayscriber --daemon-toggle"), "Screen annotation (wayscriber)")

---------------------------------------------------------------------------
-- Layout fallback (master) — only when hy3 failed to load
---------------------------------------------------------------------------
-- These master-layout dispatchers do nothing under hy3, so they are only bound
-- in the fallback case. Under hy3, SUPER+I/J/K/P, SUPER+CTRL+D and
-- SUPER+CTRL+Return are free.
if not hy3 then
    bind(mod .. " + CTRL + D",      hl.dsp.layout("removemaster"),   "Master: remove master")
    bind(mod .. " + I",             hl.dsp.layout("addmaster"),      "Master: add master")
    bind(mod .. " + J",             hl.dsp.layout("cyclenext"),      "Master: next window")
    bind(mod .. " + K",             hl.dsp.layout("cycleprev"),      "Master: previous window")
    bind(mod .. " + CTRL + Return", hl.dsp.layout("swapwithmaster"), "Master: swap with master")
end

---------------------------------------------------------------------------
-- hy3 focus and window movement
---------------------------------------------------------------------------
-- hy3 is loaded by `hyprpm reload` after startup, so it is nil on the first
-- config parse (and whenever the plugin fails to load, e.g. after a Hyprland
-- update before `hyprpm update`). Fall back to built-in dispatchers then.
local dirs = { left = "l", right = "r", up = "u", down = "d" }
for key, d in pairs(dirs) do
    if hy3 then
        bind(mod ..           " + " .. key, hy3.move_focus(d),  "Focus " .. key)
        bind(mod .. " + SHIFT + " .. key, hy3.move_window(d), "Move window " .. key)
    else
        bind(mod ..           " + " .. key, hl.dsp.focus({ direction = key }),       "Focus " .. key)
        bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = key }), "Move window " .. key)
    end
end

if hy3 then
    bind(mod .. " + T", hy3.change_group("toggletab"), "hy3: toggle tabbed group")
end

---------------------------------------------------------------------------
-- Window state
---------------------------------------------------------------------------
-- Float every window on the workspace; if they are all floating already, tile them all.
-- (Replaces `workspaceopt allfloat`, which no longer exists.)
local function toggle_float_all()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local wins = hl.get_workspace_windows(ws.id)
    local any_tiled = false
    for _, w in ipairs(wins) do
        if not w.floating then any_tiled = true; break end
    end
    for _, w in ipairs(wins) do
        if w.floating ~= any_tiled then
            hl.dispatch(hl.dsp.window.float({ action = "toggle", window = w }))
        end
    end
end

bind(mod .. " + SHIFT + F",   hl.dsp.window.fullscreen(),  "Fullscreen")
bind(mod .. " + CTRL + F",    hl.dsp.window.fullscreen(1), "Maximize (keep bar)")
bind(mod .. " + SPACE",       hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind(mod .. " + ALT + SPACE", toggle_float_all, "Float / tile all windows on workspace")
bind(mod .. " + CTRL + O",    hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }), "Toggle window opacity")

---------------------------------------------------------------------------
-- Groups
---------------------------------------------------------------------------
bind(mod .. " + G",          hl.dsp.group.toggle(), "Hyprland group: toggle")
bind(mod .. " + CTRL + Tab", hl.dsp.group.next(),   "Hyprland group: next")

-- Cycle floating windows, bring to top
bind("ALT + Tab", hl.dsp.window.cycle_next(), "Cycle windows")
hl.bind("ALT + Tab", hl.dsp.window.bring_to_top())

---------------------------------------------------------------------------
-- Resize and swap
---------------------------------------------------------------------------
-- relative = true is required; without it resize sets an exact size (e.g. 50x0).
-- right/down grow the window, left/up shrink it.
local resize_step = 50
local resize_dirs = {
    left  = { x = -resize_step, y = 0 },
    right = { x =  resize_step, y = 0 },
    up    = { x = 0, y = -resize_step },
    down  = { x = 0, y =  resize_step },
}
local function resize(delta)
    return hl.dsp.window.resize({ x = delta.x, y = delta.y, relative = true })
end

for key, delta in pairs(resize_dirs) do
    bind(mod .. " + CTRL + SHIFT + " .. key, resize(delta), "Resize " .. key, { repeating = true })
end

-- Resize mode: SUPER+R, then arrows / hjkl (hold to repeat); Esc, Return or SUPER+R to exit
local vim_keys = { left = "h", down = "j", up = "k", right = "l" }
hl.define_submap("resize", function()
    for key, delta in pairs(resize_dirs) do
        bind(key,           resize(delta), "Resize " .. key, { repeating = true })
        bind(vim_keys[key], resize(delta), "Resize " .. key, { repeating = true })
    end
    bind("escape",      hl.dsp.submap("reset"), "Exit resize mode")
    bind("Return",      hl.dsp.submap("reset"), "Exit resize mode")
    bind(mod .. " + R", hl.dsp.submap("reset"), "Exit resize mode")
end)
bind(mod .. " + R", hl.dsp.submap("resize"), "Resize mode (arrows/hjkl)")

for _, key in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + ALT + " .. key, hl.dsp.window.swap({ direction = key }), "Swap window " .. key)
end

---------------------------------------------------------------------------
-- Workspace navigation
---------------------------------------------------------------------------
bind(mod ..           " + Tab", hl.dsp.focus({ workspace = "m+1" }), "Next workspace on monitor")
bind(mod .. " + SHIFT + Tab",   hl.dsp.focus({ workspace = "m-1" }), "Previous workspace on monitor")

bind(mod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "special" }), "Send window to scratchpad")
bind(mod .. " + U",         hl.dsp.workspace.toggle_special(),            "Show/hide scratchpad")
bind(mod .. " + W",         hl.dsp.workspace.toggle_special("workflow"),  "Show/hide workflow page")

-- Switch / move / silent-move workspaces 1–10
-- code:10 = key 1 … code:19 = key 0 (Czech layout compatibility)
for i = 1, 10 do
    local code = "code:" .. (9 + i)
    bind(mod ..              " + " .. code, hl.dsp.focus({ workspace = i }),                       "Go to workspace " .. i)
    bind(mod .. " + SHIFT + " .. code,      hl.dsp.window.move({ workspace = i, follow = false }), "Send window to workspace " .. i)
end

bind(mod .. " + SHIFT + bracketleft",  hl.dsp.window.move({ workspace = "-1", follow = false }), "Send window to previous workspace")
bind(mod .. " + SHIFT + bracketright", hl.dsp.window.move({ workspace = "+1", follow = false }), "Send window to next workspace")

---------------------------------------------------------------------------
-- Media keys
---------------------------------------------------------------------------
bind("xf86audioraisevolume", hl.dsp.exec_cmd(scripts .. "/Volume.sh --inc"),        "Volume up",   { repeating = true, locked = true })
bind("xf86audiolowervolume", hl.dsp.exec_cmd(scripts .. "/Volume.sh --dec"),        "Volume down", { repeating = true, locked = true })
bind("xf86AudioMicMute",     hl.dsp.exec_cmd(scripts .. "/Volume.sh --toggle-mic"), "Mute mic",    { locked = true })
bind("xf86audiomute",        hl.dsp.exec_cmd(scripts .. "/Volume.sh --toggle"),     "Mute audio",  { locked = true })

bind("xf86AudioPause", hl.dsp.exec_cmd(scripts .. "/MediaCtrl.sh --pause"), "Play/pause",     { locked = true })
bind("xf86AudioPlay",  hl.dsp.exec_cmd(scripts .. "/MediaCtrl.sh --pause"), "Play/pause",     { locked = true })
bind("xf86AudioNext",  hl.dsp.exec_cmd(scripts .. "/MediaCtrl.sh --nxt"),   "Next track",     { locked = true })
bind("xf86AudioPrev",  hl.dsp.exec_cmd(scripts .. "/MediaCtrl.sh --prv"),   "Previous track", { locked = true })
bind("xf86audiostop",  hl.dsp.exec_cmd(scripts .. "/MediaCtrl.sh --stop"),  "Stop media",     { locked = true })

---------------------------------------------------------------------------
-- Screenshots
---------------------------------------------------------------------------
bind(mod ..                    " + Print", hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --now"),    "Screenshot")
bind(mod .. " + SHIFT +        Print",     hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --area"),   "Screenshot area")
bind(mod .. " + CTRL +         Print",     hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --in5"),    "Screenshot in 5 s")
bind(mod .. " + CTRL + SHIFT + Print",     hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --in10"),   "Screenshot in 10 s")
bind("ALT + Print",                        hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --active"), "Screenshot active window")
bind(mod .. " + SHIFT + S",                hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --swappy"), "Screenshot area + edit (swappy)")

---------------------------------------------------------------------------
-- Utilities and scripts
---------------------------------------------------------------------------
bind(mod .. " + H",          hl.dsp.exec_cmd(uscripts .. "/KeyBinds.sh"),           "Search keybinds")
bind(mod .. " + SHIFT + K",  hl.dsp.exec_cmd(uscripts .. "/KeyBinds.sh"),           "Search keybinds")
bind(mod .. " + ALT + R",    hl.dsp.exec_cmd(uscripts .. "/Refresh.sh"),            "Refresh bar/notifications/etc.")
bind(mod .. " + ALT + E",    hl.dsp.exec_cmd(scripts  .. "/RofiEmoji.sh"),          "Emoji picker")
bind(mod .. " + ALT + V",    hl.dsp.exec_cmd(scripts  .. "/ClipManager.sh"),        "Clipboard history")
bind(mod .. " + CTRL + R",   hl.dsp.exec_cmd(scripts  .. "/RofiThemeSelector.sh"),  "Rofi theme")
bind(mod .. " + CTRL + S",   function()
    local mons = hl.get_monitors()
    if #mons == 2 then
        hl.dispatch(hl.dsp.workspace.swap_monitors({ monitor1 = mons[1].name, monitor2 = mons[2].name }))
    end
end, "Swap workspaces between monitors")
bind(mod .. " + SHIFT + M",  hl.dsp.exec_cmd(uscripts .. "/RofiBeats.sh"),          "Online music (RofiBeats)")
bind(mod .. " + SHIFT + W",  hl.dsp.exec_cmd(uscripts .. "/WallpaperSelect.sh"),    "Wallpaper picker")
bind(mod .. " + SHIFT + A",  hl.dsp.exec_cmd(scripts  .. "/Animations.sh"),         "Animation preset")

-- Waybar
bind(mod .. " + CTRL + ALT + B", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"),         "Show/hide waybar")
bind(mod .. " + CTRL + B",       hl.dsp.exec_cmd(scripts  .. "/WaybarStyles.sh"), "Waybar style")
bind(mod .. " + ALT + B",        hl.dsp.exec_cmd(scripts  .. "/WaybarLayout.sh"), "Waybar layout")

-- Desktop zoom (magnifier). Was `hyprctl keyword`, which Lua mode rejects.
local function zoom(mult)
    return function()
        local f = hl.get_config("cursor.zoom_factor")
        if type(f) ~= "number" or f < 1 then f = 1 end
        f = math.max(1, math.min(f * mult, 16))
        hl.config({ cursor = { zoom_factor = f } })
    end
end
bind(mod .. " + ALT + mouse_up",   zoom(2.0), "Zoom in (scroll up)")
bind(mod .. " + ALT + mouse_down", zoom(0.5), "Zoom out (scroll down)")

---------------------------------------------------------------------------
-- Mouse
---------------------------------------------------------------------------
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   "Drag window",   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })
