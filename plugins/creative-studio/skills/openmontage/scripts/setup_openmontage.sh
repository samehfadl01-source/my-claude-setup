#!/bin/bash
# Updates the OpenMontage this machine already has, or installs it in ./OpenMontage. $OPENMONTAGE_DIR overrides both.
#   --where   only print the OpenMontage folder this machine already has
set -euo pipefail

is_openmontage() { [ -f "$1/AGENT_GUIDE.md" ] && [ -d "$1/remotion-composer" ]; }

find_openmontage() {
  local dir found
  if [ -n "${OPENMONTAGE_DIR:-}" ] && is_openmontage "$OPENMONTAGE_DIR"; then
    echo "$OPENMONTAGE_DIR"
    return
  fi
  dir="$PWD" # here, then in every folder above, directly or one folder down
  while :; do
    if is_openmontage "$dir"; then echo "$dir"; return; fi
    if is_openmontage "$dir/OpenMontage"; then echo "$dir/OpenMontage"; return; fi
    case "$HOME/" in
      "${dir%/}"/*) ;; # one down from the home folder is Documents and Downloads, where a Mac asks for permission
      *)
        for found in "$dir"/*/OpenMontage; do
          if is_openmontage "$found"; then echo "$found"; return; fi
        done
        ;;
    esac
    [ "$dir" != / ] || break
    dir="$(dirname "$dir")"
  done
  for dir in "$PWD"/*/OpenMontage "$HOME/OpenMontage"; do
    if is_openmontage "$dir"; then echo "$dir"; return; fi
  done
}

case "${1:-}" in
  --where)
    dir="$(find_openmontage)"
    # pwd -W exists only in Git Bash: C:/… is a path every Windows program can open, /c/… is not.
    if [ -n "$dir" ]; then (cd "$dir" && { pwd -W 2>/dev/null || pwd; }); fi
    exit 0
    ;;
  '') ;;
  *) sed -n '2,3s/^# *//p' "$0"; [ "$1" = -h ] || [ "$1" = --help ]; exit ;;
esac

DIR="${OPENMONTAGE_DIR:-$(find_openmontage)}"
DIR="${DIR:-$PWD/OpenMontage}"
if [ ! -e "$DIR" ]; then
  git clone --depth 1 https://github.com/OpenMontageInc/OpenMontage.git "$DIR"
elif [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only || echo "  [warn] could not update $DIR; continuing with the version there" >&2
else
  echo "Error: $DIR is not a git checkout (a downloaded ZIP?), so it cannot be updated. Rename it, then run this again." >&2
  exit 1
fi

cd "$DIR"

PY=.venv/bin/python
case "$(uname -s)" in MINGW* | MSYS*) PY=.venv/Scripts/python.exe ;; esac

# Git Bash has no make, so on Windows these are the steps that OpenMontage's README gives.
setup_on_windows() {
  local python
  for python in "py -3.12" "py -3.13" "py -3.11" "py -3.10" python; do # faster-whisper does not install on 3.14
    [ ! -x "$PY" ] || break
    # shellcheck disable=SC2086
    if $python -c 'import sys; sys.exit(not (3, 10) <= sys.version_info[:2] <= (3, 13))' 2>/dev/null; then $python -m venv .venv; fi
  done
  if [ ! -x "$PY" ]; then
    echo "Error: Python 3.12 is missing. Run: winget install -e --id Python.Python.3.12, then open Claude again." >&2
    exit 1
  fi
  "$PY" -m pip install -q --upgrade pip
  "$PY" -m pip install -q -r requirements.txt
  (cd remotion-composer && { npm install || npx --yes npm install; })
  "$PY" -m pip install -q piper-tts || echo "  [warn] piper-tts did not install" >&2
  [ -f .env ] || cp .env.example .env
}

# On an Intel Mac pip has to compile the newest version of a package or two. Without Rust that fails, so there it
# takes the newest ready-made version instead.
command -v cargo >/dev/null || export PIP_PREFER_BINARY=1

if [ "$PY" = .venv/Scripts/python.exe ]; then
  setup_on_windows
# faster-whisper (word timing) does not install on the newest Python versions. When that is all this machine
# has, lend uv to OpenMontage's own setup: it then gives OpenMontage a Python 3.12, kept inside its folder.
elif [ ! -x "$PY" ] && ! command -v uv >/dev/null && ! command -v python3.10 >/dev/null &&
  python3 -c 'import sys; sys.exit(sys.version_info < (3, 14))'; then
  echo "==> $(python3 --version) is too new for faster-whisper, so OpenMontage gets its own Python 3.12"
  LENT="$(mktemp -d)"
  trap 'rm -rf "$LENT"' EXIT
  python3 -m venv "$LENT/venv"
  "$LENT/venv/bin/python" -m pip install -q uv
  mkdir "$LENT/bin"
  ln -s "$LENT/venv/bin/uv" "$LENT/bin/uv"
  PATH="$LENT/bin:$PATH" UV_PYTHON_INSTALL_DIR="$PWD/.runtime/python" make setup PYTHON_VERSION=3.12
else
  make setup
fi

if [ -x "$PY" ]; then
  # All at once is quicker. If one of them fails, the others still get installed.
  # av 19 breaks faster-whisper 1.2.1, the newest release so far, so it stays below that.
  extras="faster-whisper av<19 scenedetect yt-dlp youtube-transcript-api"
  # shellcheck disable=SC2086
  "$PY" -m pip install -q --upgrade $extras || for tool in $extras; do
    "$PY" -m pip install -q --upgrade "$tool" || echo "  [warn] $tool did not install" >&2
  done
fi

# Homebrew's ffmpeg cannot write captions on a video. When ffmpeg-full is here too, OpenMontage's tools use it.
full=""
for bin in "$(command -v ffmpeg-full || true)" "$HOME/.local/bin/ffmpeg-full" /{opt/homebrew,usr/local}/opt/ffmpeg-full/bin/ffmpeg; do
  if [ -z "$full" ] && [ -x "$bin" ]; then full="$bin"; fi
done
if [ -x .venv/bin/python ] && [ -n "$full" ]; then
  ln -sf "$full" .venv/bin/ffmpeg
  echo 'import os, sys; os.environ["PATH"] = os.path.dirname(sys.executable) + os.pathsep + os.environ.get("PATH", "")' \
    >"$(.venv/bin/python -c 'import site; print(site.getsitepackages()[0])')/openmontage_ffmpeg.pth"
fi

# npm rewrites this file; put it back so the next update is not blocked.
git checkout -- remotion-composer/package-lock.json 2>/dev/null || true
