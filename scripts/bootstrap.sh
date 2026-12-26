#!/usr/bin/env bash
# PhoneCam repository bootstrap (Phase 1, P1.1).
#
# Adds the framework and font submodules at the commits Matrix Player uses,
# vendors the JSON header, and verifies the result. It does NOT configure,
# build, install or run anything. Safe to run twice.
#
# Usage:
#   ./scripts/bootstrap.sh
#
# See docs/BOOTSTRAP.md for the reasoning and the full first-build sequence.
set -euo pipefail
cd "$(dirname "$0")/.."

VK_URL="https://github.com/minervarr/src-vulkan-canvas-engine.git"
VK_PIN="d90c43f42bbea6a812e227918cd7e864c7535d3e"

FONTS_URL="https://github.com/minervarr/assets-fonts.git"
FONTS_PIN="0bb1f804edfad37594de5cab2de0d36a7c85f8ef"


JSON_VERSION="3.11.3"
JSON_URL="https://github.com/nlohmann/json/releases/download/v${JSON_VERSION}/json.hpp"
JSON_PATH="third_party/nlohmann/json.hpp"

die() { printf 'bootstrap: %s\n' "$*" >&2; exit 1; }

[[ -d .git ]] || die "run from the repository root (no .git found)"
command -v git >/dev/null || die "git is required"

add_submodule() {
    local path="$1" url="$2"
    if [[ -e "$path/.git" || -f "$path/.git" ]]; then
        printf 'bootstrap: %s already exists, skipping add\n' "$path"
        return
    fi
    printf 'bootstrap: adding %s\n' "$path"
    git submodule add "$url" "$path"
}

add_submodule framework/vk_canvas "$VK_URL"
add_submodule assets/fonts      "$FONTS_URL"

git submodule update --init --recursive framework/vk_canvas assets/fonts

printf 'bootstrap: checking out pinned commits\n'
git -C framework/vk_canvas checkout --detach "$VK_PIN"
git -C assets/fonts       checkout --detach "$FONTS_PIN"

actual_vk=$(git -C framework/vk_canvas rev-parse HEAD)
actual_fonts=$(git -C assets/fonts rev-parse HEAD)
[[ "$actual_vk"    == "$VK_PIN"    ]] || die "vk_canvas pin mismatch: $actual_vk"
[[ "$actual_fonts" == "$FONTS_PIN" ]] || die "fonts pin mismatch: $actual_fonts"

[[ -f framework/vk_canvas/first_party/vulkan_font_engine/core/CMakeLists.txt ]] || \
    die "nested vulkan_font_engine submodule is missing; run git submodule update --init --recursive"

mkdir -p third_party/nlohmann
if [[ ! -s "$JSON_PATH" ]]; then
    printf 'bootstrap: downloading nlohmann/json %s\n' "$JSON_VERSION"
    if command -v curl >/dev/null; then
        curl -fL --retry 3 -o "$JSON_PATH" "$JSON_URL"
    elif command -v wget >/dev/null; then
        wget -O "$JSON_PATH" "$JSON_URL"
    else
        die "curl or wget is required to fetch $JSON_URL"
    fi
fi

printf '\nbootstrap: pins\n'
printf '  vk_canvas : %s\n' "$(git -C framework/vk_canvas rev-parse HEAD)"
printf '  fonts     : %s\n' "$(git -C assets/fonts rev-parse HEAD)"
printf '  json      : %s\n' "$(sha256sum "$JSON_PATH" | awk '{print $1}')"

printf '\nbootstrap: OK. Next: read docs/BOOTSTRAP.md sections 4 (desktop) and 7 (Android).\n'
printf 'bootstrap: camera_without_blood is optional/post-v1 and was not initialized.\n'
printf 'bootstrap: do not commit build output; review git status first.\n'
