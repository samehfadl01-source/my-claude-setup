#!/bin/bash
# Pre-delivery gate for a rendered video: checks the streams, loudness, opening and ending,
# then saves a 3x3 contact sheet with safe-zone guides. Exits 1 when a check fails.
# Runs on bash 3.2 (macOS) and any FFmpeg 4.4+, with no font or libass support needed.
set -euo pipefail
export LC_ALL=C # awk must print 1.5, never 1,5

VIDEO="" SHEET="" LUFS="" GUIDES=1

usage() {
  cat <<'USAGE'
Usage: bash video_qa.sh <video> [contact_sheet.png] [--lufs <target>] [--no-guides]

  --lufs <n>     Expect this loudness within 1 LU (default: anything from -17 to -13 LUFS)
  --no-guides    Leave the safe-zone lines off the contact sheet
USAGE
}
die() { echo "Error: $*" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --lufs) [ "$#" -ge 2 ] || die "--lufs needs a value."; LUFS="$2"; shift 2 ;;
    --no-guides) GUIDES=0; shift ;;
    -*) usage >&2; die "unknown option: $1" ;;
    *) if [ -z "$VIDEO" ]; then VIDEO="$1"; elif [ -z "$SHEET" ]; then SHEET="$1"; else die "unexpected argument: $1"; fi; shift ;;
  esac
done
[ -n "$VIDEO" ] || { usage >&2; exit 1; }
[ -f "$VIDEO" ] || die "video not found: $VIDEO"
for bin in ffmpeg ffprobe; do
  command -v "$bin" >/dev/null 2>&1 || die "$bin is required."
done

BASE="$(basename "$VIDEO")"
# pwd -W exists only in Git Bash: C:/… is a path every Windows program can open, /c/… is not.
[ -n "$SHEET" ] || SHEET="$(cd "$(dirname "$VIDEO")" && { pwd -W 2>/dev/null || pwd; })/${BASE%.*}_qa_sheet.png"
mkdir -p "$(dirname "$SHEET")"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FAILS=0 WARNS=0
pass() { echo "PASS  $*"; }
warn() { echo "WARN  $*"; WARNS=$((WARNS + 1)); }
fail() { echo "FAIL  $*"; FAILS=$((FAILS + 1)); }
is() { awk "BEGIN { exit !($1) }"; }
calc() { awk "BEGIN { printf \"%.3f\", ($1) }"; }
# probe <v:0|a:0> <field>: one stream value, or nothing.
probe() { ffprobe -v error -select_streams "$1" -show_entries "stream=$2" -of default=nw=1:nk=1 "$VIDEO" 2>/dev/null | head -1; }

W="$(probe v:0 width)"
[ -n "$W" ] || die "no video stream in $VIDEO"
H="$(probe v:0 height)"
CODEC="$(probe v:0 codec_name)"
PIX="$(probe v:0 pix_fmt)"
SAR="$(probe v:0 sample_aspect_ratio)"
RATE="$(probe v:0 r_frame_rate)"
AVG="$(probe v:0 avg_frame_rate)"
FPS="$(calc "$RATE")"
DUR="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VIDEO")"
echo "== $BASE: ${W}x${H}, $FPS fps, ${DUR} s, $CODEC $PIX"

# --- Picture ---
case "$DUR" in
  ''|N/A) fail "no duration: this is a raw stream, not a finished file. Remux it: ffmpeg -i in -c copy out.mp4"
    echo "== $FAILS failed"; exit 1 ;;
