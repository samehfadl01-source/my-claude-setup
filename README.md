# my-claude-setup — Creative Video Production Studio

A video studio for **Claude**: motion graphics, commercial ads and cinematic AI video with **HyperFrames**, **Remotion**, **FFmpeg** and **OpenMontage**, and first-class **Arabic / RTL** craft. One repository, seven plugins, the same tools on every device.

## Install

**On your Claude account, for every device.** In [claude.ai](https://claude.ai/customize/plugins) or the desktop app, open **Plugins → Add → Add marketplace**, enter `samehfadl01-source/my-claude-setup`, then add the plugins you want. They follow your account to the web, desktop, mobile and cloud sessions. For new versions to arrive by themselves, open **Add → Manage marketplaces** and turn on **Sync automatically** for this marketplace.

**On one computer, in Claude Code:**

```text
/plugin install creative-studio --marketplace samehfadl01-source/my-claude-setup
```

Add the others with `/plugin install <name>@my-claude-setup`. For automatic updates, open `/plugin`, choose **Marketplaces**, then **my-claude-setup**, then **Enable auto-update**.

**Everything at once**, with the studio's working rules and OpenMontage:

```bash
git clone https://github.com/samehfadl01-source/my-claude-setup.git
bash my-claude-setup/install.sh
```

Run it again to update. `--skills-only` leaves OpenMontage out. Anything it replaces is kept in `~/.claude/backups/my-claude-setup/`.

## Plugins

| Plugin | What it does | Source and licence |
| :--- | :--- | :--- |
| **`creative-studio`** | The eight studio skills below | This repository, MIT |
| **`hyperframes`** | Write HTML, render video | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes), Apache 2.0 |
| **`remotion`** | Make videos with React | [remotion-dev/claude-code-plugin](https://github.com/remotion-dev/claude-code-plugin), MIT |
| **`motion-design`** | Timing, easing, choreography and Lottie | [LottieFiles/motion-design-skill](https://github.com/LottieFiles/motion-design-skill), MIT |
| **`creative-director`** | Campaign ideas, scoring and award-winning cases, by Serge Shima | [smixs/creative-director-skill](https://github.com/smixs/creative-director-skill), CC BY 4.0 |
| **`video-scripting`** | Hooks, short-form scripts, storyboards and Nano Banana prompts: four skills picked from Frank Heijdenrijk's 106 | [social-media-skills/skills](https://github.com/social-media-skills/skills), MIT |
| **`logo-design`** | Logos from brief to brand guidelines, with a library of 1,400+ classified marks, by kaankiziltug | [kaankiziltug/logo-design-skill](https://github.com/kaankiziltug/logo-design-skill), MIT |

The last five come straight from their makers' repositories, and each sync or update brings their newest version. `hyperframes` is an unchanged copy of HeyGen's newest release, refreshed every Monday, because a link to HeyGen's repository reaches Claude accounts without its skills. If you already have one of these from another marketplace, keep only one copy.

## Studio skills

Claude picks these up by itself, or call one by name, for example `/video-qa`.

Claude Code shortens the descriptions it picks from when many skills are installed. `install.sh` makes room for all of them. Without it, add `"skillListingBudgetFraction": 0.03` to `~/.claude/settings.json`.

| Skill | Use it for |
| :--- | :--- |
| **`art-direction`** | Hierarchy, color, contrast, depth, and safe zones that work in TikTok, Reels and Shorts, in English and Arabic apps |
| **`motion-craft`** | Easing and spring values for Remotion and GSAP, hooks, pacing, staggers and transitions |
| **`cinema-camera`** | Shots, camera moves, lenses and light, prompts for Gemini Omni, Veo and other video models, and a shot sheet |
| **`sound-design`** | Voiceover scripts and Gemini TTS, word timestamps, and a mixer that ducks the music and masters to `-14 LUFS` |
| **`rtl-motion`** | Arabic that stays joined, unclipped and in order, with a ready HyperFrames starter |
| **`video-pipeline`** | A new project from a brief: scenes, style, prompts, Remotion components and FFmpeg scripts |
| **`openmontage`** | A whole production with [OpenMontage](https://github.com/OpenMontageInc/OpenMontage), from brief to delivery |
| **`video-qa`** | Checks before delivery, a contact sheet with safe-zone guides, and exports for each platform |

## Scripts

They work without Claude too, and need only FFmpeg. Each one explains itself with `--help`.

| Script | What it does |
| :--- | :--- |
| [`mix_audio.sh`](skills/sound-design/scripts/mix_audio.sh) | Cleans and levels a voiceover, ducks the music under it, fades it out, and masters to an exact loudness |
| [`video_qa.sh`](skills/video-qa/scripts/video_qa.sh) | `PASS` / `WARN` / `FAIL` for codec, size, loudness, true peak and more, plus a contact sheet |
| [`export_social.sh`](skills/video-qa/scripts/export_social.sh) | H.264 delivery files: `youtube`, `reels`, `feed` (4:5), `square`, `preview` |

## Private brand and client rules

This repository is public. Keep client design systems, folder links and IDs in each project's own `CLAUDE.md`, or in a gitignored `CLAUDE.local.md` beside `install.sh`, which copies it to `~/.claude/rules/` on that computer only.

## Licence

[MIT](LICENSE) for this repository. The fonts in the Arabic starter are under the SIL Open Font License 1.1. The other plugins keep their own licences.

---

## النسخة العربية — استوديو الإنتاج الإبداعي

استوديو فيديو متكامل لـ **Claude**: موشن جرافيك وإعلانات وفيديو سينمائي بالذكاء الاصطناعي، بـ **HyperFrames** و**Remotion** و**FFmpeg** و**OpenMontage**، مع عناية خاصة بالعربي. مستودع واحد وسبع إضافات، ونفس الأدوات على كل أجهزتك.

### التثبيت

**على حسابك في Claude (لكل الأجهزة):** من [claude.ai](https://claude.ai/customize/plugins) أو تطبيق الكمبيوتر افتح **Plugins ← Add ← Add marketplace**، واكتب `samehfadl01-source/my-claude-setup`، وبعدها ضيف الإضافات اللي محتاجها. هتلاقيها معاك على الويب والكمبيوتر والموبايل والجلسات السحابية. وعشان الإصدارات الجديدة توصل لوحدها، افتح **Add ← Manage marketplaces** وشغّل **Sync automatically** للمستودع ده.

**على جهاز واحد من Claude Code:**

```text
/plugin install creative-studio --marketplace samehfadl01-source/my-claude-setup
```

**كل حاجة مرة واحدة** مع قواعد الشغل وOpenMontage:

```bash
git clone https://github.com/samehfadl01-source/my-claude-setup.git
bash my-claude-setup/install.sh
```

شغّله تاني وقت ما تحب تحدّث. وأي ملف قديم بيستبدله بيتحفظ في `~/.claude/backups/my-claude-setup/`.

### المحتوى

- **`creative-studio`:** مهارات الاستوديو التمانية: الإخراج الفني، والحركة والإيقاع، والكاميرا وبرومبتات الفيديو، والصوت والتعليق الصوتي، والموشن العربي، وتجهيز المشاريع، وOpenMontage، وفحص الجودة قبل التسليم.
- **`video-scripting`:** أربع مهارات مختارة من Social Media Skills: الـ hooks، وسكريبت الفيديو القصير، والـ storyboard، وبرومبتات صور Nano Banana.
- **`logo-design`:** تصميم اللوجو من البريف لدليل الهوية، مع مكتبة فيها أكتر من 1400 علامة مصنفة.
- **`hyperframes`:** نسخة طبق الأصل من آخر إصدار رسمي من HeyGen، بتتحدث لوحدها كل يوم اتنين، لأن الربط المباشر بمستودعهم بيوصل لحساب Claude من غير مهارات.
- **`remotion`** و**`motion-design`** و**`creative-director`** و**`video-scripting`** و**`logo-design`:** بتتسحب من مستودعات أصحابها الرسمية، وكل مزامنة أو تحديث بيجيب أحدث إصدار.
- **أوصاف المهارات:** Claude Code بيقصّر الأوصاف اللي بيختار منها لما المهارات تكتر. `install.sh` بيوسّع لها مكان، ولو مش هتشغّله ضيف `"skillListingBudgetFraction": 0.03` في `~/.claude/settings.json`.
- **أدوات FFmpeg:** مكساج الصوت، وفحص الجودة، والتصدير لكل منصة. بتشتغل من غير Claude كمان.

### الخصوصية

المستودع ده عام. أي هوية أو روابط خاصة بعميل مكانها ملف `CLAUDE.md` بتاع مشروعه، أو ملف `CLAUDE.local.md` جنب `install.sh`، وده متجاهَل في git ومبيترفعش.
