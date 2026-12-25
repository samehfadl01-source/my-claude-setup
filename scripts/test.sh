#!/bin/bash
# Proves that the studio's scripts work on this computer: makes short test media, runs every script on it
# and checks the results. Needs FFmpeg, Git, Python and the internet. The same on macOS, Linux and Windows (Git Bash).
# It installs nothing.
#
# Usage: bash scripts/test.sh
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS="$REPO/plugins/creative-studio/skills"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/فيلم تجريبي 1" # a space and Arabic letters, like a real project folder
cd "$WORK/فيلم تجريبي 1"

FAILED=0
# expect <what> <exit code> <pattern> <command...>: the command ends with that code and prints the pattern.
expect() {
  local what="$1" want="$2" pattern="$3" out code=0
  shift 3
  out="$("$@" 2>&1)" || code=$?
  if [ "$code" = "$want" ] && grep -qE -- "$pattern" <<<"$out"; then
    echo "ok    $what"
  else
    FAILED=$((FAILED + 1))
    echo "FAIL  $what: exit $code, expected $want and /$pattern/"
    printf '%s\n' "$out" | sed 's/^/      | /'
  fi
}
ff() { ffmpeg -y -v error -nostdin "$@"; }
size() { ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$1"; }
# The middle of the picture in red, green and blue, as a player sees it that takes every video for BT.709.
color() { ff -i "$1" -frames:v 1 -vf "crop=2:2,scale=in_color_matrix=bt709:in_range=tv,format=rgb24" -f rawvideo - | od -An -tu1 | awk 'NR == 1 { print $1, $2, $3 }'; }

ffmpeg -version | head -1

# --- Test media: a "voice" that speaks and pauses, a short piece of "music", and a vertical picture ---
ff -f lavfi -i "sine=f=220:r=24000:d=6" -af "volume='if(lt(mod(t,2),1.4),0.6,0)':eval=frame" -ac 1 voice.wav
ff -f lavfi -i "sine=f=440:r=44100:d=3" -ac 2 music.mp3
ff -f lavfi -i "testsrc2=s=1080x1920:r=30:d=4" -vf "setparams=colorspace=bt709:range=tv" -c:v libx264 -preset ultrafast -pix_fmt yuv420p picture.mp4

# --- sound-design ---
MIX="$SKILLS/sound-design/scripts/mix_audio.sh"
LEVEL=': -1(3\.[89]|4\.[012]) LUFS \(target -14\), true peak -[0-9.]+ dBTP'
expect "mix: voice and looped music, 8 s" 0 "$LEVEL, 8\.000 s" bash "$MIX" --vo voice.wav --music music.mp3 --duration 8 --out long.wav
expect "mix: cut to the picture's 4 s" 0 "$LEVEL, 4\.000 s" bash "$MIX" --vo voice.wav --music music.mp3 --duration 4 --out master.wav
expect "mix: voice alone, .m4a" 0 "$LEVEL, 6\.0" bash "$MIX" --vo voice.wav --out voice.m4a
expect "mix: TV level, .mp3" 0 ': -2[23]\.[0-9] LUFS \(target -23\)' bash "$MIX" --vo voice.wav --out tv.mp3 --lufs -23
expect "mix: a missing file is reported" 1 'voiceover not found: none.wav' bash "$MIX" --vo none.wav --out x.wav

# --- video-qa ---
QA="$SKILLS/video-qa/scripts/video_qa.sh" EXPORT="$SKILLS/video-qa/scripts/export_social.sh"
ff -i picture.mp4 -i master.wav -c:v copy -c:a aac -b:a 192k -movflags +faststart render.mp4
expect "check: a good render passes" 0 '^== 0 failed, 0 to check' bash "$QA" render.mp4
expect "check: its contact sheet is 3x3" 0 '^1096x1936' size render_qa_sheet.png
ff -i picture.mp4 -f lavfi -i "anullsrc=r=44100:cl=mono" -shortest -pix_fmt yuv444p -c:v libx264 -preset ultrafast bad.mp4
expect "check: a bad render fails" 1 'FAIL  the audio track is silent' bash "$QA" bad.mp4 bad.png --no-guides
for preset in reels:1080x1920 feed:1080x1350 square:1080x1080 preview:720x1280 youtube:1080x1920; do
  expect "export: ${preset%:*}" 0 "\(${preset%:*}\): ${preset#*:}, [0-9.]+ MB" bash "$EXPORT" --in render.mp4 --out "out/${preset%:*}.mp4" --preset "${preset%:*}"
done
expect "export: fill a square, at -16 LUFS" 0 'square\): 1080x1080' bash "$EXPORT" --in render.mp4 --out crop.mp4 --preset square --fit crop --lufs -16
expect "check: the export passes at its own level" 0 '^== 0 failed' bash "$QA" crop.mp4 --lufs -16

# A brand orange (255 90 31), written as Remotion 4 writes it: BT.601 in full range.
ff -f lavfi -i "color=0xFF5A1F:s=1080x1920:r=30:d=1,format=rgb24" -vf "scale=out_color_matrix=bt601:out_range=pc,format=yuvj420p" \
  -colorspace bt470bg -color_range pc -c:v libx264 -preset ultrafast remotion.mp4
# With PNG frames it writes BT.601 too, and no label.
ff -f lavfi -i "color=0xFF5A1F:s=1080x1920:r=30:d=1,format=rgb24" -vf "scale=out_color_matrix=bt601:out_range=tv,format=yuv420p,setparams=colorspace=unknown:range=unknown" \
  -metadata comment="Made with Remotion 4.0.551" -c:v libx264 -preset ultrafast remotion-png.mp4
for video in remotion remotion-png; do
  expect "check: the color of $video.mp4 is pointed out" 0 'WARN  color is not labelled BT\.709' bash "$QA" "$video.mp4"
  expect "export: $video.mp4" 0 'reels\): 1080x1920' bash "$EXPORT" --in "$video.mp4" --out "$video-reels.mp4" --preset reels
  expect "export: the brand color stays the same" 0 '^25[0-5] (8[5-9]|9[0-5]) (2[6-9]|3[0-6])$' color "$video-reels.mp4"
  expect "check: the exported color passes" 0 'PASS  color is labelled BT\.709' bash "$QA" "$video-reels.mp4"
done

# --- video-pipeline: its commands for a proxy and for joining clips, taken from the skill itself ---
recipe() { bash -c "$(grep -oE "$1[^\`]+" "$SKILLS/video-pipeline/SKILL.md" | head -1 | sed 's/^ffmpeg/ffmpeg -y -v error -nostdin/')"; }
ff -f lavfi -i "testsrc2=s=640x360:r=25:d=1" -c:v prores_ks -pix_fmt yuv422p10le in.mov
recipe 'ffmpeg -i in\.mov'
expect "proxy: players can open the proxy of a ProRes file" 0 '^yuv420p([^0-9]|$)' ffprobe -v error -show_entries stream=pix_fmt -of csv=p=0 proxy.mp4
# Ten clips of 45 frames. Each beeps half a second after its first frame.
ff -f lavfi -i "color=s=320x180:r=30:d=1.5" -f lavfi -i "aevalsrc='if(between(t,0.5,1),0.5*sin(6283*t),0)':s=48000:d=1.5" -ac 2 -c:v libx264 -c:a aac clip.mp4
for i in 1 2 3 4 5 6 7 8 9 10; do echo "file 'clip.mp4'"; done > list.txt
recipe 'ffmpeg -f concat'
ff -i out.mp4 -vn joined.wav # the sound in one run, as a player hears it
tenth_beep() {
  local frame
  frame="$(ffprobe -v error -select_streams v -show_entries packet=pts_time -of csv=p=0 out.mp4 | LC_ALL=C sort -n | sed -n 406p)"
  ffmpeg -nostdin -i joined.wav -af silencedetect=n=-30dB:d=0.1 -f null - 2>&1 |
    awk -v frame="$frame" '/silence_end/ && ++n == 10 { sub(/.*silence_end: */, ""); printf "%.0f ms late\n", ($1 - frame - 0.5) * 1000 }'
}
expect "concat: the sound stays on the picture after nine joins" 0 '^-?[0-9] ms late$' tenth_beep

# --- rtl-motion: the command that keeps mixed Arabic lines in order, taken from the skill itself ---
printf '1\r\n00:00:00,000 --> 00:00:02,000\r\nمع HyperFrames\r\nplain\r\n' > captions.srt
FIX="$(grep -m 1 '^perl ' "$SKILLS/rtl-motion/SKILL.md")"
bash -c "$FIX" && bash -c "$FIX" # twice: the second run must change nothing
expect "captions: Arabic lines are marked once" 0 '^1$' grep -c "$(printf '^\342\200\253مع HyperFrames\342\200\254')" captions.srt

# --- openmontage ---
mkdir -p OpenMontage/remotion-composer elsewhere/deep && touch OpenMontage/AGENT_GUIDE.md
expect "OpenMontage: found from a folder below it" 0 '/OpenMontage$' env -u OPENMONTAGE_DIR bash -c "cd elsewhere/deep && bash '$SKILLS/openmontage/scripts/setup_openmontage.sh' --where"

# --- install.sh, on a configuration of its own. Called as in a cloud session, it leaves the plugins alone. ---
export CLAUDE_CODE_REMOTE=true CLAUDE_CONFIG_DIR="$PWD/new computer/.claude"
expect "install: writes the settings on a new computer" 0 'skillListingBudgetFraction: 0\.03' bash "$REPO/install.sh" --skills-only
printf '{ "model": "opus", "skillListingBudgetFraction": 0.05 }\n' > "$CLAUDE_CONFIG_DIR/settings.json"
mkdir "$CLAUDE_CONFIG_DIR/rules" && echo old > "$CLAUDE_CONFIG_DIR/rules/creative-studio.md"
expect "install: keeps a value that is already there" 0 'skillListingBudgetFraction: 0\.05' bash "$REPO/install.sh" --skills-only
expect "install: old rules are in the backups" 0 'creative-studio\.md' find "$CLAUDE_CONFIG_DIR/backups" -type f

# --- save_tools.py, on the smallest plugin that comes from its maker's repository ---
PYTHON=python3
python3 -c '' 2>/dev/null || PYTHON=python # Windows
save() { "$PYTHON" "$REPO/scripts/save_tools.py" "مكتبة/08 Tools" "$@"; }
expect "copies: a plugin is saved from its source" 0 '^saved +motion-design, 20[0-9-]+, ' save motion-design
expect "copies: nothing new, so nothing is downloaded" 0 '^same +motion-design' save motion-design
expect "copies: the zip opens and holds the skill" 0 '^motion-design/.*SKILL\.md' "$PYTHON" -m zipfile -l "مكتبة/08 Tools/motion-design.zip"
expect "copies: a name that is not in the list is reported" 1 'Not in the list: nothing' save nothing

echo
if [ "$FAILED" = 0 ]; then echo "All good."; else echo "$FAILED failed."; exit 1; fi
