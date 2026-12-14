#!/bin/bash

set -euo pipefail

export PATH="/opt/homebrew/bin:$HOME/Library/Android/sdk/platform-tools:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
if [[ -z "${JAVA_HOME:-}" ]] && [[ -d "/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home" ]]; then
    export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

INSTALL_ONLY=false
TARGET_DEVICE=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --install-only)
            INSTALL_ONLY=true
            shift
            ;;
        -s|--serial)
            if [[ $# -lt 2 ]]; then
                echo "Error: $1 requires a device serial."
                exit 1
            fi
            TARGET_DEVICE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: ./scripts/install_on_phone.sh [--install-only] [-s <device_id>]"
            echo ""
            echo "Options:"
            echo "  --install-only   Skip flutter pub get / build and install existing release APK"
            echo "  -s, --serial     Target a specific adb device serial"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

echo "Extra Mind Time - Install on Phone"
echo "=================================="

if ! command -v adb &> /dev/null; then
    echo "Error: adb not found in PATH or $HOME/Library/Android/sdk/platform-tools"
    exit 1
fi

if [[ "$INSTALL_ONLY" == false ]] && ! command -v flutter &> /dev/null; then
    echo "Error: flutter not found in PATH or /opt/homebrew/bin"
    exit 1
fi

ADB_OUTPUT="$(adb devices 2>&1)"

if echo "$ADB_OUTPUT" | grep -qE $'\tunauthorized$'; then
    echo "Error: Unauthorized Android device detected. Accept the USB debugging prompt on your phone."
    exit 1
fi

PHYSICAL_DEVICES="$(echo "$ADB_OUTPUT" | awk '$2 == "device" && $1 !~ /^emulator-/ {print $1}')"

if [[ -z "$PHYSICAL_DEVICES" ]]; then
    echo "Error: No authorized physical Android devices found."
    echo ""
    echo "Check that:"
    echo "  - USB debugging is enabled in Developer Options"
    echo "  - Phone is connected via USB and unlocked"
    echo "  - USB debugging authorization was accepted"
    echo ""
    echo "Detected adb devices:"
    echo "$ADB_OUTPUT"
    exit 1
fi

if [[ -z "$TARGET_DEVICE" ]]; then
    TARGET_DEVICE="$(echo "$PHYSICAL_DEVICES" | head -n 1)"
fi

if ! echo "$PHYSICAL_DEVICES" | grep -qx "$TARGET_DEVICE"; then
    echo "Error: Device '$TARGET_DEVICE' is not an authorized physical device."
    echo "Available physical devices:"
    echo "$PHYSICAL_DEVICES"
    exit 1
fi

DEVICE_MODEL="$(adb -s "$TARGET_DEVICE" shell getprop ro.product.model 2>/dev/null | tr -d '\r' || true)"
ANDROID_VER="$(adb -s "$TARGET_DEVICE" shell getprop ro.build.version.release 2>/dev/null | tr -d '\r' || true)"
echo "Target device: ${DEVICE_MODEL:-Android} (Android ${ANDROID_VER:-?}, serial: $TARGET_DEVICE)"

APK_PATH="build/app/outputs/flutter-apk/app-release.apk"

if [[ "$INSTALL_ONLY" == false ]]; then
    echo ""
    echo "Fetching Flutter packages..."
    flutter pub get

    echo ""
    echo "Building release APK..."
    flutter build apk --release
fi

if [[ ! -f "$APK_PATH" ]]; then
    echo "Error: APK not found at $APK_PATH. Run without --install-only first."
    exit 1
fi

echo ""
echo "Installing release APK (preserving app data)..."
adb -s "$TARGET_DEVICE" install -r "$APK_PATH"

echo ""
echo "Installation complete."
echo ""
echo "Next steps on your phone:"
echo "  1. Open Extra Mind Time and grant Accessibility Service, Overlay, Notifications, and Exact Alarms."
echo "  2. On Android 13+, if Accessibility toggle is greyed out for a sideloaded APK:"
echo "     App Info -> 3-dot menu (top right) -> Allow restricted settings -> return to Accessibility."
echo "  3. After starting monitoring, verify memory and CPU with:"
echo "     ./scripts/check_phone_perf.sh -s $TARGET_DEVICE"
