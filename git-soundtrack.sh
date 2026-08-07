#!/usr/bin/env bash
# git-soundtrack — Contribution Run by Neon Husky
#
# Every track on the album is named for a git operation. This wraps git so the
# matching track plays while you work. You run `git rebase`, you get
# "Smooth Rebase".
#
#   source git-soundtrack.sh
#
# Toggle:  soundtrack on | off | status | list
#
# Album: https://open.spotify.com/album/3HwqFst7XLnHyfkUMG1yPU

# ---------------------------------------------------------------- track table
# name|spotify track id   (verified against the released album)
__gst_track() {
  case "$1" in
    init)     echo "Initial Commit|0SNAyYHePCDBUDeeIMoUOi" ;;
    push)     echo "First Push|2v5BjDU4FhJNxcdCqPJbdd" ;;
    origin)   echo "Push to Origin|4DZPEsQcPisLudO5YE8FSL" ;;
    rebase)   echo "Smooth Rebase|6n02mQHr5pAUXxTZIkUeNJ" ;;
    detached) echo "Detached Head Pursuit|0xGQiN6MyRzMsOHy5XJU2e" ;;
    fetch)    echo "Upstream Drift|0uy6nIS7WtVjJrC1PoBjIv" ;;
    night)    echo "Nightly Build Sprint|7pI5XvtzKzvAp31XvhBitJ" ;;
    merge)    echo "Merging to Main Branch|0Pvc1KLsna4G93Esl7SsWP" ;;
    commit)   echo "Clean Commit Highway|4DVGRz5n6lfBn3emAUmKhr" ;;
    stage)    echo "Staging Area Sunset|5j6dXNyk1EJA89z0222qCK" ;;
  esac
}

# ------------------------------------------------------------------- settings
GST_STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/git-soundtrack"
# One track at a time. Nothing retriggers until the current one has had a
# chance to play. This is a soundtrack, not a stream farm — see README.
GST_COOLDOWN="${GST_COOLDOWN:-90}"
GST_ENABLED="${GST_ENABLED:-1}"
# Announce-only by default. Set to 1 (or `soundtrack autoplay on`) to have the
# track actually start playing in Spotify.
GST_AUTOPLAY="${GST_AUTOPLAY:-0}"

mkdir -p "$GST_STATE_DIR" 2>/dev/null

# --------------------------------------------------------------- command → cue
# Reads the git argv and decides which cue, if any, fits.
__gst_cue_for() {
  local sub="$1"; shift
  local args="$*"

  case "$sub" in
    init)
      echo init ;;
    rebase)
      echo rebase ;;
    merge)
      echo merge ;;
    add|stash)
      echo stage ;;
    fetch|pull)
      echo fetch ;;
    push)
      # `git push origin ...` gets its own track.
      case " $args " in
        *" origin "*) echo origin ;;
        *)            echo push ;;
      esac ;;
    checkout|switch)
      # Detached HEAD only — checking out a branch is not a pursuit.
      # `command git` so we don't re-enter our own wrapper.
      if command git symbolic-ref -q HEAD >/dev/null 2>&1; then
        echo ""
      else
        echo detached
      fi ;;
    commit)
      # After midnight it stops being a clean commit highway.
      local h; h=$(date +%-H)
      if [ "$h" -ge 22 ] || [ "$h" -lt 5 ]; then
        echo night
      else
        echo commit
      fi ;;
    *)
      echo "" ;;
  esac
}

