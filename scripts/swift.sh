#!/bin/bash
set -euo pipefail

project_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_root"

# This selection is process-local. Respect an explicit caller selection.
if [ -z "${DEVELOPER_DIR:-}" ]; then
    if [ -d /Library/Developer/CommandLineTools ]; then
        export DEVELOPER_DIR=/Library/Developer/CommandLineTools
    else
        export DEVELOPER_DIR="$(/usr/bin/xcode-select -p)"
    fi
fi

export SDKROOT="$(/usr/bin/xcrun --show-sdk-path)"
export CLANG_MODULE_CACHE_PATH="$project_root/.build/ModuleCache"
export SWIFTPM_MODULECACHE_OVERRIDE="$project_root/.build/ModuleCache"
swift_bin="$(/usr/bin/xcrun --find swift)"
action="${1:-test}"
if [ "$#" -gt 0 ]; then shift; fi

case "$action" in
    build|test|package) ;;
    *) echo 'Usage: scripts/swift.sh {build|test|package} [SwiftPM options]' >&2; exit 64 ;;
esac

testing_options=()
if [ "$action" = test ]; then
    source "$project_root/scripts/swift-testing-paths.sh"
    copysaver_testing_options "$DEVELOPER_DIR"
fi

exec "$swift_bin" "$action" \
    --scratch-path "$project_root/.build" \
    --cache-path "$project_root/.build/cache" \
    --config-path "$project_root/.build/config" \
    --security-path "$project_root/.build/security" \
    ${testing_options[@]+"${testing_options[@]}"} "$@"
