---
name: cinema-camera
description: AI video prompts and shot direction. Use before writing any prompt for an AI video model or app (Google Flow, Gemini Omni, Veo, Kling, Runway, Higgsfield), even for one short clip, and when planning shots, a storyboard or a shot sheet, or choosing shot scale, lens, light or camera movement.
---

# Cinematography & AI Shot Direction

## 1. Shot scale

- **EWS / WS:** world, scale, architecture, mood.
- **MS / MCU:** story, human action, product in use.
- **CU / ECU:** emotion, texture, luxury product hero, tension.
- **OTS / POV:** puts the viewer inside the character's view.
- **Cut rule:** change both scale and angle between cuts (at least `30°`, or a clear jump in scale), or it reads as a jump cut.

## 2. Motivated movement

- **Slow dolly in:** intimacy, detail, rising stakes.
- **Pull back:** context, surprise scale, isolation.
- **Lateral track:** momentum and commercial energy.
- **Crane rise:** grandeur, finale, hero reveal.
- **Handheld drift:** documentary warmth.
- **Whip pan or speed ramp:** high-energy bridge, paired with a whoosh.

## 3. Lens and light

- `24mm`: environment, dynamic perspective. `35mm`: natural storytelling. `50–85mm` at `f/1.8–2.8`: the subject against soft bokeh.
- Name the **key light** (direction, soft or hard), the **rim light** that separates the subject, and the **color contrast** (warm tungsten against cool twilight, or a clean commercial softbox).

## 4. AI shot prompt: six parts

Write the prompt in English even for an Arabic brief, one paragraph per shot:

1. **Shot:** "Single continuous shot, no scene cuts", scale, lens, and one camera move with its pace. Without that first phrase, Gemini Omni cuts the clip into several shots.
2. **Subject and action:** one clear action that fits the clip's length. For more beats use timecodes: `[0-3s] … [3-8s] …`.
3. **Place and light:** setting, time of day, key and rim light, reflections.
4. **Look:** palette, contrast, grain, haze, dust or rain.
5. **Sound:** the clip comes with its own audio, so say what you want: natural sound only, "No dialogue. No music.", since the voiceover and music are added in the mix.
6. **Keep out:** plain sentences at the end: "No on-screen text, no logos." Ask for empty space where the title goes; titles and Arabic text are added in HyperFrames or Remotion.

> Single continuous shot, no scene cuts. Slow dolly-in, close-up on an 85mm lens. A glass of tea on dark walnut; steam curls up as a hand sets down a spoon. Late-afternoon sun from camera left, a soft edge light on the rim. Warm amber and deep brown, gentle film grain, light haze. Natural sound: a quiet café, the spoon touching wood. No dialogue, no music, no on-screen text. Empty space in the upper third.

**Consistency:** make the keyframe as a still image first, then image-to-video. Reuse the same reference images and the same look sentence in every prompt. When editing a clip, ask for one short change and end with "Keep everything else the same."

**Google's models** (December 2026; check the app before promising a length or a size):

| | Gemini Omni Flash 1.2 | Veo 3.1 Lite |
| :-- | :-- | :-- |
| Where | Google Flow, Gemini API (`gemini-omni-1.2-flash`) | Google Flow. The Veo 3.1 previews left the Gemini API on 22 October 2026 |
| Clip length | 3–10 s, up to 15 s in the API or with a Google AI plan | 4, 6 or 8 s |
| Longer | extend by 3–10 s a turn, up to 30 s | no |
| References | up to 6 images; first and last frame | first and last frame; ingredients in 8 s clips |
| Size | cheap 360p drafts, 720p, upscale to 1080p or 4K | 720p |

For other models use the same six parts and take length, ratio and negative-prompt rules from the model's own guide.

## 5. Shot sheet

Before generating clips or writing scenes, fill in `${CLAUDE_SKILL_DIR}/assets/shot-sheet-template.md`: timecode, shot and camera, voiceover line, SFX, on-screen text.
