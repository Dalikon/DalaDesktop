#!/bin/bash

pkill -x rofi && exit 0

clients=$(hyprctl clients -j | jq -c '[.[] | select(.mapped and .focusHistoryID > 0)] | sort_by(.focusHistoryID)')
[ "$(jq length <<<"$clients")" -eq 0 ] && exit 0

choice=$(jq -r '.[] | "\(.workspace.name | sub("^special:special$"; "S") | sub("^special:"; "S:"))  \(.title)\u0000icon\u001f\(.class | ascii_downcase)"' <<<"$clients" \
  | rofi -dmenu -i -show-icons -format i -p "Window" -config "$HOME/.config/rofi/config.rasi") || exit 0

addr=$(jq -r ".[$choice].address" <<<"$clients")
[ -n "$addr" ] && [ "$addr" != null ] && hyprctl dispatch "hl.dsp.focus({ window = 'address:$addr' })" >/dev/null
