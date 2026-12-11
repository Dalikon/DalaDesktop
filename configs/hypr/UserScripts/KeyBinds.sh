#!/bin/bash

pkill -x rofi && exit 0

hyprctl binds -j | jq -r '
  def has($bit): ((.modmask / $bit | floor) % 2) == 1;
  def mods: [ (if has(64) then "SUPER" else empty end),
              (if has(4)  then "CTRL"  else empty end),
              (if has(8)  then "ALT"   else empty end),
              (if has(1)  then "SHIFT" else empty end) ];
  def keyname: if .key == "" and .keycode >= 10 and .keycode <= 19
               then ((.keycode - 9) % 10 | tostring) else .key end;
  .[] | select(.has_description)
  | [ ((if .submap != "" then "[" + .submap + "] " else "" end)
       + ((mods + [keyname]) | join(" + "))),
      .description ]
  | @tsv' \
  | awk -F'\t' '!seen[$0]++ { printf "%-34s %s\n", $1, $2 }' \
  | rofi -dmenu -i -p "Keybinds" -config "$HOME/.config/rofi/config-keybinds.rasi" > /dev/null
