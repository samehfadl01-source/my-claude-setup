#!/bin/bash
# Sets the studio up on one computer or in a cloud session. A computer whose Claude account already has the plugins
# does not need it.
#   1. the plugins listed in .claude-plugin/marketplace.json
#   2. room in ~/.claude/settings.json for every skill's full description
#   3. OpenMontage, beside this folder (--skills-only leaves it out)
# Run it again to update. Old copies move to ~/.claude/backups/my-claude-setup/.
# A step that fails prints a warning, and the rest still runs.
set -uo pipefail

SKIP_TOOLS="${SKIP_TOOLS:-0}"
for arg in "$@"; do
  case "$arg" in
    --skills-only) SKIP_TOOLS=1 ;;
    -h|--help)
      echo "Usage: bash install.sh [--skills-only]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

NAME=my-claude-setup
GITHUB=samehfadl01-source/$NAME
REPO="$(cd "$(dirname "$0")" && pwd)"
SKILLS="$REPO/plugins/creative-studio/skills"
CONFIG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
BACKUP="$CONFIG/backups/$NAME/$(date +%Y%m%d-%H%M%S)"

warn() { echo "  [warn] $*" >&2; }

put_away() {
  [ -e "$1" ] || return 0
  if ! { mkdir -p "$BACKUP" && mv "$1" "$BACKUP/"; }; then warn "could not move $1"; fi
}

find_claude() {
  command -v claude && return
  # Claude Desktop on a Mac brings its own copy.
  ls -t "$HOME/Library/Application Support/Claude/claude-code"/*/*/claude.app/Contents/MacOS/claude 2>/dev/null | head -1
}

# The skills that used to be copied into ~/.claude/skills. Left there, they would load twice.
old_skills() {
  case "$1" in
    creative-studio) echo art-direction cinema-camera motion-craft openmontage rtl-motion sound-design video-pipeline video-qa ;;
    hyperframes) echo hyperframes hyperframes-cli hyperframes-registry media-use reverse-any-video style-sampling ;;
    *) echo "$1" ;;
  esac
}

echo "==> Plugins"
CLAUDE="$(find_claude)"
if [ "${CLAUDE_CODE_REMOTE:-}" = true ] || [ -e /usr/local/bin/environment-manager ]; then
  # A cloud session loads the account's plugins. Copies installed here would hide those, and stay behind their updates.
  echo "  they come from your Claude account. To add them: claude.ai > Plugins > Add > Add marketplace > $GITHUB"
elif [ -z "$CLAUDE" ]; then
  warn "Claude Code was not found. In Claude, open Plugins > Add > Add marketplace and enter $GITHUB"
else
  if grep -q "\"name\": \"$NAME\"" <<<"$("$CLAUDE" plugin marketplace list --json 2>/dev/null)"; then
    "$CLAUDE" plugin marketplace update "$NAME" || warn "the plugin list was not updated"
  else
    # From GitHub, so updates keep coming; from this folder when GitHub cannot be reached.
    "$CLAUDE" plugin marketplace add "https://github.com/$GITHUB.git" ||
      "$CLAUDE" plugin marketplace add "$REPO" || warn "the plugin list was not added"
  fi
  installed="$("$CLAUDE" plugin list --json 2>/dev/null | sed -n 's/.*"id": "\([^"]*\)".*/\1/p')"
  for plugin in creative-studio hyperframes remotion motion-design creative-director video-scripting logo-design; do
    other="$(grep "^$plugin@" <<<"$installed" | grep -vE "@($NAME|synced|inline)\$")"
    if [ -n "$other" ]; then
      echo "  kept $other, which is already installed"
      continue
    fi
    action=install
    if grep -qx "$plugin@$NAME" <<<"$installed"; then action=update; fi
    if "$CLAUDE" plugin "$action" "$plugin@$NAME"; then
      for skill in $(old_skills "$plugin"); do put_away "$CONFIG/skills/$skill"; done
    else
      warn "$plugin: $action failed"
    fi
  done
fi

# Files that older versions of this script wrote. The studio's rules are the studio skill now.
for old in scripts/mix_audio.sh scripts/video_qa.sh scripts/export_social.sh \
  templates/shot-sheet-template.md templates/hyperframes-rtl-starter rules/creative-studio.md; do
  put_away "$CONFIG/$old"
done
if [ "$(head -1 "$CONFIG/CLAUDE.md" 2>/dev/null)" = "# Creative Video Production Studio" ]; then
  put_away "$CONFIG/CLAUDE.md"
fi
rmdir "$CONFIG/scripts" "$CONFIG/templates" "$CONFIG/rules" 2>/dev/null

echo "==> Settings"
# Claude picks a skill by its description. When many are installed, Claude Code shortens most of the descriptions
# to fit 1% of the context. 3% holds all of them. A value that is already there stays.
mkdir -p "$CONFIG"
PYTHON=python3
python3 -c '' 2>/dev/null || PYTHON=python # Windows
"$PYTHON" -I - "$CONFIG/settings.json" <<'PY' || warn "skillListingBudgetFraction was not set"
import json, os, sys

path, key = sys.argv[1], "skillListingBudgetFraction"
settings = {}
if os.path.exists(path):
    with open(path, encoding="utf-8") as file:
        settings = json.load(file)
if key not in settings:
    settings[key] = 0.03
    text = json.dumps(settings, indent=2, ensure_ascii=False) + "\n"
    with open(path, "w", encoding="utf-8") as file:
        file.write(text)
print(f"  {key}: {settings[key]}")
PY

if [ "$SKIP_TOOLS" != 1 ]; then
  echo "==> OpenMontage"
  (cd "$(dirname "$REPO")" && bash "$SKILLS/openmontage/scripts/setup_openmontage.sh") ||
    warn "OpenMontage was not set up"
fi

if [ -d "$BACKUP" ]; then echo "==> Old copies are in $BACKUP"; fi
echo "==> Done. Restart Claude Code, or quit and reopen the app, to load the changes."
