#!/usr/bin/env bash
#
# Declaration-only diff of the Hammerspoon 2 JS API between two commits.
#
#   api-diff.sh BASE [NEW]      # NEW defaults to HEAD of the Hammerspoon2 checkout
#
# The API is docs/hammerspoon.d.ts, which upstream generates from the /// doc comments at build time and
# doesn't commit. Each commit's file is generated once in a throwaway worktree (well under a second) and
# cached as $CACHE/<sha8>.d.ts, so the next review's BASE is already there. Doc comments and blank lines
# are stripped before diffing: the generator's formatting changes between versions and would otherwise
# swamp the real signature changes. Undocumented behaviour changes don't show up here; read the source.

set -euo pipefail

REPO="${HS2_REPO:-$HOME/code/Hammerspoon2}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/hs2-review"

[[ $# -ge 1 && $# -le 2 ]] || { echo "usage: ${0##*/} BASE [NEW]" >&2; exit 2; }
mkdir -p "$CACHE"

# Runs in a $(…) subshell, which doesn't inherit EXIT traps, so it sets its own to drop the worktree
# (`wt` is deliberately not local: the trap fires after the function has returned). Bash also clears -e
# in command substitutions outside POSIX mode, hence the local `set -e`.
snapshot() {
    set -e
    local sha out
    sha=$(git -C "$REPO" rev-parse --short=8 "$1^{commit}")
    out="$CACHE/$sha.d.ts"
    if [[ ! -s $out ]]; then
        wt="$(mktemp -d)/wt"
        trap 'git -C "$REPO" worktree remove --force "$wt" >/dev/null 2>&1 || true' EXIT
        git -C "$REPO" worktree add -q --detach "$wt" "$sha"
        ln -s "$REPO/node_modules" "$wt/node_modules"
        (cd "$wt" && node scripts/extract-docs.js >/dev/null && node scripts/generate-typescript.js >/dev/null)
        cp "$wt/docs/hammerspoon.d.ts" "$out.tmp"
        mv "$out.tmp" "$out"
    fi
    printf '%s\n' "$out"
}

declarations() { perl -0pe 's{/\*\*.*?\*/}{}gs' "$1" | sed '/^[[:space:]]*$/d'; }

base=$(snapshot "$1")
new=$(snapshot "${2:-HEAD}")
rc=0
diff -U3 --label "$(basename "$base" .d.ts)" --label "$(basename "$new" .d.ts)" \
    <(declarations "$base") <(declarations "$new") || rc=$?
case $rc in
    0) echo "No API declaration changes." ;;
    1) ;;
    *) exit "$rc" ;;
esac
