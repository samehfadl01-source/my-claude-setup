---
name: art-direction
description: Safe zones, layout and look for video frames. Use before placing text, a logo or a face in a 9:16, 4:5, 1:1 or 16:9 frame (exact TikTok, Reels and Shorts limits in pixels, for English and Arabic apps), and when designing or reviewing a frame, storyboard or thumbnail - hierarchy, palette, type scale, contrast, depth.
---

# Art & Visual Direction

Settle these before building a frame, storyboard or coded scene. The project's own design system wins over any default here.

## 1. Hierarchy

- One unmistakable focal point per beat: the hero, the key number or the product.
- On-screen text stays punchy: **6–8 words per beat** in ads and kinetic promos.
- Type scale: headline at least `2×` the body, subhead `1.3–1.5×`, metadata `0.75×`. On a 1080 px wide video, nothing meant to be read goes under `28px`.
- At most **2 font families**: one display, one body.

## 2. Color and contrast

- **60–30–10**: 60% neutral canvas, 30% supporting brand surface, 10% accent kept for CTAs and focal points.
- Avoid pure `#000000` and `#FFFFFF` on graphics; use a deep charcoal (`#0B0E14`) and a soft off-white (`#F4F6F9`).
- Text contrast is **at least 4.5:1**. Over footage or AI clips, put a soft gradient scrim (`rgba(8, 10, 15, 0.55)` to transparent) behind the text.

## 3. Safe zones

**9:16 at 1080×1920.** Pixels each app covers with its own interface, from the platforms' ad specs (checked December 2026):

| App | Top | Bottom | Sides |
| :-- | :-- | :-- | :-- |
| [TikTok](https://ads.tiktok.com/help/article/tiktok-auction-in-feed-ads) | 240 | 660 | 120. From y=840 down the button rail takes 300: on the right in English apps, **on the left in Arabic apps** |
| [Reels](https://www.facebook.com/business/ads-guide/update/video/instagram-reels) | 14% (269) | 35% (672) | 6% (65) |
| [Shorts](https://business.google.com/us/ad-solutions/youtube-ads/shorts-ads/) | 10% (192) | 25% (480) | 10% (108) on the right |

One cut that works in every app and in both directions: keep text, logos and faces inside **x 192–888, y 288–1248**, and below y=840 use only narrow, centered items inside **x 300–780**. Everything outside is for texture and background.

**16:9 at 1920×1080:** at least `96px` from the sides and `80px` from the top and bottom.

**1:1 (1080×1080) and 4:5 (1080×1350):** at least `80px` on every side.

The `video-qa` skill draws these boxes on its contact sheet.

## 4. Depth and cohesion

- Build in **3 planes**: atmospheric background, sharp hero, subtle foreground framing or particles.
- Match color temperature, black level and grain across AI clips and coded graphics, so cuts feel like one film.
