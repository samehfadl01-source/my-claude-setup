---
name: rtl-motion
description: Arabic and RTL motion graphics in HyperFrames, Remotion and FFmpeg. Use before writing or fixing any scene, title, caption, counter or subtitle with Arabic text or mixed Arabic and English, and when Arabic letters come out disconnected, reversed, clipped or in the wrong font.
---

# Arabic & RTL Motion Graphics

**Starter:** `${CLAUDE_SKILL_DIR}/assets/hyperframes-rtl-starter/` is a tested 9:16 HyperFrames scene with every rule below applied. Copy it into the project rather than starting from an empty file: `cp -R` in the Bash tool, on Windows too, where PowerShell cannot open a path this long.

## 1. Direction

- `dir="rtl"` and `lang="ar"` on the root.
- Wrap English words, numbers with units, and brand names in `<bdi dir="ltr">…</bdi>`, so punctuation and order do not flip.
- Motion follows reading direction: words enter from right to left, and bars, underlines and progress grow from the right (`transform-origin: 100% 50%`).
- In Arabic apps the TikTok button rail is on the **left**. On a 1080×1920 frame keep key content inside x 192–888, y 288–1248, and below y=840 inside x 300–780.

## 2. Never split a word

- Splitting text into letters (`text.split("")`, SplitText `chars`) breaks the joins and shows isolated letters. Animate **words, phrases or lines**, each word in one `inline-block` span with a real space between spans.
- For a letter-by-letter feel, reveal the whole word with a mask or a `clip-path` wipe from the right.
- Leave room for dots and tashkeel: `line-height` of at least `1.4`. In a mask (`overflow: hidden`) use `1.5` plus `padding-block: 0.35em`, or the marks get cut.

## 3. Fonts

- Good Arabic families: Cairo, Tajawal, IBM Plex Sans Arabic, Readex Pro. Use weight for contrast, not italics: Arabic has none, so the browser fakes a slant.
- **HyperFrames:** none of its bundled fonts has Arabic. Put `.woff2` files in `assets/fonts/` and declare them with `@font-face`.
- **Remotion:** the render waits for the font by itself. Name the weights and the Arabic subset:

```tsx
import { loadFont } from "@remotion/google-fonts/Cairo";

const { fontFamily } = loadFont("normal", { weights: ["400", "800"], subsets: ["arabic", "latin"] });
```

  For anything else that loads asynchronously, use the `useDelayRender()` hook.

## 4. Numbers

- One numeral system per film: Western `0-9` or Eastern Arabic `٠-٩`.
- `font-variant-numeric: tabular-nums` on counters, so the digits do not shake.

## 5. Captions

- Best: captions as an HTML or React overlay. The browser shapes Arabic correctly and the text can animate.
- With FFmpeg, use an `.ass` file that names an Arabic font, rather than plain `.srt`. This needs FFmpeg with libass: check with `ffmpeg -hide_banner -filters | grep subtitles`. The Windows build from `winget install -e --id Gyan.FFmpeg` has it. Homebrew's standard `ffmpeg` has none, so on a Mac use the overlay, or a full build if there is one: `~/.local/bin/ffmpeg-full` or `$(brew --prefix)/opt/ffmpeg-full/bin/ffmpeg`. To get one, `brew install ffmpeg-full` on Apple Silicon. On an Intel Mac, Homebrew would compile it for a long time, so save the ready-made build from https://evermeet.cx/ffmpeg/ (linked from ffmpeg.org) as `~/.local/bin/ffmpeg-full`.
- FFmpeg lays every caption line out from left to right, so an Arabic line with an English word in it comes out in the wrong order. Before burning, put the marks U+202B and U+202C around every Arabic line:

```bash
perl -CSD -i -pe 's/^(?=.*\p{Arabic})(?!\x{202B})(.*?)(\r?)$/\x{202B}$1\x{202C}$2/' captions.srt
```

  In an `.ass` file, put them around the text of each line, `\N` included: every `\N` starts a new line.

## 6. Look before delivering

Open one full-size frame per text style and check it: letters joined, dots and tashkeel not cut, English and numbers in order, the right font.
