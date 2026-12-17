#!/usr/bin/env bash
# The durable private store (docs/data/private-store.md; 0002 audit answer C; 0006 "Prices: Daniel's override").
#
# The private folder ~/.nouri/private (collected price packs, the collector's weekly guard and daily ledger in
# prices/log/, share-alike recipe YAML, compiled private packs) is saved to a PRIVATE git repository, so it outlives
# the machine. The git data lives beside the folder (~/.nouri/private.git), never inside it: the folder itself is
# not a git working tree, so the tools that refuse to write into one keep working.
#
# Usage (from anywhere; the repository is found from this script's path):
#   tool/private_store.sh init <private-remote-url> [--collector]   set up (or join) the store on this machine;
#                                                                     --collector: this machine runs the collection
#                                                                     (add --take-over only if the old collector
#                                                                     machine is gone for good)
#   tool/private_store.sh status                                      what is stored, and whether this is the collector
#   tool/private_store.sh pull                                        bring this machine up to date
#   tool/private_store.sh save [message]                              commit and push everything in the store
#   tool/private_store.sh weekly <town> [collector options]           pull, run the price collector, save (cron)
#
# Every push first checks that the remote is private (gh repo view; a local folder or file:// remote counts as
# private only if it is a bare repository without remotes of its own) and never the public nouri repository; it
# checks every URL git would push to, and refuses a remote.origin.pushurl, receivepack or vcs, or an
# insteadOf/pushInsteadOf rule that rewrites the remote. A remote URL with a user name, password or token in it is
# refused and never printed.
# Environment: NOURI_HOME (default ~/.nouri).
set -euo pipefail

home="${NOURI_HOME:-$HOME/.nouri}"
store="$home/private"
gitdir="$home/private.git"
idfile="$home/collector-id"
marker="nouri-private-store.json"
repo="$(cd "$(dirname "$0")/.." && pwd)"

die() { echo "private_store: $*" >&2; exit 1; }
g() { git --git-dir="$gitdir" --work-tree="$store" "$@"; }

# The URL with any user name or password removed, for messages: a token in a URL is never printed (review finding 9).
# Everything up to the last @ before the path goes (a password may hold an @ itself); an scp-like user@host: too.
mask() { printf '%s' "$1" | sed -E 's#^([A-Za-z][A-Za-z0-9+.-]*://)[^/]*@#\1***@#; t; s#^[^/]*@#***@#'; }

