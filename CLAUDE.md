# my-claude-setup

The skills and tools of a one-person video studio. The owner starts sessions from here whatever the job is, so first see which one it is:

- **A video, design or client job:** start with the `studio` skill, and build outside this folder: on the owner's computer when one is attached. This repository is public, and nothing in it belongs to one client, project or computer.
- **A new tool, or a change to this repository:** below.

The owner's private rules, and the place of the studio's library, are in `~/.claude/rules/`. They never go in here.

## A new tool, skill or open-source project

1. **Look first:** its licence, its last release, what it adds, and what it would double. When something here does the job already, say so and stop.
2. **Add it here.**
   - A Claude plugin or skill gets an entry in `.claude-plugin/marketplace.json` that points at its maker's repository, so updates come by themselves, and its name in the list in `install.sh`. Do not paste a copy. `plugins/hyperframes` is one only because a link to HeyGen's repository reaches Claude accounts without its skills.
   - Anything else, such as a program or a library, gets an entry in `PROJECTS` in `scripts/save_tools.py`, its installation on Windows and Mac in `plugins/creative-studio/skills/studio/references/new-computer.md`, and a line in the skill that should use it.
   - Both get a line in `README.md`, in English and in Arabic.
3. **Try it for real:** make something small with it, with Arabic text if it puts text on screen.
4. **Test and publish,** as below.
5. **Bring it to the computers.** A plugin is added once, in Claude under **Plugins**, and the account brings it to every computer. A program is installed on each one.
6. **Copy it to the library,** on a computer that has it: `python3 scripts/save_tools.py "<library>/08 Tools"`.

## Test and publish

- `bash scripts/test.sh` and `claude plugin validate .` before a push. GitHub runs the same on Windows, macOS and Linux after it: wait for the result.
- Claude accounts read `main`. A change arrives in a few minutes to two hours. **Plugins > Add > Manage marketplaces > Check for updates** brings it at once.
- `creative-studio` has no version number, so every commit is a new version of it.
- `update-hyperframes.yml` starts from Dependabot's daily check, because GitHub's own `schedule` never started a run in this repository. To start it by hand: **Actions > Update HyperFrames > Run workflow**.
