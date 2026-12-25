# Arabic RTL starter for HyperFrames

A 6-second 9:16 scene to copy into a new project. It passes `hyperframes check` with no errors or warnings.

```bash
npx hyperframes check
npx hyperframes render --output out.mp4
```

What it shows:

- Words animate as whole units, so Arabic letters stay joined.
- The key phrase is already on screen at frame 0, so the thumbnail is never blank.
- The progress bar grows from the right (`transform-origin: 100% 50%`).
- English and numbers sit in `<bdi dir="ltr">`, and the counter uses `tabular-nums`.
- Text stays inside the area that TikTok, Reels and Shorts leave clear, in English and Arabic apps.
- Fonts are files in `assets/fonts/` (SIL OFL 1.1), so a render never waits for the network.

For 16:9, swap `1080` and `1920` in the `data-width` and `data-height` attributes of `index.html` and `compositions/opening.html`; the layout follows. For another scene, copy `opening.html`, rename its ids, and add a host for it in `index.html`.