# Fails if the URL carries user information (https://user:password@ or https://token@): the store never takes a
# credential in a URL, never prints it and never writes it to the marker (review finding 9). ssh://git@ and
# git@github.com: name the ssh user, not a secret, and are accepted.
check_no_userinfo() {
  case "$1" in
    ssh://git@*) ;;
    [A-Za-z]*://*@*)
      if printf '%s' "$1" | grep -qE '^[A-Za-z][A-Za-z0-9+.-]*://[^/]*@'; then
        die "refusing $(mask "$1"): the remote URL carries a user name, password or token; give it without one (https://github.com/OWNER/REPO.git) and let git log in with gh auth setup-git"
      fi
      ;;
    git@*:*) ;;
    /* | *://*) ;;
    *@*)
      # scp-like user[:password]@host:path with a user other than git (independent review).
      if printf '%s' "$1" | grep -qE '^[^/]*@'; then
        die "refusing $(mask "$1"): the remote URL carries a user name, password or token; give it without one (https://github.com/OWNER/REPO.git) and let git log in with gh auth setup-git"
      fi
      ;;
  esac
}

# Fails unless the remote is private: a local path or file:// URL, or a GitHub repository gh reports as PRIVATE.
check_private() {
  local url slug visibility
  url="$1"
  check_no_userinfo "$url"
  case "$url" in
    file://* | /*) check_local_private "${url#file://}"; return 0 ;;
  esac
  slug="$(printf '%s' "$url" | sed -E 's#^(https://github\.com/|git@github\.com:|ssh://git@github\.com/)##; s#/$##; s#\.git$##')"
  # GitHub names are case-insensitive: Nouri.git is the same public repository.
  case "$(printf '%s' "$slug" | tr '[:upper:]' '[:lower:]')" in
    */nouri) die "refusing $url: that is the public Nouri repository" ;;
    */*) ;;
    *) die "cannot read a GitHub owner/name from $(mask "$url")" ;;
  esac
  command -v gh >/dev/null || die "gh (GitHub CLI) is needed to check that $slug is private"
  visibility="$(gh repo view "$slug" --json visibility -q .visibility)" || die "gh could not read $slug"
  [ "$visibility" = "PRIVATE" ] || die "refusing to push: $slug is $visibility, not PRIVATE"
}

# A local remote (tests, a USB disk) counts as private only if it is a bare repository with no remotes of its own:
# never a clone of Nouri, whose next push could publish the store (reviewer).
check_local_private() {
  local path="$1"
  [ "$(git --git-dir="$path" rev-parse --is-bare-repository 2>/dev/null)" = "true" ] ||
    die "refusing $path: a local remote must be a bare repository (git init --bare), never a working copy"
  [ -z "$(git --git-dir="$path" remote 2>/dev/null)" ] ||
    die "refusing $path: a local remote must have no remotes of its own (it could push the store on)"
}

# Fails unless every URL a push to origin would go to passes check_private (review finding 6). git pushes to
# remote.origin.pushurl when it is set, and rewrites URLs by url.<base>.insteadOf and pushInsteadOf rules (local,
# global or system config), so checking the fetch URL alone let a push go elsewhere. A pushurl, or any such rule that
# applies to the remote, is refused outright; then each push URL git reports is checked.
check_push_urls() {
  local url entry prefix urls key
  [ -z "$(g config --get-all remote.origin.pushurl || true)" ] ||
    die "refusing to push: remote.origin.pushurl is set, so pushes would not go to the checked remote; remove it (git --git-dir=$gitdir config --unset-all remote.origin.pushurl)"
  # receivepack runs a command of the config's choosing in place of git receive-pack, which can write to any
  # repository; vcs hands the push to a remote helper (independent review: a receivepack pushed the store to a
  # mirror of the public repository, exit 0).
  for key in receivepack vcs; do
    [ -z "$(g config --get-all "remote.origin.$key" || true)" ] ||
      die "refusing to push: remote.origin.$key is set, so the push would not be made by git to the checked remote; remove it (git config --show-origin --get-all remote.origin.$key)"
  done
  urls="$(g config --get-all remote.origin.url || true)"
  [ -n "$urls" ] || die "this store has no remote; run tool/private_store.sh init first"
  while IFS= read -r url; do
    # -z: key, newline, value, NUL; a base URL with a space in it is read whole (independent review).
    while IFS= read -r -d '' entry; do
      case "$entry" in
        *$'\n'*) prefix="${entry#*$'\n'}" ;;
        *) continue ;; # no value: git refuses such a rule itself
      esac
      case "$url" in
        "$prefix"*)
          die "refusing to push: a git config rule (url.<base>.insteadOf or pushInsteadOf, for $(mask "$prefix")) rewrites $(mask "$url"), so pushes would not go to the checked remote; remove the rule (git config --show-origin --get-regexp insteadof) or give the remote URL it rewrites to"
          ;;
      esac
    done < <(g config -z --get-regexp '^url\..*\.(push)?insteadof$' || true)
  done <<<"$urls"
  while IFS= read -r url; do
    check_private "$url"
  done < <(g remote get-url --push --all origin)
}

write_marker() { # remote collectorId
  printf '{\n  "format": "nouri-private-store/1",\n  "remote": "%s",\n  "collectorId": %s,\n  "note": "%s"\n}\n' \
    "$1" "$2" "Private store of Nouri. Never make this repository public. docs/data/private-store.md" \
    >"$store/$marker"
}

marker_field() { # name
  sed -nE "s/^  \"$1\": \"?([^\",]*)\"?,?$/\1/p" "$store/$marker" | head -n 1
}

cmd_init() {
  local url="${1:-}" collector="${2:-}" takeover="${3:-}"
  [ -n "$url" ] || die "usage: init <private-remote-url> [--collector [--take-over]]"
  [ -z "$collector" ] || [ "$collector" = "--collector" ] || die "unknown option $collector"
  [ -z "$takeover" ] || { [ "$collector" = "--collector" ] && [ "$takeover" = "--take-over" ]; } ||
    die "unknown option $takeover"
  check_private "$url"
  mkdir -p "$store"
  [ ! -e "$store/.git" ] || die "$store/.git exists: the store folder must not be a git working tree"
  if [ ! -d "$gitdir" ]; then
    git init -q --bare "$gitdir"
    git --git-dir="$gitdir" config core.bare false
    git --git-dir="$gitdir" config core.worktree "$store"
    g remote add origin "$url"
  fi
  [ "$(g config --get remote.origin.url)" = "$url" ] ||
    die "this store is already saved to $(mask "$(g config --get remote.origin.url)")"
  # Before anything is fetched or pushed: where would a push really go?
  check_push_urls
  if g ls-remote --exit-code --heads origin main >/dev/null 2>&1; then
    g fetch -q origin main
    # Files already here that the remote lacks are kept; the remote wins where both have a file.
    g symbolic-ref HEAD refs/heads/main
    g reset -q origin/main
    g checkout -q -- .
  else
    g symbolic-ref HEAD refs/heads/main
  fi
  if [ ! -f "$store/.gitignore" ]; then
    printf '# Dry runs are made-up data; never saved.\nprices/dry-run/\n' >"$store/.gitignore"
  fi
  # The guard state of the one live run so far (2026-12-17, from a development container whose store was lost):
  # recorded so the weekly guard counts it (review finding 3).
  if [ ! -f "$store/prices/log/last-run.json" ]; then
    mkdir -p "$store/prices/log"
    printf '{"date":"2026-12-17","outcome":"live run from a development container; its store was lost","detail":"docs/data/private-store.md"}' \
      >"$store/prices/log/last-run.json"
  fi
  local id
  id="$( [ -f "$store/$marker" ] && marker_field collectorId || true)"
  if [ "$collector" = "--collector" ]; then
    # One collector machine: never take the role silently from another one (a session must never become the
    # collector). --take-over only when the old collector machine is gone for good.
    if [ -n "$id" ] && [ "$id" != "null" ] && { [ ! -s "$idfile" ] || [ "$(cat "$idfile")" != "$id" ]; } &&
      [ "$takeover" != "--take-over" ]; then
      die "this store already has another collector machine; only one may collect. If that machine is gone for good, run init again with --collector --take-over (docs/data/private-store.md)"
    fi
    if [ ! -s "$idfile" ]; then
      od -An -N16 -tx1 /dev/urandom | tr -d ' \n' >"$idfile"
      chmod 600 "$idfile"
    fi
    id="$(cat "$idfile")"
  fi
  if [ -n "$id" ] && [ "$id" != "null" ]; then
    write_marker "$url" "\"$id\""
  else
    write_marker "$url" "null"
  fi
  cmd_save "store set up on this machine${collector:+ (collector)}"
  cmd_status
}

need_store() {
  [ -d "$gitdir" ] && [ -f "$store/$marker" ] || die "no private store here: run tool/private_store.sh init first"
}

cmd_status() {
  need_store
  echo "store:     $store"
  echo "saved to:  $(mask "$(g config --get remote.origin.url)")"
  local id
  id="$(marker_field collectorId)"
  if [ -n "$id" ] && [ "$id" != "null" ] && [ -f "$idfile" ] && [ "$(cat "$idfile")" = "$id" ]; then
    echo "collector: this machine"
  else
    echo "collector: not this machine (live price runs are refused here)"
  fi
  echo "last run:  $(cat "$store/prices/log/last-run.json" 2>/dev/null || echo none)"
  echo "files:     $(g ls-files | wc -l | tr -d ' ') saved, $(g status --porcelain | wc -l | tr -d ' ') changed"
}

cmd_pull() {
  need_store
  local url
  while IFS= read -r url; do check_no_userinfo "$url"; done < <(g config --get-all remote.origin.url || true)
  g fetch -q origin main
  g merge -q --ff-only origin/main || die "the store has local commits the remote lacks; save, then pull"
}

cmd_save() {
  need_store
  check_push_urls
  g add -A
  if ! g diff --cached --quiet; then
    g -c user.name="Nouri private store" -c user.email="private-store@localhost" -c commit.gpgsign=false commit -q -m "${1:-save}"
  fi
  g push -q -u origin main
}

cmd_weekly() {
  local town="${1:-}"
  [ -n "$town" ] || die "usage: weekly <town> [collector options]"
  shift
  need_store
  # Never run on stale guard state: if the pull fails, nothing is sent.
  cmd_pull
  local code=0
  (cd "$repo/packages/engine" &&
    dart run tool/prices/collect.dart --uat "$town" --prices-dir "$store/prices" --collector-id "$idfile" "$@") ||
    code=$?
  # Saved whatever the outcome: the guard state changes with any answered request.
  cmd_save "weekly run $(date +%F): exit $code"
  return "$code"
}

case "${1:-}" in
  init) shift; cmd_init "$@" ;;
  status) cmd_status ;;
  pull) cmd_pull ;;
  save) shift; cmd_save "${1:-save}" ;;
  weekly) shift; cmd_weekly "$@" ;;
  *) sed -n '2,24p' "$0"; exit 2 ;;
esac
