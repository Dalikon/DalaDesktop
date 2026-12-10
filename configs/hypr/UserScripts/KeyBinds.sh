#!/bin/bash
# Searchable keybind list (SUPER+H / SUPER+SHIFT+K).
# Reads the LIVE binds from Hyprland, using the descriptions set in lua/keybinds.lua,
# so it is always in sync with the config. Binds without a description are skipped.

# Pressing the key again closes the menu
pkill -x rofi && exit 0

hyprctl binds -j | jq -r '
  def has($bit): ((.modmask / $bit | floor) % 2) == 1;
  def mods: [ (if has(64) then "SUPER" else empty end),
              (if has(4)  then "CTRL"  else empty end),
              (if has(8)  then "ALT"   else empty end),
              (if has(1)  then "SHIFT" else empty end) ];
  # code:10..19 = number row 1..0 (Czech layout binds use keycodes)
  def keyname: if .key == "" and .keycode >= 10 and .keycode <= 19
               then ((.keycode - 9) % 10 | tostring) else .key end;
  .[] | select(.has_description)
  | [ ((if .submap != "" then "[" + .submap + "] " else "" end)
       + ((mods + [keyname]) | join(" + "))),
      .description ]
  | @tsv' \
  | awk -F'\t' '!seen[$0]++ { printf "%-34s %s\n", $1, $2 }' \
  | rofi -dmenu -i -p "Keybinds" -config "$HOME/.config/rofi/config-keybinds.rasi" > /dev/null
