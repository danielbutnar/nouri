#!/usr/bin/env bash
# Publishes the native builds as a GitHub release (.github/workflows/native.yml,
# job "release"). Run from the repository root.
#
# - main: replaces the "native-latest" pre-release. A platform whose build
#   did not succeed (failed, cancelled, never got a runner) never blocks the
#   others: its files from the previous native-latest are carried over and
#   the notes say so, or the notes say this build has none. Nothing from a
#   failed job is ever published: only artifacts of successful jobs are in
#   dist/ (the workflow downloads them per job).
# - v* tags: every platform must have succeeded (checked again here).
#
# Environment:
#   RESULT_ANDROID, RESULT_LINUX, RESULT_WINDOWS, RESULT_MACOS  job results
#   GITHUB_REF, GITHUB_REF_NAME, GITHUB_SHA, REPO, GH_TOKEN
#   DIST (default dist): the successful jobs' files
set -euo pipefail

DIST="${DIST:-dist}"
mkdir -p "$DIST"
is_tag=false
[[ "$GITHUB_REF" == refs/tags/v* ]] && is_tag=true

platforms=(windows android linux macos)
declare -A label=([windows]=Windows [android]=Android [linux]=Linux [macos]=macOS)
declare -A files=(
  [windows]="nouri-windows-setup.exe nouri-windows-x64.zip"
  [android]="nouri-android.apk"
  [linux]="nouri-x86_64.AppImage nouri-linux-x64.tar.gz"
  [macos]="nouri-macos.dmg nouri-macos.zip"
)
result_of() { local v="RESULT_${1^^}"; printf %s "${!v:-missing}"; }

# Screenshots from the smoke tests are not downloads.
rm -f "$DIST"/*.png

previous_commit=""
if ! $is_tag; then
  previous_commit=$(gh release view native-latest --repo "$REPO" --json targetCommitish -q .targetCommitish 2>/dev/null || true)
fi

build_notes=""
fresh=0
for p in "${platforms[@]}"; do
  result=$(result_of "$p")
  if [ "$result" = success ]; then
    for f in ${files[$p]}; do
      [ -f "$DIST/$f" ] || { echo "::error::$p succeeded but $f is missing from its artifact"; exit 1; }
    done
    fresh=$((fresh + 1))
    continue
  fi
  if $is_tag; then
    echo "::error::The $p build did not succeed ($result); a tagged release needs every platform."
    exit 1
  fi
  echo "::warning::The $p build did not succeed ($result); carrying over the previous ${label[$p]} files."
  carried=()
  for f in ${files[$p]}; do
    rm -f "$DIST/$f"
    if gh release download native-latest --repo "$REPO" --pattern "$f" --dir "$DIST" 2>/dev/null && [ -f "$DIST/$f" ]; then
      carried+=("$f")
    fi
  done
  if [ ${#carried[@]} -gt 0 ]; then
    build_notes+="- **${label[$p]}:** this build has no new ${label[$p]} files (its build did not finish: $result). The ${label[$p]} downloads here are from the previous build${previous_commit:+, commit ${previous_commit::7}}."$'\n'
  else
    build_notes+="- **${label[$p]}:** this build has no ${label[$p]} files (its build did not finish: $result), and the previous build had none to carry over."$'\n'
  fi
done
if [ "$fresh" -eq 0 ]; then
  echo "::error::No platform built successfully; nothing to publish (native-latest is left as it was)."
  exit 1
fi
if [ -n "$build_notes" ]; then
  build_notes=$'**Not every platform built this time:**\n'"$build_notes"
fi

# How the APK is signed (android-signing.txt comes from a successful
# Android job; a carried-over APK keeps the previous release's notes).
kind=carried
cert=""
if [ -f "$DIST/android-signing.txt" ]; then
  read -r kind cert < "$DIST/android-signing.txt"
  rm -f "$DIST/android-signing.txt"
fi
case "$kind" in
  fixed)
    signing="Signed with Nouri's own key (certificate SHA-256 \`$cert\`). From now on a newer APK installs over the older one and keeps your data. **Once only:** if Nouri on your phone came from an older test build signed with a temporary key, Android refuses this one (\"App not installed\" or \"conflicts with an existing package\"). Uninstall that old Nouri first; this deletes its data on the phone. Me › Export my data keeps a copy, but it cannot be imported back yet."
    signing_ro="Acest APK e semnat cu cheia proprie a lui Nouri; de acum, un APK nou se instalează peste cel vechi și își păstrează datele. O singură dată: dacă ai un Nouri de test mai vechi, semnat cu o cheie temporară, dezinstalează-l întâi (datele lui de pe telefon se pierd)."
    ;;
  debug)
    signing="**This APK is signed with a temporary key, not Nouri's own.** Android refuses to install it over an earlier Nouri (\"App not installed\"); you would have to uninstall Nouri first, which deletes its data on the phone. Me › Export my data keeps a copy, but it cannot be imported back yet."
    signing_ro="Atenție: acest APK e semnat cu o cheie temporară. Nu se poate instala peste un Nouri existent; ar trebui să-l dezinstalezi întâi, iar datele de pe telefon se pierd."
    ;;
  *)
    signing="This APK is unchanged from the previous build${previous_commit:+ (commit ${previous_commit::7})}; how it is signed is as that build's notes said."
    signing_ro="Acest APK este cel din versiunea anterioară; semnătura lui este cea descrisă atunci."
    ;;
esac

# Checksums of exactly what is published.
(cd "$DIST" && rm -f SHA256SUMS.txt && sha256sum -- * > SHA256SUMS.txt)
cat "$DIST/SHA256SUMS.txt"
ls -l "$DIST"

export SHA="${GITHUB_SHA::7}" ANDROID_SIGNING="$signing" ANDROID_SIGNING_RO="$signing_ro" BUILD_NOTES="$build_notes"
python3 - > notes.md <<'PY'
import os, sys
t = open(".github/release-notes.md").read()
for key in ("SHA", "BUILD_NOTES", "ANDROID_SIGNING_RO", "ANDROID_SIGNING"):
    t = t.replace("{" + key + "}", os.environ[key])
sys.stdout.write(t)
PY
cat notes.md

if $is_tag; then
  # A re-run finds the release already there and replaces its files.
  gh release create "$GITHUB_REF_NAME" "$DIST"/* --repo "$REPO" --title "Nouri $GITHUB_REF_NAME" --notes-file notes.md --prerelease \
    || gh release upload "$GITHUB_REF_NAME" "$DIST"/* --repo "$REPO" --clobber
else
  gh release delete native-latest --repo "$REPO" --yes --cleanup-tag || true
  gh release create native-latest "$DIST"/* --repo "$REPO" --target "$GITHUB_SHA" \
    --title "Nouri: latest native builds" --notes-file notes.md --prerelease
fi
