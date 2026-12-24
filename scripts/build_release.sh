#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

BUILD_APK=true
while [[ $# -gt 0 ]]; do
    case "$1" in
        --aab-only)
            BUILD_APK=false
            shift
            ;;
        -h|--help)
            echo "Usage: ./scripts/build_release.sh [--aab-only]"
            echo ""
            echo "Builds and verifies the signed release AAB (for Play Store) and release APK (for phone testing)."
            echo "  --aab-only   Build only the Play Store App Bundle (.aab)"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

KEY_PROPS="android/key.properties"
AAB_PATH="build/app/outputs/bundle/release/app-release.aab"
AAB_SYMLINK="store_assets/app-release.aab"
APK_PATH="build/app/outputs/flutter-apk/app-release.apk"

if [[ ! -f "$KEY_PROPS" ]]; then
    echo "Error: $KEY_PROPS not found. Refusing to build an unsigned/debug-signed release." >&2
    exit 1
fi

VERSION="$(awk '/^version:/ {print $2; exit}' pubspec.yaml)"
echo "Building Páramo release artifacts (version: $VERSION)..."

flutter analyze

rm -f "$AAB_PATH"

set +e
flutter build appbundle --release
BUILD_STATUS=$?
set -e

if [[ ! -f "$AAB_PATH" ]]; then
    echo "Error: Release AAB was not generated at $AAB_PATH (exit code $BUILD_STATUS)." >&2
    exit "${BUILD_STATUS:-1}"
fi

if [[ "$BUILD_STATUS" -ne 0 ]]; then
    echo "Warning: flutter build appbundle exited with $BUILD_STATUS (known AGP 9 debug-symbol strip warning), but $AAB_PATH exists. Verifying signature..."
fi

VERIFY_OUTPUT="$(jarsigner -J-Duser.language=en -verify "$AAB_PATH" 2>&1)"
if ! grep -q "jar verified." <<< "$VERIFY_OUTPUT"; then
    echo "Error: jarsigner verification failed for $AAB_PATH." >&2
    tail -n 20 <<< "$VERIFY_OUTPUT" >&2
    exit 1
fi

CERT_INFO="$(keytool -J-Duser.language=en -printcert -jarfile "$AAB_PATH" 2>&1)"
if grep -q "CN=Android Debug" <<< "$CERT_INFO"; then
    echo "Error: $AAB_PATH is signed with the debug keystore." >&2
    exit 1
fi

mkdir -p "$(dirname "$AAB_SYMLINK")"
ln -sfn "../$AAB_PATH" "$AAB_SYMLINK"

SIGNER="$(grep -m 1 "^Owner:" <<< "$CERT_INFO" | sed 's/^Owner:[[:space:]]*//' || true)"
AAB_SIZE="$(du -h "$AAB_PATH" | awk '{print $1}')"

if [[ "$BUILD_APK" == true ]]; then
    rm -f "$APK_PATH"
    set +e
    flutter build apk --release
    APK_STATUS=$?
    set -e

    if [[ ! -f "$APK_PATH" ]]; then
        echo "Error: Release APK was not generated at $APK_PATH (exit code $APK_STATUS)." >&2
        exit "${APK_STATUS:-1}"
    fi

    if [[ "$APK_STATUS" -ne 0 ]]; then
        echo "Warning: flutter build apk exited with $APK_STATUS (known AGP 9 debug-symbol strip warning), but $APK_PATH exists. Verifying signature..."
    fi

    SDK_ROOT="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
    APKSIGNER="$(find "$SDK_ROOT/build-tools" -name apksigner 2>/dev/null | sort -V | tail -n 1 || true)"
    if [[ -z "$APKSIGNER" || ! -x "$APKSIGNER" ]]; then
        echo "Error: apksigner not found under $SDK_ROOT/build-tools." >&2
        exit 1
    fi

    APK_VERIFY_OUTPUT="$("$APKSIGNER" verify --print-certs "$APK_PATH" 2>&1)" || {
        echo "Error: apksigner verification failed for $APK_PATH." >&2
        tail -n 20 <<< "$APK_VERIFY_OUTPUT" >&2
        exit 1
    }

    if grep -q "CN=Android Debug" <<< "$APK_VERIFY_OUTPUT"; then
        echo "Error: $APK_PATH is signed with the debug keystore." >&2
        exit 1
    fi

    APK_SIZE="$(du -h "$APK_PATH" | awk '{print $1}')"
fi

echo ""
echo "Release build ready:"
echo "  Version: $VERSION"
echo "  Signer:  ${SIGNER:-verified}"
echo "  AAB:     $ROOT_DIR/$AAB_PATH ($AAB_SIZE)"
echo "  Link:    $ROOT_DIR/$AAB_SYMLINK"
if [[ "$BUILD_APK" == true ]]; then
    echo "  APK:     $ROOT_DIR/$APK_PATH ($APK_SIZE)"
    echo ""
    echo "Install on connected phone with:"
    echo "  ./scripts/install_on_phone.sh --install-only"
fi
