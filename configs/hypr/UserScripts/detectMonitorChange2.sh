#!/bin/bash

DISPLAY_MODE="$HOME/.config/hypr/UserScripts/display-mode.sh"
TMP_FLAG="/tmp/hypr_monitor_event"
SOCKET2="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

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
        sleep 1
        "$DISPLAY_MODE" event
        rm -f "$TMP_FLAG"
    ) &
}

handle() {
    local event="${1%%>*}"
    if [[ "$event" == "monitoraddedv2" || "$event" == "monitorremovedv2" ]]; then
        schedule_configuration
    fi
}

rm -f "$TMP_FLAG"

# Run once at startup to correct any stale profile from the previous session
# (the service already waits 3s before exec, so Hyprland is ready by now)
"$DISPLAY_MODE" auto

socat -U - UNIX-CONNECT:"$SOCKET2" | while read -r line; do handle "$line"; done
