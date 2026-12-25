#!/bin/bash
# Encodes a finished render for delivery: H.264 yuv420p, 48 kHz stereo AAC, faststart.
# Runs on bash 3.2 (macOS) and any FFmpeg 4.4+.
set -euo pipefail
export LC_ALL=C # awk must print 1.5, never 1,5

IN="" OUT="" PRESET="youtube" FIT="pad" LUFS=""

usage() {
  cat <<'USAGE'
Usage: bash export_social.sh --in <render.mp4> --out <delivery.mp4> [options]

  --preset youtube   Keep the source size, CRF 17 (default)
           reels     1080x1920 (9:16) for Reels, TikTok and Shorts, CRF 18
           feed      1080x1350 (4:5), CRF 18
           square    1080x1080 (1:1), CRF 18
           preview   At most 1280 px on the long side, CRF 26, for quick review
  --fit pad|crop     When the source has another shape: add bars (default) or fill and crop
  --lufs <n>         Bring the sound to this loudness, e.g. -14 (default: leave it as it is)
USAGE
}
die() { echo "Error: $*" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --in|--out|--preset|--fit|--lufs)
      [ "$#" -ge 2 ] || die "$1 needs a value."
      case "$1" in
        --in) IN="$2" ;;
        --out) OUT="$2" ;;
        --preset) PRESET="$2" ;;
        --fit) FIT="$2" ;;
        --lufs) LUFS="$2" ;;
      esac
      shift 2 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done
[ -n "$IN" ] && [ -n "$OUT" ] || { usage >&2; die "--in and --out are required."; }
[ -f "$IN" ] || die "video not found: $IN"
command -v ffmpeg >/dev/null 2>&1 || die "ffmpeg is required."
[ -z "$LUFS" ] || grep -Eq '^-[0-9]+(\.[0-9]+)?$' <<<"$LUFS" || die "--lufs takes a negative number, e.g. -14"

# One color standard for every player: BT.709 in TV range, and labelled so. Remotion 4 writes BT.601 unless told otherwise,
# with no label when its frames are PNG, and brand colors shift in the many players that take every HD video for BT.709.
FROM=bt709
case "$(ffprobe -v error -select_streams v:0 -show_entries stream=color_space:format_tags=comment -of default=nw=1 "$IN" | tr '\n' ' ')" in
  *space=bt2020*) FROM="" ;; # HDR stays as it is
  *space=bt470bg*|*space=smpte170m*|*space=unknown*"Made with Remotion"*) FROM=bt601 ;;
esac
COLOR="${FROM:+:in_color_matrix=$FROM:out_color_matrix=bt709:out_range=tv,format=yuv420p,setparams=colorspace=bt709:color_primaries=bt709:color_trc=bt709:range=tv}"
# Square the pixels first, so an anamorphic source keeps its shape.
SQUARE="scale='trunc(iw*sar/2)*2':'trunc(ih/2)*2'$COLOR,setsar=1"
fit() { # fit <width> <height>
  case "$FIT" in
    pad) echo "$SQUARE,scale=$1:$2:force_original_aspect_ratio=decrease:force_divisible_by=2,pad=$1:$2:(ow-iw)/2:(oh-ih)/2:color=0x0B0E14,setsar=1" ;;
    crop) echo "$SQUARE,scale=$1:$2:force_original_aspect_ratio=increase:force_divisible_by=2,crop=$1:$2,setsar=1" ;;
    *) die "--fit takes pad or crop." ;;
  esac
}
CRF=18 ABIT=192k
case "$PRESET" in
  youtube) VF="$SQUARE" CRF=17 ABIT=256k ;;
  reels) VF="$(fit 1080 1920)" ;;
  feed) VF="$(fit 1080 1350)" ;;
  square) VF="$(fit 1080 1080)" ;;
  preview) VF="$SQUARE,scale='min(1280,iw)':'min(1280,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2" CRF=26 ABIT=128k ;;
  *) usage >&2; die "unknown preset: $PRESET" ;;
esac

AF="anull"
if [ -n "$LUFS" ]; then
  I="$(ffmpeg -hide_banner -nostats -nostdin -i "$IN" -vn -af ebur128 -f null - 2>&1 | awk '/Summary:/ { s = 1 } s && $1 == "I:" { i = $2 } END { print i }' || true)"
  awk "BEGIN { exit !(${I:--70} > -60) }" || die "there is no sound to level in $IN"
  AF="volume=$(awk "BEGIN { printf \"%.2f\", $LUFS - ($I) }")dB,aresample=192000,alimiter=limit=-2dB:attack=5:release=60:level=disabled,aresample=48000"
fi

mkdir -p "$(dirname "$OUT")"
ffmpeg -y -hide_banner -loglevel error -nostdin -i "$IN" -map 0:v:0 -map 0:a:0? \
  -vf "$VF" -c:v libx264 -preset medium -crf "$CRF" -pix_fmt yuv420p \
  -af "$AF" -c:a aac -b:a "$ABIT" -ar 48000 -ac 2 -movflags +faststart "$OUT"

echo "==> $OUT ($PRESET): $(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$OUT"), $(awk "BEGIN { printf \"%.1f\", $(wc -c < "$OUT") / 1048576 }") MB"
