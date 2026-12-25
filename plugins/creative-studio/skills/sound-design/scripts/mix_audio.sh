#!/bin/bash
# Masters a voiceover: levels and cleans it, sets a ducked music bed under it, and brings the
# mix to an exact loudness with a peak limiter. Runs on bash 3.2 (macOS) and any FFmpeg 4.4+.
set -euo pipefail
export LC_ALL=C # awk must print 1.5, never 1,5

VO="" MUSIC="" OUT="" LUFS="-14" MUSIC_DB="-8" DURATION="" FADE="1.5"

usage() {
  cat <<'USAGE'
Usage: bash mix_audio.sh --vo <voice.wav> [--music <music.mp3>] --out <master.wav> [options]

  --vo <path>        Voiceover, any sample rate, mono or stereo
  --music <path>     Music bed: looped or trimmed to length, ducked under the voice, faded out
  --out <path>       Master file (.wav, .m4a, .aac or .mp3), always 48 kHz stereo
  --lufs <n>         Integrated loudness (default -14; TV: -23 for EBU R128, -24 for ATSC A/85)
  --music-db <n>     Music level against the voice while nobody speaks, in dB (default -8);
                     it drops about 11 dB more under speech
  --duration <sec>   Length of the master: pass the video's length so music covers the end card
                     (default: the voiceover's length)
  --fade <sec>       Music fade-out at the end (default 1.5)
USAGE
}

die() { echo "Error: $*" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --vo|--music|--out|--lufs|--music-db|--duration|--fade)
      [ "$#" -ge 2 ] || die "$1 needs a value."
      case "$1" in
        --vo) VO="$2" ;;
        --music) MUSIC="$2" ;;
        --out) OUT="$2" ;;
        --lufs) LUFS="$2" ;;
        --music-db) MUSIC_DB="$2" ;;
        --duration) DURATION="$2" ;;
        --fade) FADE="$2" ;;
      esac
      shift 2 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done

[ -n "$VO" ] && [ -n "$OUT" ] || { usage >&2; die "--vo and --out are required."; }
[ -f "$VO" ] || die "voiceover not found: $VO"
[ -z "$MUSIC" ] || [ -f "$MUSIC" ] || die "music not found: $MUSIC"
for bin in ffmpeg ffprobe; do
  command -v "$bin" >/dev/null 2>&1 || die "$bin is required."
done
for n in "$LUFS" "$MUSIC_DB" "$FADE" "${DURATION:-1}"; do
  printf '%s' "$n" | grep -Eq '^-?[0-9]+(\.[0-9]+)?$' || die "not a number: $n"
done

mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ff() { ffmpeg -y -hide_banner -loglevel error -nostdin "$@"; }
calc() { awk "BEGIN { printf \"%.3f\", ($1) }"; }
seconds() { ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"; }
# Prints "<integrated LUFS> <true peak dBTP>".
loudness() {
  ffmpeg -hide_banner -nostats -nostdin -i "$1" -vn -af ebur128=peak=true -f null - 2>&1 |
    awk '/Summary:/ { s = 1 } s && $1 == "I:" { i = $2 } s && $1 == "Peak:" { p = $2 } END { print i, p }'
}

# 1. Voice: bring any recording to one working level first, so the compressor and the ducking
#    behave the same for a whisper and for a hot take.
read -r VO_I _ < <(loudness "$VO")
awk "BEGIN { exit !(${VO_I:--70} > -60) }" || die "the voiceover is silent or shorter than 0.4 s."
ff -i "$VO" -vn -af "aformat=sample_rates=48000:channel_layouts=stereo,volume=$(calc "-18 - ($VO_I)")dB,highpass=f=80,acompressor=threshold=-20dB:ratio=3:attack=10:release=150" \
  -c:a pcm_f32le "$TMP/voice.wav"
LENGTH="${DURATION:-$(seconds "$TMP/voice.wav")}"

# 2. Music bed: set against the voice, then ducked by it.
if [ -n "$MUSIC" ]; then
  read -r VOICE_I _ < <(loudness "$TMP/voice.wav")
  read -r MUSIC_I _ < <(loudness "$MUSIC")
  awk "BEGIN { exit !(${MUSIC_I:--70} > -60) }" || die "the music track is silent."
  GAIN="$(calc "$VOICE_I + ($MUSIC_DB) - ($MUSIC_I)")"
  FADE="$(calc "($FADE < $LENGTH / 3) ? $FADE : $LENGTH / 3")"
  ff -i "$TMP/voice.wav" -stream_loop -1 -i "$MUSIC" -filter_complex "
    [0:a]apad=whole_dur=$LENGTH,atrim=0:$LENGTH,asplit=2[voice][key];
    [1:a]aformat=sample_rates=48000:channel_layouts=stereo,volume=${GAIN}dB,atrim=0:$LENGTH[bed];
    [bed][key]sidechaincompress=threshold=-34dB:ratio=6:attack=20:release=350[ducked];
    [ducked]afade=t=out:st=$(calc "$LENGTH - $FADE"):d=$FADE[tail];
    [voice][tail]amix=inputs=2:duration=first:normalize=0[mix]" \
    -map "[mix]" -c:a pcm_f32le "$TMP/mix.wav"
else
  ff -i "$TMP/voice.wav" -af "apad=whole_dur=$LENGTH,atrim=0:$LENGTH" -c:a pcm_f32le "$TMP/mix.wav"
fi

# 3. Master: one constant gain plus a limiter at 4x oversampling. Unlike one-pass loudnorm it
#    never rides the level, so the music does not swell in the pauses. Repeat until on target.
case "$OUT" in
  *.wav|*.WAV) CODEC="-c:a pcm_s16le" ;;
  *.mp3|*.MP3) CODEC="-c:a libmp3lame -b:a 320k" ;;
  *) CODEC="-c:a aac -b:a 256k" ;;
esac
read -r MIX_I _ < <(loudness "$TMP/mix.wav")
GAIN="$(calc "$LUFS - ($MIX_I)")"
for _ in 1 2 3 4; do
  # shellcheck disable=SC2086
  ff -i "$TMP/mix.wav" -af "volume=${GAIN}dB,aresample=192000,alimiter=limit=-2dB:attack=5:release=60:level=disabled,aresample=48000" \
    -ar 48000 -ac 2 $CODEC "$OUT"
  read -r OUT_I OUT_TP < <(loudness "$OUT")
  ERR="$(calc "$LUFS - ($OUT_I)")"
  awk "BEGIN { exit !($ERR > 0.15 || $ERR < -0.15) }" || break
  GAIN="$(calc "$GAIN + ($ERR)")"
done

echo "==> $OUT: $OUT_I LUFS (target $LUFS), true peak $OUT_TP dBTP, $(calc "$(seconds "$OUT")") s"
