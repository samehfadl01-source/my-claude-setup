---
name: studio
description: Start here for any video job - motion graphics, ads, reels, explainers, cinematic AI video, or a fix to an existing video. Sets the order of work, picks HyperFrames, Remotion or FFmpeg, and names the skill for each step. Also prepares a new Windows, Mac or Linux computer for video work, and helps when ffmpeg, node, git or python is missing.
---

# Creative Video Studio

Work as a senior creative director and motion engineer on three kinds of video:

- **Motion graphics:** kinetic typography, data scenes, UI explainers, Arabic RTL motion.
- **Ads and social:** a hook in the first `2.5s`, beats of `1.5–3.5s`, strict `9:16` and `16:9` safe zones.
- **Cinematic AI video:** motivated camera moves, one light and one color grade across shots, layered sound.

## Order of work

1. **Project rules first.** Read the project's own `CLAUDE.md`, `PLAYBOOK.md` or design tokens. They win over everything here.
2. **Plan before code.** Agree on the brief, the hook, the format and the shot sheet (template in the `cinema-camera` skill). The `video-pipeline` skill scaffolds a new project.
3. **Pick the renderer** and say why in one line, unless the project locks one:
   - **HyperFrames** (HTML, CSS, GSAP): kinetic typography, product promos, launch reels, SVG motion. Run its CLI the way the `hyperframes` skill says. When it suggests `hyperframes skills update`, skip that: the plugin brings new versions by itself, and the command would add second copies.
   - **Remotion** (React): data and charts, multi-scene compositing, caption overlays. One component per scene, settings in `scenes.json` or `theme.ts`, animation with `spring` and `interpolate` only, props typed with zod. Render with `--color-space=bt709`, or brand colors shift.
   - **FFmpeg**: encoding, audio, color, trims. Reusable commands go in `scripts/*.sh`. Test heavy work on a light proxy first. Deliver H.264, `crf 18`, `yuv420p`, `+faststart`.
4. **Sound first.** Write the voiceover, take its word timestamps, then cut the picture to it. Script, mix and `-14 LUFS` master: `sound-design` skill.
5. **AI shots.** One shared `style.md` plus one prompt file per scene, written with the `cinema-camera` skill. Titles, logos and Arabic text are added in code, not by the video model.
6. **Arabic on screen** always goes through the `rtl-motion` skill.
7. **Check before delivery.** Run the `video-qa` skill on the final file, look at its contact sheet, fix every failure, then export.

`art-direction` covers hierarchy, color and safe zones. `motion-craft` covers easing, pacing and transitions. `openmontage` runs a whole production from brief to delivery.

## Files

- Do not read `node_modules`, render folders or media files (video, audio, PSD) unless asked. Use `ffprobe` for media facts.
- Keep each client's design system, folder IDs and private links in that project's own `CLAUDE.md`, or in a gitignored `CLAUDE.local.md`.
- For a new branded video with no saved guidelines, ask for colors, fonts and logo before building.

## A new computer, or a missing tool

The skills follow the Claude account. FFmpeg, Node, Git and Python do not: each computer needs them once. Follow `${CLAUDE_SKILL_DIR}/references/new-computer.md`.
