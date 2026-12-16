#!/usr/bin/env bash
# Firebase Local Emulator Suite (Auth + Firestore) for the demo project demo-nouri, configured by
# firebase/firebase.json (auth 127.0.0.1:9099, Firestore 127.0.0.1:8080, rules firebase/firestore.rules).
# A demo- project never reaches a real Google server and needs no login; this runs offline once the
# Firestore emulator jar is cached (~/.cache/firebase/emulators).
#
#   tool/firebase/emulators.sh            start the emulators in the foreground (Ctrl-C stops them)
#   tool/firebase/emulators.sh test       start them, run packages/sync's emulator tests, stop them
#   tool/firebase/emulators.sh exec CMD   start them, run CMD (from the repo root), stop them
#
# The Firebase CLI is taken from $FIREBASE_BIN, else `firebase` on PATH, else firebase/node_modules,
# else ~/fbtools/node_modules. The rules tests (firebase/test) use their own config and ports
# (firebase/firebase.rules-test.json: 8180 / 9199), so both can run at once.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"

firebase_bin="${FIREBASE_BIN:-}"
if [[ -z "$firebase_bin" ]]; then
  if command -v firebase >/dev/null 2>&1; then
    firebase_bin="$(command -v firebase)"
  elif [[ -x firebase/node_modules/.bin/firebase ]]; then
    firebase_bin="$root/firebase/node_modules/.bin/firebase"
  elif [[ -x "$HOME/fbtools/node_modules/.bin/firebase" ]]; then
    firebase_bin="$HOME/fbtools/node_modules/.bin/firebase"
  else
    echo "Firebase CLI not found. Install firebase-tools (npm i -g firebase-tools) or set FIREBASE_BIN." >&2
    exit 1
  fi
fi

common=(--only auth,firestore --project demo-nouri --config firebase/firebase.json)

case "${1:-start}" in
  start)
    exec "$firebase_bin" emulators:start "${common[@]}"
    ;;
  test)
    exec "$firebase_bin" emulators:exec "${common[@]}" "cd packages/sync && dart test -t emulator --reporter expanded"
    ;;
  exec)
    shift
    [[ $# -gt 0 ]] || { echo "usage: $0 exec COMMAND" >&2; exit 2; }
    exec "$firebase_bin" emulators:exec "${common[@]}" "$*"
    ;;
  *)
    echo "usage: $0 [start|test|exec COMMAND]" >&2
    exit 2
    ;;
esac
