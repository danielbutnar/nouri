#!/usr/bin/env bash
# Sets up Nouri's Android release signing key for the Gradle build, or
# leaves the build on the debug key (app/android/app/build.gradle.kts reads
# app/android/key.properties). Used by .github/workflows/native.yml and by
# .github/workflows/android-key-script.yml, which tests the key that
# tool/new-android-key.ps1 makes on Windows.
#
# Environment:
#   KEYSTORE_BASE64    the PKCS#12 key file, base64 (secret)
#   KEYSTORE_PASSWORD  its password (secret)
#   CERT_SHA256        the certificate's SHA-256 fingerprint (public)
#   GITHUB_REF         which ref is being built
#   RUNNER_TEMP        where the key file is written (removed after the job)
set -euo pipefail

key_file="$RUNNER_TEMP/nouri-release.p12"

# Half a setup (one secret without the other) is a mistake, never "no key".
if [ -n "${KEYSTORE_BASE64:-}" ] && [ -z "${KEYSTORE_PASSWORD:-}" ]; then
  echo "::error::ANDROID_KEYSTORE_BASE64 is set but ANDROID_KEYSTORE_PASSWORD is not (android-release environment)."
  exit 1
fi
if [ -z "${KEYSTORE_BASE64:-}" ] && [ -n "${KEYSTORE_PASSWORD:-}" ]; then
  echo "::error::ANDROID_KEYSTORE_PASSWORD is set but ANDROID_KEYSTORE_BASE64 is not (android-release environment)."
  exit 1
fi
if [ -z "${KEYSTORE_BASE64:-}" ] && [ -z "${KEYSTORE_PASSWORD:-}" ]; then
  msg="No signing key (ANDROID_KEYSTORE_BASE64/ANDROID_KEYSTORE_PASSWORD in the android-release environment): this APK is signed with the runner's debug key and cannot update an earlier install."
  # Once Nouri's key is set up (its fingerprint is recorded), main and tags
  # must never fall back to a debug key, which would publish an APK that
  # cannot update anyone's Nouri. Before that, main still builds and the
  # release text says so; a tag always needs the key.
  if [[ "${GITHUB_REF:-}" == refs/tags/v* ]] || { [ -n "${CERT_SHA256:-}" ] && [[ "${GITHUB_REF:-}" == refs/heads/main ]]; }; then
    echo "::error::$msg"
    exit 1
  fi
  echo "::warning::$msg"
  exit 0
fi
if [ -z "${CERT_SHA256:-}" ]; then
  echo "::error::The key is there but the variable ANDROID_CERT_SHA256 is not, so the APK's signature cannot be checked."
  exit 1
fi

# Tolerates a value pasted with line breaks or spaces.
printf %s "$KEYSTORE_BASE64" | tr -d ' \r\n' | base64 -d > "$key_file" \
  || { echo "::error::ANDROID_KEYSTORE_BASE64 is not base64 text"; exit 1; }

# The key's alias, read from the file: a key exported by Windows has a
# generated name (for example "te-88217f3a-..."), a keytool key the name
# given with -alias. The password reaches keytool through the environment,
# never the command line.
listing=$(keytool -list -v -storetype PKCS12 -keystore "$key_file" -storepass:env KEYSTORE_PASSWORD 2>&1 || true)
alias=$(printf '%s\n' "$listing" | sed -n 's/^Alias name: //p' | head -1)
if [ -z "$alias" ]; then
  echo "::error::The key file could not be opened with its password, or holds no key. keytool: $(printf '%s\n' "$listing" | grep -m1 -i 'error\|exception' || printf '%s\n' "$listing" | head -1)"
  exit 1
fi
echo "Key alias: $alias"

{
  echo "storeFile=$key_file"
  echo "storePassword=$KEYSTORE_PASSWORD"
  echo "keyAlias=$alias"
  echo "keyPassword=$KEYSTORE_PASSWORD"
} > app/android/key.properties
