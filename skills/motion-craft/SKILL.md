---
name: motion-craft
description: Motion timing and easing for Remotion, HyperFrames and GSAP. Use before animating text, UI or scenes, and when choosing an easing curve or spring values, timing beats and staggers, planning the hook of an ad or reel, or picking a transition between shots.
---

# Motion Craft & Pacing

## 1. Principles

- **No linear entrances, exits, scales or camera moves.** Linear is for marquees, progress bars, steady rotation and ambient texture.
- **Anticipation and follow-through:** a hero entrance may overshoot by `2–5%` in playful work and never in luxury or corporate work; a secondary layer can lag by `60–120ms`.
- **Staging:** when a callout takes focus, dim (`0.35–0.6` opacity), blur (about `4px`) or scale down what is behind it.
- Position and scale may bounce. Opacity and color never do.

## 2. Curves

| Use | CSS, or `Easing.bezier()` in Remotion | GSAP |
| :-- | :-- | :-- |
| Enter: fast start, long settle | `cubic-bezier(0.16, 1, 0.3, 1)` | `expo.out` |
| Exit: slow start, fast leave | `cubic-bezier(0.7, 0, 0.84, 0)` | `expo.in` |
| Snap: 4% overshoot for ads and UI pops | `cubic-bezier(0.34, 1.35, 0.64, 1)` | `back.out(1.1)` |
| Drift: morphs and camera moves | `cubic-bezier(0.45, 0, 0.55, 1)` | `power1.inOut` |

**Springs (Remotion):** a spring stops bouncing once `damping >= 2 × √(stiffness × mass)`. For a settle with no bounce use `{ stiffness: 200, damping: 29 }` or `overshootClamping: true`; for a 4% pop use `{ stiffness: 200, damping: 20 }`. The default (`100` / `10`) overshoots by 16%.

## 3. Pacing

- **Hook, first 2.5 s:** motion starts on frames `0–3`. Frame 0 is also the thumbnail, so it already shows the face, the result or the key phrase. No fade from black.
- **Beats:** `1.5–3.5s` per idea in ads, `3–6s` in explainers.
- **Stagger:** `40–90ms` between words or items, at most `400ms` in total.
- **Durations:** text pops and micro-interactions `180–320ms`, scene transitions `450–700ms`, exits `60–75%` of their entrance.
- **Holds:** a line to read stays about `0.5s` plus `0.3s` per word; the last line of the film at least `2s`.

## 4. Transitions and rendering

- Every transition has a cause on screen: a match cut on shape or color, a push along the subject's motion, a zoom through an object, a wipe on an SFX hit. No random dissolves.
- Animate `transform`, `opacity` and `clip-path`. Animating `width`, `height`, `top`, `left` or `margin` makes text jitter between pixels.
- Every frame must be a function of time, because the renderer seeks. Use `useCurrentFrame()` in Remotion and a paused timeline in HyperFrames, never CSS transitions, `setTimeout` or `requestAnimationFrame`.
- The last frame is drawn one frame before the end, so finish counters and progress bars at `duration - 1/fps`.
- `60fps` for UI demos and fast kinetic ads, `30fps` for explainers and social, `24fps` for cinematic AI edits.
