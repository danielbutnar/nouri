#!/usr/bin/env bash
# Marks a web build as the preview (app/lib/data/preview_build.dart) outside
# the app itself: the browser tab, the iPhone home-screen name and the
# installed app's name say "Nouri preview", so a preview added to the home
# screen is never taken for the family app; and a robots "noindex" keeps it
# out of search engines (it is unlisted: Daniel's decision, 2026-12-17). The
# banner inside the app is the build's own (NOURI_PREVIEW).
#
#   tool/ci/mark-preview-web.sh app/build/preview
#
# Fails if a line it should change is not there, so a change to
# app/web/index.html or manifest.json cannot silently skip it.
set -euo pipefail

dir="${1:?usage: mark-preview-web.sh <web build directory>}"
index="$dir/index.html"
manifest="$dir/manifest.json"

replace() { # file, exact old text, new text
  local file="$1" old="$2" new="$3"
  if ! grep -qF -- "$old" "$file"; then
    echo "mark-preview-web: \"$old\" not found in $file" >&2
    exit 1
  fi
  OLD="$old" NEW="$new" perl -0pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' "$file"
}

replace "$index" '<title>Nouri</title>' '<title>Nouri preview</title>'
replace "$index" '<meta charset="UTF-8">' '<meta charset="UTF-8">
  <meta name="robots" content="noindex, nofollow">'
replace "$index" '<meta name="apple-mobile-web-app-title" content="Nouri">' \
  '<meta name="apple-mobile-web-app-title" content="Nouri preview">'
replace "$manifest" '"name": "Nouri",' '"name": "Nouri preview",'
replace "$manifest" '"short_name": "Nouri",' '"short_name": "Nouri preview",'
echo "Marked $dir as the preview."
