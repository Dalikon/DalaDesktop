-- Laptop-specific keybinds and device config
-- Migrated from: UserConfigs/Laptops.conf

local home    = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local mod     = "SUPER"

-- Keyboard backlight
hl.bind("xf86KbdBrightnessDown", hl.dsp.exec_cmd(scripts .. "/BrightnessKbd.sh --dec"), { description = "Keyboard backlight down", repeating = true })
hl.bind("xf86KbdBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/BrightnessKbd.sh --inc"), { description = "Keyboard backlight up", repeating = true })

-- ASUS-specific function keys
hl.bind("xf86Launch1", hl.dsp.exec_cmd("rog-control-center"), { description = "ROG control center" })
hl.bind("xf86Launch3", hl.dsp.exec_cmd("asusctl led-mode -n"), { description = "Next keyboard LED mode" })
hl.bind("xf86Launch4", hl.dsp.exec_cmd("asusctl profile -n"), { description = "Next power profile" })

-- Monitor backlight
hl.bind("xf86MonBrightnessDown", hl.dsp.exec_cmd(scripts .. "/Brightness.sh --dec"), { description = "Screen brightness down", repeating = true })
hl.bind("xf86MonBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/Brightness.sh --inc"), { description = "Screen brightness up", repeating = true })

-- Touchpad toggle
hl.bind("xf86TouchpadToggle", hl.dsp.exec_cmd(scripts .. "/TouchPad.sh"), { description = "Toggle touchpad" })

-- Screenshots via F6 (laptops without PrtScr)
hl.bind(mod ..           " + F6", hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --now"), { description = "Screenshot" })
hl.bind(mod .. " + SHIFT + F6",   hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --area"), { description = "Screenshot area" })
hl.bind(mod .. " + CTRL + F6",    hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --in5"), { description = "Screenshot in 5 s" })
hl.bind(mod .. " + ALT + F6",     hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --in10"), { description = "Screenshot in 10 s" })
hl.bind("ALT + F6",               hl.dsp.exec_cmd(scripts .. "/ScreenShot.sh --active"), { description = "Screenshot active window" })

-- Touchpad device toggle (enabled by default)
hl.device({
    name    = "asue1209:00-04f3:319f-touchpad",
    enabled = true,
})
