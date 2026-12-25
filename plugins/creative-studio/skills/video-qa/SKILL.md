---
name: video-qa
description: Quality gate and delivery export for finished videos. Use after every render, before sending or publishing a video, to check codec, size, loudness, clipping, blank openings, safe zones and Arabic text, or to export for YouTube, Reels, TikTok, Shorts, 4:5, 1:1 or a light preview.
---

# Pre-Delivery Video QA

A video is not finished until it passes this. On Windows run the scripts with the Bash tool, which comes with Git for Windows.

## 1. Run the checks

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/video_qa.sh" render.mp4
```

It prints `PASS`, `WARN` or `FAIL` for codec, color, size, frame rate, faststart, decoding, blank opening, loudness (`-17` to `-13 LUFS`), true peak (`-1 dBTP` or lower), length of picture and sound, and a clean ending. It exits with an error when something fails. For TV add the channel's loudness, for example `--lufs -23`.

Fix every `FAIL` and run it again. Explain or fix every `WARN`.

## 2. Look at the frames

Open the contact sheet it saves (`<video>_qa_sheet.png`, nine frames from the first to the last):

- **Safe zones:** text, logos and faces inside the yellow box. On 9:16, anything in the lower half inside the orange box, which is clear of the button rail in both English and Arabic apps.
- **First tile:** already shows the hook. **Last tile:** holds the end card.
- **Contrast:** text reads over every background, and no layers collide.

Then open a full-size frame for each text style, because the sheet is too small to judge letters:

```bash
ffmpeg -ss 2.5 -i render.mp4 -frames:v 1 frame.png
```

- **Arabic:** letters joined, dots and tashkeel not cut, English and numbers in the right order.

## 3. Export

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/export_social.sh" --in render.mp4 --out delivery.mp4 --preset reels
```

- Presets: `youtube` (source size), `reels` (9:16), `feed` (4:5), `square` (1:1), `preview` (light review copy).
- `--fit crop` fills the frame instead of adding bars. For an important piece, recompose the layout for the new ratio rather than cropping.
- `--lufs -14` corrects the loudness during export.
- Color comes out in BT.709, which every player expects, whatever the renderer wrote. HDR footage stays HDR.

Run the checks on the exported file too: that is the file people see.
