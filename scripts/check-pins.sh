#!/usr/bin/env bash
# Verify the repository's pinned submodules and vendored JSON version.
# Read-only: prints a report and exits non-zero on a mismatch.
set -euo pipefail
cd "$(dirname "$0")/.."

VK_PIN="d90c43f42bbea6a812e227918cd7e864c7535d3e"
FONTS_PIN="0bb1f804edfad37594de5cab2de0d36a7c85f8ef"
CAMERA_PIN="bd1b85b957512685a85780f8464219d65e93ad63"
JSON_PATH="third_party/nlohmann/json.hpp"

fail=0
check_pin() {
    local path="$1" want="$2" got
    if [[ ! -e "$path/.git" && ! -f "$path/.git" ]]; then
        printf 'MISSING  %s (run ./scripts/bootstrap.sh)\n' "$path"
        fail=1
        return
    fi
    got=$(git -C "$path" rev-parse HEAD)
    if [[ "$got" == "$want" ]]; then
        printf 'ok       %s %s\n' "$path" "$got"
    else
        printf 'MISMATCH %s\n  want %s\n  got  %s\n' "$path" "$want" "$got"
        fail=1
    fi
}

check_pin framework/vk_canvas "$VK_PIN"
check_pin assets/fonts       "$FONTS_PIN"

if [[ -e libs/camera_without_blood/.git || -f libs/camera_without_blood/.git ]]; then
    got=$(git -C libs/camera_without_blood rev-parse HEAD)
    if [[ "$got" == "$CAMERA_PIN" ]]; then
        printf 'ok       optional camera reference %s\n' "$got"
    else
        printf 'WARN     optional camera reference at %s (pin %s)\n' "$got" "$CAMERA_PIN"
    fi
else
    printf 'skip     optional camera reference not initialized (post-v1)\n'
fi

if [[ -s "$JSON_PATH" ]]; then
    printf 'ok       %s sha256 %s\n' "$JSON_PATH" "$(sha256sum "$JSON_PATH" | awk '{print $1}')"
else
    printf 'MISSING  %s (run ./scripts/bootstrap.sh)\n' "$JSON_PATH"
    fail=1
fi

if [[ -d framework/vk_canvas/first_party/vulkan_font_engine/core ]]; then
    printf 'ok       nested vulkan_font_engine present\n'
else
    printf 'MISSING  nested vulkan_font_engine (run git submodule update --init --recursive)\n'
    fail=1
fi

exit "$fail"
