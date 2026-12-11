#!/bin/bash
# build-hy3.sh — rebuild hy3 for the installed Hyprland (needs hyprland-devel), then load it
set -euo pipefail

SRC="$HOME/.local/src/hy3"
OUT="$HOME/.local/lib/hyprland/libhy3.so"
HL=$(pkg-config --modversion hyprland)
MINOR="${HL%.*}"

TAG=$(git ls-remote --tags https://github.com/outfoxxed/hy3 \
    | grep -oE "refs/tags/hl${MINOR//./\\.}(\.[0-9]+)*$" | sed 's|refs/tags/||' | sort -V \
    | awk -v want="hl$HL" '{ if ($0 <= want || NR == 1) best = $0 } END { print best }')
[[ -n "$TAG" ]] || { echo "no hy3 release for Hyprland $MINOR yet"; exit 1; }
echo "Hyprland $HL -> hy3 $TAG"

if [[ -d "$SRC/.git" ]]; then
    git -C "$SRC" fetch --depth 1 origin "refs/tags/$TAG:refs/tags/$TAG"
    git -C "$SRC" checkout -q "$TAG"
else
    git clone -q --depth 1 --branch "$TAG" https://github.com/outfoxxed/hy3 "$SRC"
fi

cmake -S "$SRC" -B "$SRC/build" -G Ninja -DCMAKE_BUILD_TYPE=Release > /dev/null
cmake --build "$SRC/build"
install -Dm755 "$SRC/build/libhy3.so" "$OUT"

if hyprctl plugin list 2>/dev/null | grep -q hy3; then
    echo "Built $OUT — log out and back in to load the new build"
else
    hyprctl plugin load "$OUT" && hyprctl reload > /dev/null && echo "Loaded $OUT"
fi
