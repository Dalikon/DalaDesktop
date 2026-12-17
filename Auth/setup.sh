#!/usr/bin/env bash
set -euo pipefail

sudo dnf install -y pam-u2f pamu2fcfg

sudo authselect disable-feature with-fingerprint
sudo authselect enable-feature with-pam-u2f

sudo tee /etc/security/pam_u2f.conf >/dev/null <<'EOF'
userpresence = 0
EOF

[ -s "$HOME/.config/Yubico/u2f_keys" ] || "$(dirname "$0")/add-yubikey.sh"

fprintd-list "$USER" | grep -q 'Fingerprints for user' || fprintd-enroll -f right-index-finger