esac
if [ "$CODEC" = h264 ] && [ "${PIX/yuvj/yuv}" = yuv420p ]; then pass "H.264 yuv420p plays everywhere"
elif [ "$CODEC" = h264 ]; then fail "H.264 in $PIX does not play in QuickTime or on phones: export with export_social.sh"
else warn "$CODEC $PIX is a master, not an upload: export with export_social.sh"; fi
COLOR="$(probe v:0 color_space), $(probe v:0 color_range) range"
case "$COLOR" in
  "bt709, tv range"|"bt709, unknown range") pass "color is labelled BT.709" ;;
  bt2020*) warn "HDR color ($COLOR): many apps show it washed out. Deliver SDR unless the brief asks for HDR" ;;
  *) warn "color is not labelled BT.709 ($COLOR): brand colors shift in some players. Export with export_social.sh, or render Remotion with --color-space=bt709" ;;
esac

case "${W}x${H}" in
  1920x1080|2560x1440|3840x2160) pass "size ${W}x${H} (16:9)" ;;
  1080x1920|1440x2560|2160x3840) pass "size ${W}x${H} (9:16)" ;;
  1080x1350) pass "size ${W}x${H} (4:5)" ;;
  1080x1080) pass "size ${W}x${H} (1:1)" ;;
  *) warn "size ${W}x${H} is not a standard delivery size: check it against the brief" ;;
esac
case "$SAR" in 1:1|N/A|'') ;; *) fail "pixels are not square (SAR $SAR): players will stretch the picture" ;; esac

if is "$AVG > 0 && ($RATE) / ($AVG) > 0.99 && ($RATE) / ($AVG) < 1.01"; then pass "constant frame rate"
else warn "variable frame rate (average $(calc "$AVG") fps): audio can drift in an editor"; fi

case "$BASE" in
  *.mp4|*.MP4|*.mov|*.MOV|*.m4v)
    FIRST="$(ffprobe -v trace "$VIDEO" 2>&1 | awk "/type:'moov'/ { print \"moov\"; exit } /type:'mdat'/ { print \"mdat\"; exit }" || true)"
    if [ "$FIRST" = moov ]; then pass "faststart: plays while it downloads"
    else warn "no faststart: the web player waits for the whole file. Fix: ffmpeg -i in -c copy -movflags +faststart out.mp4"; fi ;;
esac

ERRORS="$(ffmpeg -v error -nostdin -i "$VIDEO" -map 0:v:0 -f null - 2>&1 | head -3 || true)"
if [ -z "$ERRORS" ]; then pass "every frame decodes"; else fail "decoding errors: $ERRORS"; fi

# Luma spread of the first frame: a flat frame is a blank opening and a blank thumbnail.
SPREAD="$(ffmpeg -v error -nostdin -i "$VIDEO" -map 0:v:0 -frames:v 1 -vf "scale=320:-2,format=yuv420p,signalstats,metadata=print:file=-" -f null - 2>/dev/null |
  awk -F= '/YMIN/ { a = $2 } /YMAX/ { b = $2 } END { print b - a }')"
if is "${SPREAD:-0} < 24"; then warn "the first frame is blank: start the motion or the hook on frame 0"
else pass "the first frame has a picture"; fi

# --- Sound ---
if [ -z "$(probe a:0 codec_name)" ]; then
  warn "no audio stream: right only if the brief asks for a silent video"
