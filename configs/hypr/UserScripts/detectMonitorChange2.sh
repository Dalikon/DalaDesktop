#!/bin/bash

CONFIGURE_DELAY=0.25
TMP_FLAG="/tmp/hypr_monitor_event"
MONITOR_DIR="$HOME/.config/hypr/Monitor_Profiles"
CURRENT_CONF="$HOME/.config/hypr/monitors.lua"
SCRIPTS_DIR="$HOME/.config/hypr/scripts"

configure_monitors() {
    sleep 1

    # "monitors all" also lists disabled outputs (eDP-1 is disabled in the koleje profile).
    # Decide by output names/descriptions, NOT ids: Hyprland hands out a new, higher id
    # every time a monitor is re-plugged, so id-based matching broke after re-docking.
    MONITORS_JSON=$(echo "j/monitors all" | socat - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock)
    EXTERNALS=$(echo "$MONITORS_JSON" | jq -r '.[] | select(.name != "eDP-1" and .name != "FALLBACK") | .description')
    echo "External monitors:"; echo "${EXTERNALS:-<none>}"

    HOME_MAIN="Microstep MAG274Q QD E2 CC2HC24301384"
    HOME_SECOND="Samsung Electric Company S24F350 H4ZK102336"

    if [[ -z "$EXTERNALS" ]]; then
        echo "Only laptop setup"
        cp "$MONITOR_DIR/laptop_only.lua" "$CURRENT_CONF"
        ln -sf "$HOME/.config/waybar/configs/[TOP] Default Dala Laptop" "$HOME/.config/waybar/config"

    elif grep -qxF "$HOME_MAIN" <<< "$EXTERNALS" && grep -qxF "$HOME_SECOND" <<< "$EXTERNALS"; then
        echo "Dual monitor home setup"
        cp "$MONITOR_DIR/koleje.lua" "$CURRENT_CONF"
        ln -sf "$HOME/.config/waybar/configs/[TOP] Default Dala Koleje" "$HOME/.config/waybar/config"

    else
        echo "Other external monitor(s) setup"
        cp "$MONITOR_DIR/hdmi_only.lua" "$CURRENT_CONF"
        ln -sf "$HOME/.config/waybar/configs/[TOP] Default Dala Laptop" "$HOME/.config/waybar/config"
    fi

    systemctl --user restart waybar.service
    hyprctl reload
    sleep $CONFIGURE_DELAY

    # Read current wallpaper via swww query — never hardcode a path here,
    # as that would reset the wallpaper and break the wallust theme on every monitor event
    # swww 0.9+ uses a binary cache file; grep is broken — use swww query instead
    CURRENT_WALLPAPER=$(swww query | grep 'currently displaying: image:' | head -n 1 | sed 's/.*currently displaying: image: //')
    { [ -z "$CURRENT_WALLPAPER" ] || [ ! -f "$CURRENT_WALLPAPER" ]; } && CURRENT_WALLPAPER="$HOME/Pictures/wallpapers/BKG2.jpg"

    # Re-query monitors after reload so we target the active set
    ACTIVE_MONITORS=$(echo "j/monitors" | socat - UNIX-CONNECT:"$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" \
        | jq -r '.[].name' | paste -sd, -)
    swww img "$CURRENT_WALLPAPER" --outputs "$ACTIVE_MONITORS"

    # Re-generate wallust colors so the theme stays consistent on all monitors
    "$SCRIPTS_DIR/WallustSwww.sh" &
}

schedule_configuration() {
    if [ -f "$TMP_FLAG" ]; then
        touch "$TMP_FLAG"
        return
    fi

    touch "$TMP_FLAG"
    (
        while true; do
            sleep 1
            now=$(date +%s)
            modified=$(stat -c %Y "$TMP_FLAG")
            if (( now - modified >= 1 )); then
                break
            fi
        done
        configure_monitors
        rm -f "$TMP_FLAG"
    ) &
}


handle() {
    line="$1"
    event="${line%%>*}"
    data="${line#*>}"
    data="${data#>}"

    if [[ "$event" == "monitoraddedv2" || "$event" == "monitorremovedv2" ]]; then
        schedule_configuration
    fi
   }

# A flag left behind by a killed previous instance would make schedule_configuration
# ignore every future monitor event, so always start clean.
rm -f "$TMP_FLAG"

# Run once at startup to correct any stale profile from the previous session
# (the service already waits 3s before exec, so Hyprland is ready by now)
configure_monitors

socat -U - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock | while read -r line; do handle "$line"; done
