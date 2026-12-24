#!/bin/bash
# Copies the skills of HeyGen's newest HyperFrames release into plugins/hyperframes, unchanged.
#
# Why a copy and not a link: a claude.ai account finds a plugin's skills through the plugin's own
# folder and plugin.json. HeyGen names them in its marketplace file instead, so when linked, the
# plugin works in Claude Code but reaches the account, and the apps that sync from it, empty.
#
# Usage: bash scripts/update_hyperframes.sh [release tag]
set -euo pipefail

URL=https://github.com/heygen-com/hyperframes.git
PLUGIN="$(cd "$(dirname "$0")/.." && pwd)/plugins/hyperframes"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

die() { echo "Error: $*" >&2; exit 1; }

TAG="${1:-$(git ls-remote --tags --refs "$URL" 'v*' | sed 's#.*/##' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)}"
[ -n "$TAG" ] || die "no release was found at $URL"

git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" --filter=blob:none --sparse "$URL" "$WORK/src"
git -C "$WORK/src" sparse-checkout set skills
SRC="$WORK/src/skills" NEW="$WORK/new"

# community/ holds extras that HeyGen's own plugin leaves out too.
mkdir -p "$NEW/skills"
for dir in "$SRC"/*/; do
  name="$(basename "$dir")"
  if [ "$name" != community ] && [ -f "$dir/SKILL.md" ]; then cp -R "${dir%/}" "$NEW/skills/$name"; fi
done
cp -R "$SRC/.claude-plugin" "$NEW/.claude-plugin"
cp "$WORK/src/LICENSE" "$NEW/LICENSE"
cat > "$NEW/README.md" <<README
# HyperFrames skills

An unchanged copy of the \`skills\` folder of [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) $TAG, by HeyGen, under the Apache 2.0 license in \`LICENSE\`. Its \`community\` folder is left out.

\`\`\`text
/plugin install hyperframes --marketplace samehfadl01-source/my-claude-setup
\`\`\`

Changes made here are lost: \`scripts/update_hyperframes.sh\` replaces this folder with every new release, and says why it is a copy.
README

for skill in hyperframes hyperframes-cli hyperframes-registry media-use; do
  [ -f "$NEW/skills/$skill/SKILL.md" ] || die "$TAG has no $skill skill, so nothing was changed"
done
grep -q "\"version\": \"${TAG#v}\"" "$NEW/.claude-plugin/plugin.json" || die "plugin.json does not match $TAG, so nothing was changed"
[ -z "$(find "$NEW" -type l)" ] || die "$TAG has symbolic links, so nothing was changed"

mkdir -p "$(dirname "$PLUGIN")"
rm -rf "$PLUGIN"
mv "$NEW" "$PLUGIN"
echo "HyperFrames $TAG: $(ls "$PLUGIN/skills" | tr '\n' ' ')"
