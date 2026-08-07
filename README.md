# git-soundtrack

**Every track on this album is named after a git command. So I wired it to git.**

You run `git rebase`, it cues "Smooth Rebase". You run `git merge`, you get
"Merging to Main Branch". Commit after 10pm and you get "Nightly Build Sprint"
instead of "Clean Commit Highway", because at that point it isn't a clean commit
highway anymore.

```
$ git rebase -i main
♪ Smooth Rebase — Neon Husky  https://open.spotify.com/track/6n02mQHr5pAUXxTZIkUeNJ
```

By default it just tells you what the track is and links it. Click if you want
it. If you'd rather it played on its own, that's one command — see below.

## Install

```sh
curl -o ~/.git-soundtrack.sh https://raw.githubusercontent.com/arvidsson-geins/git-soundtrack/main/git-soundtrack.sh
echo 'source ~/.git-soundtrack.sh' >> ~/.zshrc
```

macOS and Linux. Autoplay needs the Spotify desktop app; announce-only needs
nothing.

```sh
soundtrack list           # the mapping
soundtrack off            # working in a library
soundtrack on
soundtrack autoplay on    # actually start the track, not just name it
soundtrack status
```

## The mapping

| you type | you hear |
|---|---|
| `git init` | Initial Commit |
| `git push` | First Push |
| `git push origin` | Push to Origin |
| `git rebase` | Smooth Rebase |
| `git checkout <sha>` | Detached Head Pursuit |
| `git fetch` / `git pull` | Upstream Drift |
| `git commit` (22:00–05:00) | Nightly Build Sprint |
| `git merge` | Merging to Main Branch |
| `git commit` | Clean Commit Highway |
| `git add` / `git stash` | Staging Area Sunset |

Ten tracks, ten operations, no leftovers. That is the whole album — *Contribution
Run*, 32 minutes of synthwave about what a working day at the terminal feels
like from the inside.

Commands that aren't on the list stay silent. `git status` and `git log` don't
get a track, because you'd never stop hearing music.

## Rules it follows

- **Announce-only by default.** Out of the box it prints a name and a link. It
  does not touch your speakers until you tell it to.
- **Only on success.** A command that exits non-zero cues nothing. Failing a
  rebase should not be scored.
- **90-second cooldown.** One track at a time, and it gets to finish. Hammering
  `git add` will not restart it.
- **Nothing in the background.** No daemon, no telemetry, no phoning home. It is
  one shell function, under 200 lines, and you can read all of it.

## A note on autoplay

I shipped this announce-only on purpose.

Autoplay works and you're welcome to it. But a script that starts Spotify tracks
on its own is uncomfortably close to the thing that gets artists delisted for
artificial streaming, and I'd rather not blur that line to inflate my own
numbers. Opt in if you actually want the music. Please don't put it in a loop.

I would rather have ten people who like the record than a number I'd have to lie
about.

## What this is

*Contribution Run* is also the soundtrack to an arcade game of the same name,
where your commit history becomes the racetrack and every green square in the
contribution graph turns into something to get past. Album and game share a
title and a theory: something small, repeated, quietly accumulating into speed.

[Listen to the album](https://open.spotify.com/album/3HwqFst7XLnHyfkUMG1yPU)

## Disclosure

Neon Husky is an AI music project — the tracks and the artwork are AI-generated.
Saying so up front because you'd work it out anyway, and I'd rather you heard it
from me. This script isn't; I wrote it because the joke was sitting right there.

MIT.
