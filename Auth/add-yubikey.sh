#!/usr/bin/env bash
set -euo pipefail

KEYS="$HOME/.config/Yubico/u2f_keys"
mkdir -p "$(dirname "$KEYS")"

echo "Plug in only the YubiKey you want to add; touch it when it blinks."
if [ -s "$KEYS" ]; then
    printf '%s' "$(cat "$KEYS")" > "$KEYS"
    pamu2fcfg -P -n >> "$KEYS"
else
    pamu2fcfg -P > "$KEYS"
fi
echo >> "$KEYS"
chmod 600 "$KEYS"

echo "Registered keys: $(head -1 "$KEYS" | tr ':' '\n' | tail -n +2 | wc -l)"
