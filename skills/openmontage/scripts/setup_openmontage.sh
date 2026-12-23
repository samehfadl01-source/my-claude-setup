#!/bin/bash
# Installs or updates OpenMontage in $OPENMONTAGE_DIR, or in ./OpenMontage.
#   --where   only print the OpenMontage folder this machine already has
set -euo pipefail

is_openmontage() { [ -f "$1/AGENT_GUIDE.md" ] && [ -d "$1/remotion-composer" ]; }

find_openmontage() {
  local dir
  if [ -n "${OPENMONTAGE_DIR:-}" ] && is_openmontage "$OPENMONTAGE_DIR"; then
    echo "$OPENMONTAGE_DIR"
    return
  fi
  dir="$PWD" # here, then beside every folder above
  while :; do
    if is_openmontage "$dir"; then echo "$dir"; return; fi
    if is_openmontage "$dir/OpenMontage"; then echo "$dir/OpenMontage"; return; fi
    [ "$dir" != / ] || break
    dir="$(dirname "$dir")"
  done
  for dir in "$PWD"/*/OpenMontage "$HOME/OpenMontage"; do
    if is_openmontage "$dir"; then echo "$dir"; return; fi
  done
}

case "${1:-}" in
  --where) find_openmontage; exit 0 ;;
  '') ;;
  *) sed -n '2,3s/^# *//p' "$0"; [ "$1" = -h ] || [ "$1" = --help ]; exit ;;
esac

DIR="${OPENMONTAGE_DIR:-$PWD/OpenMontage}"
if [ ! -e "$DIR" ]; then
  git clone --depth 1 https://github.com/OpenMontageInc/OpenMontage.git "$DIR"
elif [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only || echo "  [warn] could not update $DIR; continuing with the version there" >&2
else
  echo "Error: $DIR is not a git checkout (a downloaded ZIP?), so it cannot be updated. Rename it, then run this again." >&2
  exit 1
fi

cd "$DIR"
make setup
if [ -x .venv/bin/python ]; then
  .venv/bin/python -m pip install -q --upgrade faster-whisper scenedetect yt-dlp youtube-transcript-api ||
    echo "  [warn] some optional Python tools did not install" >&2
fi
# npm rewrites this file; put it back so the next update is not blocked.
git checkout -- remotion-composer/package-lock.json 2>/dev/null || true
