#!/usr/bin/env bash
# Reads the certificate the APK is signed with and, when Nouri's key was
# used, checks it is the one whose fingerprint is recorded (a different key
# would silently stop updates). Writes "fixed <sha256>" or "debug <sha256>"
# to $RUNNER_TEMP/android-signing.txt for the release text.
#
# Usage: tool/ci/android-check-signature.sh <apk>   (run from the repo root)
# Environment: CERT_SHA256 (public fingerprint), ANDROID_HOME, RUNNER_TEMP.
set -euo pipefail

apk="$1"
apksigner=$(ls "$ANDROID_HOME"/build-tools/*/apksigner | sort -V | tail -1)
"$apksigner" verify --print-certs "$apk" | tee "$RUNNER_TEMP/apksigner.txt"
# The first signer's line ends in "certificate SHA-256 digest: <hex>".
cert=$(sed -n 's/.*certificate SHA-256 digest: *\([0-9a-f]*\).*/\1/p' "$RUNNER_TEMP/apksigner.txt" | head -1)
if ! [[ "$cert" =~ ^[0-9a-f]{64}$ ]]; then
  echo "::error::Could not read the APK's certificate SHA-256 (got '$cert')"
  exit 1
fi
echo "Signing certificate SHA-256: $cert"

if [ -f app/android/key.properties ]; then
  expected=$(printf %s "${CERT_SHA256:-}" | tr -d ': \r\n' | tr 'A-F' 'a-f')
  if [ "$cert" != "$expected" ]; then
    echo "::error::The APK is signed with $cert, not Nouri's key ($expected)"
    exit 1
  fi
  echo "fixed $cert" > "$RUNNER_TEMP/android-signing.txt"
else
  echo "debug $cert" > "$RUNNER_TEMP/android-signing.txt"
fi
