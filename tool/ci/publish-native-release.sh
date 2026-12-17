#!/usr/bin/env bash
# Publishes the native builds as a GitHub release (.github/workflows/native.yml,
# job "release"). Run from the repository root.
#
# Never creates, moves or deletes a tag, and never deletes a release. The
# workflow's token may not create a ref to a commit whose workflow files
# changed (GitHub refused exactly that once, after the old version had
# already deleted native-latest). So:
# - main: the "native-latest" release and its tag stay where they are; its
#   files are replaced in place (upload --clobber), files this build does
#   not have are removed, and its notes are rewritten. The notes name the
#   commit the files were built from (the tag's commit does not matter).
#   If native-latest does not exist yet, it is created on the existing
#   native-latest tag (--verify-tag); if that tag does not exist either,
#   nothing is published and the log says how to create it. A platform whose build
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

# The commit the current native-latest files were built from, read from
# its notes ("Test builds of Nouri from commit <sha>.").
previous_commit=""
release_exists=false
if ! $is_tag && gh release view native-latest --repo "$REPO" --json name > /dev/null 2>&1; then
  release_exists=true
  previous_commit=$(gh release view native-latest --repo "$REPO" --json body -q .body \
    | sed -n 's/^Test builds of Nouri from commit \([0-9a-f]*\).*/\1/p' | head -1 || true)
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
    if $release_exists && gh release download native-latest --repo "$REPO" --pattern "$f" --dir "$DIST" 2>/dev/null && [ -f "$DIST/$f" ]; then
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
  # The tag was pushed by a person, so the release attaches to it; a re-run
  # finds the release already there and replaces its files.
  if gh release view "$GITHUB_REF_NAME" --repo "$REPO" --json name > /dev/null 2>&1; then
    gh release upload "$GITHUB_REF_NAME" "$DIST"/* --repo "$REPO" --clobber
    gh release edit "$GITHUB_REF_NAME" --repo "$REPO" --notes-file notes.md
  else
    gh release create "$GITHUB_REF_NAME" "$DIST"/* --repo "$REPO" --verify-tag \
      --title "Nouri $GITHUB_REF_NAME" --notes-file notes.md --prerelease
  fi
  exit 0
fi

if ! $release_exists; then
  # First publish (or after the release was removed by hand): attach to the
  # existing native-latest tag, never create it.
  if ! gh release create native-latest "$DIST"/* --repo "$REPO" --verify-tag \
       --title "Nouri: latest native builds" --notes-file notes.md --prerelease; then
    echo "::error::There is no native-latest release, and it could not be made on an existing native-latest tag. A person with push access creates the tag once (it never moves): git push origin <commit>:refs/tags/native-latest"
    exit 1
  fi
  exit 0
fi

# Update in place: new files first (replacing same-named ones), then remove
# files this build does not have, then the notes. Nothing is deleted before
# the new files are up.
gh release upload native-latest "$DIST"/* --repo "$REPO" --clobber
for old in $(gh release view native-latest --repo "$REPO" --json assets -q '.assets[].name'); do
  [ -f "$DIST/$old" ] || gh release delete-asset native-latest "$old" --repo "$REPO" --yes
done
gh release edit native-latest --repo "$REPO" --title "Nouri: latest native builds" --notes-file notes.md --prerelease