# ------------------------------------------------------------------- playback
__gst_play() {
  local cue="$1"
  local entry name id
  entry="$(__gst_track "$cue")"
  [ -z "$entry" ] && return 0
  name="${entry%%|*}"
  id="${entry##*|}"

  # Cooldown: let a track breathe instead of restarting it every command.
  local now last stamp="$GST_STATE_DIR/last"
  now=$(date +%s)
  last=$(cat "$stamp" 2>/dev/null || echo 0)
  if [ $((now - last)) -lt "$GST_COOLDOWN" ]; then
    return 0
  fi
  echo "$now" > "$stamp"

  # Default is announce-only: name the track, link it, let the human decide.
  # Autoplay is opt-in — see "A note on autoplay" in the README.
  if [ "$GST_AUTOPLAY" = "1" ]; then
    printf '\033[38;5;51m♪\033[0m \033[38;5;219m%s\033[0m \033[2m— Neon Husky\033[0m\n' "$name"
    __gst_open "spotify:track:$id"
  else
    printf '\033[38;5;51m♪\033[0m \033[38;5;219m%s\033[0m \033[2m— Neon Husky  https://open.spotify.com/track/%s\033[0m\n' \
      "$name" "$id"
  fi
  return 0
}

# Kept separate so it can be stubbed in tests.
__gst_open() {
  if [ "$(uname -s)" = "Darwin" ]; then
    open "$1" >/dev/null 2>&1 &
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$1" >/dev/null 2>&1 &
  fi
}

# ------------------------------------------------------------------- the wrap
git() {
  local sub="" skip=0
  # Find the subcommand: the first bare word that isn't a global option or the
  # value belonging to one (`git -c user.name=x commit` must resolve to commit).
  for a in "$@"; do
    if [ "$skip" = "1" ]; then skip=0; continue; fi
    case "$a" in
      -c|-C|--git-dir|--work-tree|--namespace|--exec-path|--super-prefix)
        skip=1 ;;
      -*) ;;
      *) sub="$a"; break ;;
    esac
  done

  command git "$@"
  local rc=$?

  # Only score a command that actually worked.
  if [ "$GST_ENABLED" = "1" ] && [ $rc -eq 0 ] && [ -n "$sub" ]; then
    local cue; cue="$(__gst_cue_for "$sub" "$@")"
    [ -n "$cue" ] && __gst_play "$cue"
  fi

  return $rc
}

# --------------------------------------------------------------------- toggle
soundtrack() {
  case "$1" in
    on)  GST_ENABLED=1; echo "soundtrack on" ;;
    off) GST_ENABLED=0; echo "soundtrack off" ;;
    autoplay)
      case "$2" in
        on)  GST_AUTOPLAY=1; echo "autoplay on — tracks will start in Spotify" ;;
        off) GST_AUTOPLAY=0; echo "autoplay off — announce only" ;;
        *)   [ "$GST_AUTOPLAY" = "1" ] && echo "autoplay on" || echo "autoplay off" ;;
      esac ;;
    status)
      if [ "$GST_ENABLED" = "1" ]; then
        [ "$GST_AUTOPLAY" = "1" ] \
          && echo "on, autoplay (cooldown ${GST_COOLDOWN}s)" \
          || echo "on, announce only (cooldown ${GST_COOLDOWN}s)"
      else
        echo "off"
      fi ;;
    list)
      printf '\n  \033[38;5;219mContribution Run\033[0m \033[2m— Neon Husky\033[0m\n\n'
      printf '  %-22s  %s\n' "git init"            "Initial Commit"
      printf '  %-22s  %s\n' "git push"            "First Push"
      printf '  %-22s  %s\n' "git push origin"     "Push to Origin"
      printf '  %-22s  %s\n' "git rebase"          "Smooth Rebase"
      printf '  %-22s  %s\n' "git checkout <sha>"  "Detached Head Pursuit"
      printf '  %-22s  %s\n' "git fetch / pull"    "Upstream Drift"
      printf '  %-22s  %s\n' "git commit (22-05)"  "Nightly Build Sprint"
      printf '  %-22s  %s\n' "git merge"           "Merging to Main Branch"
      printf '  %-22s  %s\n' "git commit"          "Clean Commit Highway"
      printf '  %-22s  %s\n' "git add / stash"     "Staging Area Sunset"
      printf '\n  \033[2mhttps://open.spotify.com/album/3HwqFst7XLnHyfkUMG1yPU\033[0m\n\n' ;;
    *)
      echo "usage: soundtrack {on|off|status|list|autoplay [on|off]}" ;;
  esac
}