else
  A_RATE="$(probe a:0 sample_rate)"
  A_CH="$(probe a:0 channels)"
  if [ "$A_RATE" = 48000 ] && [ "$A_CH" = 2 ]; then pass "audio 48 kHz stereo"
  else warn "audio is $A_RATE Hz with $A_CH channel(s): deliver 48 kHz stereo"; fi

  read -r I TP < <(ffmpeg -hide_banner -nostats -nostdin -i "$VIDEO" -map 0:a:0 -af ebur128=peak=true -f null - 2>&1 |
    awk '/Summary:/ { s = 1 } s && $1 == "I:" { i = $2 } s && $1 == "Peak:" { p = $2 } END { print i, (p ~ /^-?[0-9.]+$/ ? p : -99) }')
  if [ -n "$LUFS" ]; then LOW="$(awk "BEGIN { print $LUFS - 1 }")" HIGH="$(awk "BEGIN { print $LUFS + 1 }")"; else LOW=-17 HIGH=-13; fi
  if is "$I < -60"; then fail "the audio track is silent"
  elif is "$I >= $LOW && $I <= $HIGH"; then pass "loudness $I LUFS"
  else fail "loudness $I LUFS, expected $LOW to $HIGH: export with --lufs ${LUFS:--14}"; fi
  if is "$TP <= -1"; then pass "true peak $TP dBTP"
  elif is "$TP <= 0"; then warn "true peak $TP dBTP: keep it at -1 or lower, encoders add to it"
  else fail "true peak $TP dBTP: it clips"; fi

  V_LEN="$(probe v:0 duration)" A_LEN="$(probe a:0 duration)"
  case "$V_LEN$A_LEN" in *N/A*) ;; *)
    if is "($V_LEN) - ($A_LEN) > 0.2 || ($A_LEN) - ($V_LEN) > 0.2"; then warn "picture lasts $(calc "$V_LEN") s, sound $(calc "$A_LEN") s"
    else pass "picture and sound end together"; fi ;;
  esac
  END="$(ffmpeg -hide_banner -nostats -nostdin -i "$VIDEO" -map 0:a:0 -af "areverse,atrim=0:0.08,astats=measure_overall=RMS_level:measure_perchannel=none" -f null - 2>&1 |
    awk '/RMS level dB/ { print ($NF ~ /inf/ ? -99 : $NF) }')"
  if is "${END:--99} > -32"; then warn "the sound is cut off at full level ($END dB in the last frames): fade it out"
  else pass "the sound ends cleanly"; fi
fi

# --- Contact sheet: nine frames from the first to the last ---
GUIDE=""
if [ "$GUIDES" = 1 ]; then
  LINE="color=yellow@0.9:t=2"
  if is "$W / $H < 0.6"; then
    # Clear of TikTok, Reels and Shorts UI; the button rail takes more of one side from y=840 down.
    GUIDE=",drawbox=x=iw*192/1080:y=ih*288/1920:w=iw*696/1080:h=ih*960/1920:$LINE,drawbox=x=iw*300/1080:y=ih*840/1920:w=iw*480/1080:h=ih*408/1920:color=orange@0.9:t=2"
  elif is "$W / $H > 1.5"; then
    GUIDE=",drawbox=x=iw*0.05:y=ih*0.074:w=iw*0.9:h=ih*0.852:$LINE"
  else
    GUIDE=",drawbox=x=iw*80/1080:y=iw*80/1080:w=iw*920/1080:h=ih-iw*160/1080:$LINE"
  fi
fi
TILE_W=480
[ "$W" -ge "$H" ] || TILE_W=360
TIMES=""
for k in 0 1 2 3 4 5 6 7 8; do
  for back in 1.5 4 12; do # step back when the last frames cannot be reached by a seek
    T="$(calc "($DUR - $back / $FPS) * $k / 8 > 0 ? ($DUR - $back / $FPS) * $k / 8 : 0")"
    ffmpeg -y -v error -nostdin -ss "$T" -i "$VIDEO" -map 0:v:0 -frames:v 1 -vf "scale=$TILE_W:-2$GUIDE" "$TMP/$k.png" 2>/dev/null || true
    [ ! -s "$TMP/$k.png" ] || break
  done
  TIMES="$TIMES $T"
done
ffmpeg -y -v error -nostdin -framerate 1 -i "$TMP/%d.png" -vf "tile=3x3:padding=8:color=0x3A4252" -frames:v 1 "$SHEET"

echo "== $FAILS failed, $WARNS to check"
echo "Contact sheet: $SHEET"
echo "Frames, left to right:$TIMES s"
[ "$GUIDES" = 0 ] || echo "Keep text and logos inside the yellow box$(is "$W / $H < 0.6" && echo "; the orange box is clear of the button rail in both English and Arabic apps" || true)."
[ "$FAILS" = 0 ]
