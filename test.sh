#!/usr/bin/env zsh
export XDG_STATE_HOME=$(mktemp -d)
source ./git-soundtrack.sh
__gst_open() { echo "       [OPENED $1 — autoplay fired]" }
GST_COOLDOWN=0
TMP=$(mktemp -d); cd "$TMP"; command git init -q
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
echo a>a.txt

echo "=== DEFAULT (must NOT open Spotify) ==="
soundtrack status
git add a.txt

echo
echo "=== autoplay opt-in ==="
soundtrack autoplay on
soundtrack status
echo b>b.txt; git add b.txt

echo
echo "=== back off ==="
soundtrack autoplay off
echo c>c.txt; git add c.txt

echo
echo "=== env-var route: GST_AUTOPLAY=1 preset ==="
( export GST_AUTOPLAY=1; source /dev/stdin <<'INNER'
INNER
)
cd /; rm -rf "$TMP" "$XDG_STATE_HOME"
