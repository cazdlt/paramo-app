#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

KEY_PROPS="android/key.properties"
AAB_PATH="build/app/outputs/bundle/release/app-release.aab"

if [[ ! -f "$KEY_PROPS" ]]; then
    echo "Error: $KEY_PROPS not found. Refusing to build an unsigned/debug-signed release bundle." >&2
    exit 1
fi

VERSION="$(awk '/^version:/ {print $2; exit}' pubspec.yaml)"
echo "Building Páramo release App Bundle (version: $VERSION)..."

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
    echo "Warning: flutter build exited with $BUILD_STATUS (known AGP 9 debug-symbol strip warning), but $AAB_PATH exists. Verifying signature..."
fi

VERIFY_OUTPUT="$(jarsigner -J-Duser.language=en -verify "$AAB_PATH" 2>&1)"
if ! grep -q "jar verified." <<< "$VERIFY_OUTPUT"; then
    echo "Error: jarsigner verification failed." >&2
    tail -n 20 <<< "$VERIFY_OUTPUT" >&2
    exit 1
fi

CERT_INFO="$(keytool -J-Duser.language=en -printcert -jarfile "$AAB_PATH" 2>&1)"
if grep -q "CN=Android Debug" <<< "$CERT_INFO"; then
    echo "Error: $AAB_PATH is signed with the debug keystore." >&2
    exit 1
fi

SIGNER="$(grep -m 1 "^Owner:" <<< "$CERT_INFO" | sed 's/^Owner:[[:space:]]*//' || true)"
SIZE="$(du -h "$AAB_PATH" | awk '{print $1}')"

echo ""
echo "Release AAB ready:"
echo "  Path:    $ROOT_DIR/$AAB_PATH"
echo "  Version: $VERSION"
echo "  Size:    $SIZE"
echo "  Signer:  ${SIGNER:-verified}"
