---
name: video-pipeline
description: Scaffold a complete Remotion or AI-video project from a brief - scenes.json, style.md, one prompt file per scene, Remotion components and FFmpeg scripts. Use when starting a new video project or restructuring an existing one.
argument-hint: "[brief or project path]"
---

# Video Pipeline

Input: $ARGUMENTS. Ask max 3 questions, only if duration / aspect ratio / style is missing.
Output in order, one step at a time, diffs only on later edits. Never read media files.

## 1. Scene breakdown -> `scenes.json`
`[{id, start, dur, beat, shot, camera, vo, text, assets[], transition}]`
- Fixed fps (24 cinematic / 30 social); durations in frames.
- One idea per scene; hook within the first 2.5s; 3-5s per AI clip.

## 2. Visual prompts -> `style.md` + `prompts/sXX.md`
- `style.md`: palette, grade, lens, character/product lock. Prepend to every prompt.
- Per scene: Subject | Action | Environment | Camera move | Light | Style/Grade | Sound | Negative | Ref/Seed.
- Workflow: keyframe image first, then image-to-video; keep seeds/refs for continuity.
- Prompt wording and model limits: `cinema-camera` skill.

## 3. Remotion
```
src/Root.tsx          Compositions generated from scenes.json
src/scenes/S01.tsx    one component per scene, wrapped in <Sequence>
src/components/       reusable (titles, lower-thirds, transitions)
src/theme.ts          colors, fonts, easing
public/               assets via staticFile()
```
- Animate with `spring`/`interpolate` only (no CSS animations/transitions).
- Props typed with zod; duration via `calculateMetadata`.
- Arabic: RTL + Arabic font loaded via `@remotion/google-fonts` with `subsets: ["arabic"]` (`rtl-motion` skill).
- Render: `npx remotion render <id> out/<name>.mp4 --codec=h264 --crf=18 --color-space=bt709`. Without the last flag Remotion 4 writes BT.601, and brand colors shift in many players.

## 4. FFmpeg (`scripts/*.sh`)
- Probe: `ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,duration -of json in.mp4`
- Proxy: `ffmpeg -i in.mov -vf scale=-2:720 -c:v libx264 -crf 28 -preset veryfast -pix_fmt yuv420p proxy.mp4`. Without `-pix_fmt`, ProRes and 10-bit footage give a file that most players cannot open.
- Concat clips of one codec, size and fps: `ffmpeg -f concat -safe 0 -i list.txt -c:v copy -af aresample=async=1:min_hard_comp=0.01 -c:a aac -b:a 192k out.mp4`. Never `-c copy`: the sound slips further behind the picture at every join.
  - First give every clip sound in one format: `ffmpeg -i in.mp4 -c:v copy -c:a aac -ar 48000 -ac 2 clip.mp4`, or a silent track if it has none: `ffmpeg -i in.mp4 -f lavfi -i anullsrc=r=48000:cl=stereo -c:v copy -c:a aac -shortest clip.mp4`. When the first clip has no sound, the whole film loses its sound.
- 9:16 crop: `-vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920"`
- Delivery: `-c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart -c:a aac -b:a 192k`
- Audio mix and loudness (-14 LUFS): `sound-design` skill. Final check and export: `video-qa` skill.

## 5. Deliverables
`scenes.json` -> `style.md` -> `prompts/` -> Remotion scaffold -> `scripts/render.sh`. Batch by scene.
