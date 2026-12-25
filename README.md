# my-claude-setup — Creative Video Production Studio

A video studio for **Claude**: motion graphics, commercial ads and cinematic AI video with **HyperFrames**, **Remotion**, **FFmpeg** and **OpenMontage**, and first-class **Arabic / RTL** craft. One repository, seven plugins, the same tools on every device.

## Install

**On your Claude account, for every device.** In [claude.ai](https://claude.ai/customize/plugins) or the desktop app, open **Plugins → Add → Add marketplace**, enter `samehfadl01-source/my-claude-setup`, then add the plugins you want. They follow your account to the web, desktop, mobile and cloud sessions, on Windows and Mac alike. For new versions to arrive by themselves, open **Add → Manage marketplaces** and turn on **Sync automatically** for this marketplace.

**On a new computer,** sign in to the Claude desktop app with the same account, and the skills are there. The programs they use are not, so ask Claude to *prepare this computer for video work*: it checks FFmpeg, Node, Git and Python, and installs what is missing.

**For Claude Code in a terminal:**

```text
/plugin install creative-studio --marketplace samehfadl01-source/my-claude-setup
```

Add the others with `/plugin install <name>@my-claude-setup`. For automatic updates, open `/plugin`, choose **Marketplaces**, then **my-claude-setup**, then **Enable auto-update**.

**Everything at once in a terminal**, with OpenMontage (on Windows, in Git Bash):

```bash
git clone https://github.com/samehfadl01-source/my-claude-setup.git
bash my-claude-setup/install.sh
```

Run it again to update. `--skills-only` leaves OpenMontage out. Anything it replaces is kept in `~/.claude/backups/my-claude-setup/`.

## Plugins

| Plugin | What it does | Source and licence |
| :--- | :--- | :--- |
| **`creative-studio`** | The nine studio skills below | This repository, MIT |
| **`hyperframes`** | Write HTML, render video | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes), Apache 2.0 |
| **`remotion`** | Make videos with React | [remotion-dev/claude-code-plugin](https://github.com/remotion-dev/claude-code-plugin), MIT |
| **`motion-design`** | Timing, easing, choreography and Lottie | [LottieFiles/motion-design-skill](https://github.com/LottieFiles/motion-design-skill), MIT |
| **`creative-director`** | Campaign ideas, scoring and award-winning cases, by Serge Shima | [smixs/creative-director-skill](https://github.com/smixs/creative-director-skill), CC BY 4.0 |
| **`video-scripting`** | Hooks, short-form scripts, storyboards and Nano Banana prompts: four skills picked from Frank Heijdenrijk's 106 | [social-media-skills/skills](https://github.com/social-media-skills/skills), MIT |
| **`logo-design`** | Logos from brief to brand guidelines, with a library of 1,400+ classified marks, by kaankiziltug | [kaankiziltug/logo-design-skill](https://github.com/kaankiziltug/logo-design-skill), MIT |

The last five come straight from their makers' repositories, and each sync or update brings their newest version. `hyperframes` is an unchanged copy of HeyGen's newest release, because a link to HeyGen's repository reaches Claude accounts without its skills. A job looks for a new release every day, renders an Arabic scene with it, and publishes it only when that works. If you already have one of these from another marketplace, keep only one copy.

## Studio skills

Claude picks these up by itself, or call one by name, for example `/video-qa`.

Claude Code shortens the descriptions it picks from when many skills are installed. Preparing a computer as above makes room for all of them, and so does `install.sh`. By hand, add `"skillListingBudgetFraction": 0.03` to `~/.claude/settings.json`.

| Skill | Use it for |
| :--- | :--- |
| **`studio`** | Where every video job starts: the order of work, the right renderer, and a new computer's set-up |
| **`art-direction`** | Hierarchy, color, contrast, depth, and safe zones that work in TikTok, Reels and Shorts, in English and Arabic apps |
| **`motion-craft`** | Easing and spring values for Remotion and GSAP, hooks, pacing, staggers and transitions |
| **`cinema-camera`** | Shots, camera moves, lenses and light, prompts for Gemini Omni, Veo and other video models, and a shot sheet |
| **`sound-design`** | Voiceover scripts and Gemini TTS, word timestamps, and a mixer that ducks the music and masters to `-14 LUFS` |
| **`rtl-motion`** | Arabic that stays joined, unclipped and in order, with a ready HyperFrames starter |
| **`video-pipeline`** | A new project from a brief: scenes, style, prompts, Remotion components and FFmpeg scripts |
| **`openmontage`** | A whole production with [OpenMontage](https://github.com/OpenMontageInc/OpenMontage), from brief to delivery |
| **`video-qa`** | Checks before delivery, a contact sheet with safe-zone guides, and exports for each platform |

## Scripts

They work without Claude too. The first three need only FFmpeg, plus Git Bash on Windows; the last one needs Git and Python. Each one explains itself with `--help`. `bash scripts/test.sh` tries them all on your computer, and GitHub runs the same test on Windows, macOS and Linux after every change.

| Script | What it does |
| :--- | :--- |
| [`mix_audio.sh`](plugins/creative-studio/skills/sound-design/scripts/mix_audio.sh) | Cleans and levels a voiceover, ducks the music under it, fades it out, and masters to an exact loudness |
| [`video_qa.sh`](plugins/creative-studio/skills/video-qa/scripts/video_qa.sh) | `PASS` / `WARN` / `FAIL` for codec, color, size, loudness, true peak and more, plus a contact sheet |
| [`export_social.sh`](plugins/creative-studio/skills/video-qa/scripts/export_social.sh) | H.264 delivery files: `youtube`, `reels`, `feed` (4:5), `square`, `preview` |
| [`save_tools.py`](scripts/save_tools.py) | Keeps a copy of every plugin and open-source project the studio uses, one zip each with an index, in a folder you choose |

## Private brand and client rules

This repository is public, and nothing in it belongs to one client, project or computer. Keep client design systems, folder links and IDs in each project's own `CLAUDE.md`, or in a gitignored `CLAUDE.local.md` beside it.

**Your library.** Keep your brands, client files and past projects in one folder with a `PROJECTS.md` at its top, in Google Drive for example. The `studio` skill looks there before new work, whatever project is open, and saves the finished work back.

## Licence

[MIT](LICENSE) for this repository. The fonts in the Arabic starter are under the SIL Open Font License 1.1. The other plugins keep their own licences.

---

## النسخة العربية — استوديو الإنتاج الإبداعي

استوديو فيديو متكامل لـ **Claude**: موشن جرافيك وإعلانات وفيديو سينمائي بالذكاء الاصطناعي، بـ **HyperFrames** و**Remotion** و**FFmpeg** و**OpenMontage**، مع عناية خاصة بالعربي. مستودع واحد وسبع إضافات، ونفس الأدوات على كل أجهزتك.

### التثبيت

**على حسابك في Claude (لكل الأجهزة):** من [claude.ai](https://claude.ai/customize/plugins) أو تطبيق الكمبيوتر افتح **Plugins ← Add ← Add marketplace**، واكتب `samehfadl01-source/my-claude-setup`، وبعدها ضيف الإضافات اللي محتاجها. هتلاقيها معاك على الويب والكمبيوتر (ويندوز أو ماك) والموبايل والجلسات السحابية. وعشان الإصدارات الجديدة توصل لوحدها، افتح **Add ← Manage marketplaces** وشغّل **Sync automatically** للمستودع ده.

**على جهاز جديد:** سجّل دخول في تطبيق Claude بنفس الحساب وهتلاقي المهارات موجودة. البرامج اللي بتشتغل بيها مش بتيجي معاها، فقول لـ Claude «جهّز الجهاز ده لشغل الفيديو»، وهو هيراجع FFmpeg وNode وGit وPython وينزّل الناقص.

**لـ Claude Code من الـ terminal:**

```text
/plugin install creative-studio --marketplace samehfadl01-source/my-claude-setup
```

**كل حاجة مرة واحدة من الـ terminal** مع OpenMontage (على ويندوز من Git Bash):

```bash
git clone https://github.com/samehfadl01-source/my-claude-setup.git
bash my-claude-setup/install.sh
```

شغّله تاني وقت ما تحب تحدّث. وأي ملف قديم بيستبدله بيتحفظ في `~/.claude/backups/my-claude-setup/`.

### المحتوى

- **`creative-studio`:** مهارات الاستوديو التسعة: نقطة البداية وترتيب الشغل، والإخراج الفني، والحركة والإيقاع، والكاميرا وبرومبتات الفيديو، والصوت والتعليق الصوتي، والموشن العربي، وتجهيز المشاريع، وOpenMontage، وفحص الجودة قبل التسليم.
- **`video-scripting`:** أربع مهارات مختارة من Social Media Skills: الـ hooks، وسكريبت الفيديو القصير، والـ storyboard، وبرومبتات صور Nano Banana.
- **`logo-design`:** تصميم اللوجو من البريف لدليل الهوية، مع مكتبة فيها أكتر من 1400 علامة مصنفة.
- **`hyperframes`:** نسخة طبق الأصل من آخر إصدار رسمي من HeyGen، لأن الربط المباشر بمستودعهم بيوصل لحساب Claude من غير مهارات. فيه مهمة بتدوّر على إصدار جديد كل يوم، وبترندر بيه مشهد عربي، ومبتنشروش غير لو نجح.
- **`remotion`** و**`motion-design`** و**`creative-director`** و**`video-scripting`** و**`logo-design`:** بتتسحب من مستودعات أصحابها الرسمية، وكل مزامنة أو تحديث بيجيب أحدث إصدار.
- **أوصاف المهارات:** Claude Code بيقصّر الأوصاف اللي بيختار منها لما المهارات تكتر. تجهيز الجهاز اللي فوق بيوسّع لها مكان، وكمان `install.sh`. ولو عاوز تعملها بإيدك ضيف `"skillListingBudgetFraction": 0.03` في `~/.claude/settings.json`.
- **أدوات FFmpeg:** مكساج الصوت، وفحص الجودة، والتصدير لكل منصة. بتشتغل من غير Claude كمان، ومتجرّبة على ويندوز وماك ولينكس بعد كل تعديل.
- **`save_tools.py`:** بيحفظ نسخة من كل إضافة ومشروع مفتوح المصدر بيشتغل بيه الاستوديو، كل واحد في ملف zip ومعاهم فهرس، في الفولدر اللي تختاره.

### الخصوصية

المستودع ده عام، ومفيهوش حاجة تخص عميل أو مشروع أو جهاز بعينه. أي هوية أو روابط خاصة بعميل مكانها ملف `CLAUDE.md` بتاع مشروعه، أو ملف `CLAUDE.local.md` جنبه متضاف في `.gitignore`.

**مكتبتك:** احفظ هوياتك وملفات عملائك ومشاريعك السابقة في فولدر واحد فيه ملف `PROJECTS.md`، على Google Drive مثلاً. مهارة `studio` بترجع له قبل أي شغل جديد، أياً كان المشروع المفتوح، وبتحفظ فيه الشغل بعد ما يخلص.
