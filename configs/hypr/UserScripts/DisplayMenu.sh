#!/bin/bash

DISPLAY_MODE="$HOME/.config/hypr/UserScripts/display-mode.sh"
HOME_MAIN="Microstep MAG274Q QD E2 CC2HC24301384"
HOME_SIDE="Samsung Electric Company S24F350 H4ZK102336"

pkill -x rofi && exit 0

MONS=$(hyprctl monitors all -j)
EXTS=$(jq -r '[.[] | select(.name != "eDP-1" and .name != "FALLBACK")] | length' <<< "$MONS")
DOCKED=$(jq -r --arg a "$HOME_MAIN" --arg b "$HOME_SIDE" \
    '[.[] | select(.description == $a or .description == $b)] | length == 2' <<< "$MONS")

read -r CUR_REQ CUR_MODE CUR_MAIN CUR_SIDE < "$XDG_RUNTIME_DIR/display-mode" 2>/dev/null

entries=("auto|Auto|pick by what's plugged in (now: ${CUR_MODE:-?})")
[[ "$DOCKED" == "true" ]] && entries+=("dock|Dock|MSI + Samsung, laptop screen off")
entries+=("laptop|Laptop only|externals off")
if (( EXTS > 0 )); then
    entries+=("extend|Extend|laptop main + external side (no bar on external)")
    entries+=("mirror|Mirror|externals show the laptop screen")
    entries+=("external|External only|laptop screen off")
fi
entries+=("reset|Reset workspaces|move 1–5 / 6–10 back to their screens")
entries+=("settings|Display settings|resolution / scale / position (wdisplays)")

menu=""
for e in "${entries[@]}"; do
    IFS='|' read -r key title desc <<< "$e"
    mark="  "
    if [[ ( "$CUR_REQ" == "auto" && "$key" == "auto" ) || ( "$CUR_REQ" != "auto" && "$key" == "$CUR_MODE" ) ]]; then mark="● "; fi
    menu+=$(printf '%s%-18s %s' "$mark" "$title" "$desc")$'\n'
done

mesg="Current: ${CUR_MODE:-unknown}  ·  main ${CUR_MAIN:-?}$([[ -n "$CUR_SIDE" && "$CUR_SIDE" != "$CUR_MAIN" ]] && echo "  ·  side $CUR_SIDE")"
choice=$(printf '%s' "$menu" | rofi -dmenu -i -no-custom -format i -p "Display mode" -mesg "$mesg" \
    -theme-str 'window { width: 640px; } listview { lines: 9; }') || exit 0
[[ "$choice" =~ ^[0-9]+$ ]] || exit 0

key="${entries[$choice]%%|*}"
case "$key" in
    settings) exec wdisplays ;;
    *)        exec "$DISPLAY_MODE" "$key" ;;
esac
