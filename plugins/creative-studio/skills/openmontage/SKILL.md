---
name: openmontage
description: Produce a full video end to end with OpenMontage and the studio skills. Use when a video needs a pipeline from brief to delivery (script, voiceover, AI shots, captions, edit, mix, export), or when the user mentions OpenMontage.
---

# OpenMontage Studio Pipeline

1. **Project rules first.** Read the project's `CLAUDE.md` or `PLAYBOOK.md`. If it locks a renderer or a design system, or opts out of OpenMontage, follow it.
2. **Find OpenMontage:** `bash "${CLAUDE_SKILL_DIR}/scripts/setup_openmontage.sh" --where` prints its folder. If it prints nothing, offer to install it with the same script and no arguments: it clones into `./OpenMontage`, or into `$OPENMONTAGE_DIR` when that is set. Run it again to update the copy it finds. On Windows use the Bash tool, which comes with Git for Windows. On a Mac, burning captions in needs a full FFmpeg build (`rtl-motion`, section 5); once you have one, run the script again and OpenMontage uses it.
3. **Brief and shot sheet** before any code or prompt: topic, audience, hook for the first 2.5 seconds, duration, ratio, tone, reference video, and voiceover language or dialect. The `cinema-camera` skill has the template.
4. **Follow the pipeline.** Work inside the OpenMontage folder, read `AGENT_GUIDE.md` in full, and follow its routing.
5. **Without paid API keys:**
   - **Shots:** write ready-to-paste prompts with the `cinema-camera` skill, for the user to run in Google Flow or another app.
   - **Voiceover:** write the text and the style for each scene with the `sound-design` skill, for the user to run in Google AI Studio.
   - **Timing:** word timestamps from the voiceover drive the cuts and the captions (`sound-design`).
   - **Arabic captions:** OpenMontage has no rules for right-to-left text. Before `burn_subtitles`, fix the line direction as in `rtl-motion`, section 5, and name an Arabic font in `subtitle_style`: the default, Inter, has none.
   - **Design and motion:** `art-direction` and `motion-craft`, plus `rtl-motion` for Arabic.
6. **Mix, check, deliver:** master the audio with `sound-design`, then run `video-qa` on the final file. Deliver only what passes.
