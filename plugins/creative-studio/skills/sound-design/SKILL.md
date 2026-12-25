---
name: sound-design
description: Voiceover, music, SFX and the final audio mix for ads and motion graphics. Use before writing any voiceover script or Gemini TTS text in Arabic or English, and when getting word timestamps for captions, ducking music under speech, or bringing audio to -14 LUFS.
---

# Sound Design, Voiceover & Mixing

## 1. Audio first

- Lock the voiceover and take its word timestamps **before** locking the picture cuts.
- Land visual hits on the SFX transient or `1–2` frames after it, never before.

## 2. Four layers

1. **Voice (hero):** centered, high-pass at `80Hz`, gentle `3:1` compression.
2. **SFX:** risers (`0.3–0.8s`) into reveals, whooshes `14–18 dB` below the voice, small ticks on UI and data. Never on top of a consonant.
3. **Music:** instrumental, tempo matched to the cuts, ducked under the voice with a `250–400ms` release.
4. **Ambience:** a low room tone (`-32` to `-40 dB`) in cinematic edits, so silence never sounds like a dropout.

## 3. Voiceover script and Gemini TTS

- Pace: **130–145 words/min** in Arabic, **140–160** in English, with `0.3–0.6s` of air between beats.
- Arabic: write the dialect as it is spoken, add tashkeel to ambiguous words, and spell tricky numbers out.
- **Gemini 3.8 TTS** (`gemini-3.8-flash-tts`; Egyptian and Standard Arabic) speaks every word in the text box. An instruction such as "Read this in a warm voice", "Transcript:" or `[confident]` would be heard in the ad. So write each scene as two separate boxes, never as one prompt:

  ```text
  Scene 1 (0–4s)
  Style: warm, unhurried
  Text: الصبح بدري <short pause> والدماغ لسه نايمة.
  ```

  - **Style** goes in its own field: a few words, or nothing. No dialect, age or director's notes; those belong to the voice you pick or design. Keep one voice for the whole film.
  - **Text** holds only what is spoken. Pauses: punctuation, `<short pause>`, `<long pause>`. Sounds: `<breath>`, `<sigh>`, `<laugh>`.
- It returns 24 kHz mono WAV. That is fine: the mixer below converts to 48 kHz stereo.

## 4. Word timestamps

Give Whisper the script. Without it, Egyptian Arabic comes back misspelled; with it, the words match the script and only the timing is measured. It reads about 220 tokens of the script, so run long films scene by scene.

```python
from faster_whisper import WhisperModel  # pip install faster-whisper "av<19"

script = open("scene01.txt", encoding="utf-8").read()
model = WhisperModel("large-v3-turbo", device="auto", compute_type="auto")
segments, _ = model.transcribe(
    "scene01.wav", language="ar", word_timestamps=True, vad_filter=True, initial_prompt=script
)
words = [{"text": w.word.strip(), "start": w.start, "end": w.end} for s in segments for w in s.words]
```

Compare the words with the script before using them as captions. On a computer with an NVIDIA card it runs there and needs cuBLAS and cuDNN for CUDA 12; if it stops because one of them is missing, use `device="cpu", compute_type="int8"`.

## 5. Mix and master

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/mix_audio.sh" --vo voice.wav --music music.mp3 --duration 30 --out master.wav
```

It levels any recording, sets the music about 8 dB below the voice in the gaps and 18 dB below it under speech, fades the music out, and prints the measured result. Pass the video's length as `--duration`, so the music covers the end card. `--help` lists the options. On Windows run it with the Bash tool, which comes with Git for Windows.

| Delivery | Loudness | True peak |
| :-- | :-- | :-- |
| YouTube, Reels, TikTok, Shorts, web | `-14 LUFS` | `-1.5 dBTP` or lower |
| TV | `-23 LUFS` (EBU R128) or `-24` (ATSC A/85): follow the channel's spec | per spec |

Place SFX and ambience on the timeline in HyperFrames or Remotion, then check the final render with the `video-qa` skill.
