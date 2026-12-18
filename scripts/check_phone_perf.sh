#!/bin/bash

set -euo pipefail

export PATH="/opt/homebrew/bin:$HOME/Library/Android/sdk/platform-tools:$PATH"

PKG="com.kolibrika.extra_mind_time"
TARGET_DEVICE=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -s|--serial)
            if [[ $# -lt 2 ]]; then
                echo "Error: $1 requires a device serial."
                exit 1
            fi
            TARGET_DEVICE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: ./scripts/check_phone_perf.sh [-s <device_id>]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

if ! command -v adb &> /dev/null; then
    echo "Error: adb not found in PATH or $HOME/Library/Android/sdk/platform-tools"
    exit 1
fi

if [[ -z "$TARGET_DEVICE" ]]; then
    TARGET_DEVICE="$(adb devices | awk '$2 == "device" && $1 !~ /^emulator-/ {print $1}' | head -n 1)"
fi

if [[ -z "$TARGET_DEVICE" ]]; then
    echo "Error: No authorized physical Android device found."
    exit 1
fi

echo "Extra Mind Time - Phone Performance Check ($TARGET_DEVICE)"
echo "=========================================================="

echo ""
echo "1. Active processes (UI vs :monitor isolation):"
adb -s "$TARGET_DEVICE" shell ps -A | grep "$PKG" || echo "  (no active processes)"

echo ""
echo "2. Memory summary for $PKG:monitor:"
adb -s "$TARGET_DEVICE" shell dumpsys meminfo "${PKG}:monitor" | grep -E "TOTAL PSS|TOTAL RSS|TOTAL SWAP|Applications Memory Usage" | head -n 10 || echo "  (:monitor process not running)"

echo ""
echo "3. Instant CPU snapshot:"
adb -s "$TARGET_DEVICE" shell top -b -n 1 | grep "extra_mind_time" || echo "  (0% / not listed in top)"

echo ""
echo "4. Accessibility service enabled state:"
ENABLED_A11Y="$(adb -s "$TARGET_DEVICE" shell settings get secure enabled_accessibility_services | tr -d '\r')"
if echo "$ENABLED_A11Y" | grep -q "$PKG"; then
    echo "  ENABLED ($ENABLED_A11Y)"
else
    echo "  DISABLED ($ENABLED_A11Y)"
fi
