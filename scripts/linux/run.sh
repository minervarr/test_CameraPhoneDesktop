#!/usr/bin/env bash
# Desktop Linux run helper. Reuses the build tree from scripts/linux/build.sh.
set -euo pipefail
cd "$(dirname "$0")/../.."

BUILD_DIR=${BUILD_DIR:-build/linux_debug}
BIN="$BUILD_DIR/gui/phonecam-desktop"

if [[ ! -x "$BIN" ]]; then
    printf 'run: %s is missing; run ./scripts/linux/build.sh --debug first\n' "$BIN" >&2
    exit 1
fi

if [[ "${XDG_SESSION_TYPE:-}" != "wayland" ]]; then
    printf 'run: warning: XDG_SESSION_TYPE=%s; the UI needs Wayland\n' "${XDG_SESSION_TYPE:-unset}" >&2
fi

exec "$BIN" "$@"
