# Prepare a computer for video work

Check what is there, tell the user what is missing and what it is for, and install only that.

| Check | Needed for |
| :-- | :-- |
| `ffmpeg -version` | Sound, checks, exports, HyperFrames |
| `node --version`: 22 or newer | HyperFrames, Remotion, OpenMontage |
| `git --version` | OpenMontage. On Windows also Git Bash, which runs the studio's scripts |
| `python --version` (`python3` on a Mac): 3.10 to 3.13 | Word timestamps, OpenMontage |

## Windows

In PowerShell, only the lines that are missing. Windows may ask the user to allow an installer.

```powershell
winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements
winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
winget install -e --id Git.Git --accept-source-agreements --accept-package-agreements
winget install -e --id Python.Python.3.12 --accept-source-agreements --accept-package-agreements
```

Then the user quits Claude from its icon beside the clock and opens it again: programs that were already open do not see the new tools.

Run the studio's `.sh` scripts with the Bash tool, which is Git Bash there, never in PowerShell. This FFmpeg is a full build, so it can also burn Arabic captions in.

## Mac

```bash
brew install ffmpeg node git python@3.12
```

Without Homebrew, start with https://brew.sh. This FFmpeg cannot burn captions in: `rtl-motion`, section 5, says what to add when that is needed.

## Room for the skills

Claude picks a skill by its description. When many are installed, Claude Code shortens most of the descriptions. Add this line to `~/.claude/settings.json` (on Windows `C:\Users\<name>\.claude\settings.json`) and keep everything else in the file. It counts from the next session.

```json
"skillListingBudgetFraction": 0.03
```

## Prove it works

Make a two-second clip and run the `video-qa` script on it. "No audio stream" is the one warning to expect:

```bash
ffmpeg -y -v error -f lavfi -i testsrc2=s=1080x1920:r=30:d=2 -vf setparams=colorspace=bt709:range=tv -pix_fmt yuv420p -movflags +faststart test.mp4
```
