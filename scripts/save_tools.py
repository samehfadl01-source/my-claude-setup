#!/usr/bin/env python3
"""Keeps a copy of every plugin and open-source project the studio uses: one zip each, with an index beside them.

    python3 scripts/save_tools.py "<folder>"               all of them (on Windows: python)
    python3 scripts/save_tools.py "<folder>" OpenMontage   only the ones you name

Run it after adding a tool, or to refresh the copies. What has not changed at its source is not downloaded again,
and when a source is gone its last copy stays. Needs Git.
"""
import datetime
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

# Open-source projects that are not Claude plugins. Add a new one here.
PROJECTS = [
    {
        "name": "OpenMontage",
        "description": "Whole video productions, from brief to delivery.",
        "url": "https://github.com/OpenMontageInc/OpenMontage",
        "license": "AGPL-3.0",
    },
]

INTRO = """# Tools

A copy of every skill and open-source project the studio uses, made by `scripts/save_tools.py` in [{name}]({url}).

- **Nothing runs from here.** Claude gets the skills from the account's plugins, on every computer. Leave the zips packed: unpacked, their skills could load a second time.
- **On a new computer,** sign in to Claude with the same account and ask it to prepare the computer for video work.
- **If a project disappears from the internet,** unpack its zip outside this folder and start from that.

| File | What it is | Licence | Version | Saved |
| :-- | :-- | :-- | :-- | :-- |
"""


def git(*args):
    # Without these two, Git for Windows would change the line endings inside the zip.
    command = ["git", "-c", "core.autocrlf=false", "-c", "core.eol=lf", *args]
    # For a repository that is gone, GitHub asks for a password. Fail instead of waiting for one.
    env = {**os.environ, "GIT_TERMINAL_PROMPT": "0", "GCM_INTERACTIVE": "never"}
    return subprocess.run(command, check=True, stdout=subprocess.PIPE, encoding="utf-8", env=env).stdout.strip()


def read(path):
    return json.loads((REPO / path).read_text(encoding="utf-8"))


def tools():
    """This repository, the plugins it takes from other repositories, and PROJECTS."""
    market = read(".claude-plugin/marketplace.json")
    studio = read("plugins/creative-studio/.claude-plugin/plugin.json")
    own = [plugin.get("displayName", plugin["name"]) for plugin in market["plugins"] if isinstance(plugin["source"], str)]
    yield {
        "name": market["name"],
        "description": f"The studio's own repository, with {' and '.join(own)}.",
        "url": studio["repository"],
        "license": studio["license"],
    }
    for plugin in market["plugins"]:
        if isinstance(plugin["source"], dict):
            yield {**plugin, "url": re.sub(r"\.git$", "", plugin["source"]["url"])}
    yield from PROJECTS


def main():
    for stream in (sys.stdout, sys.stderr):
        # Folder names in any language, also on Windows, and each line as it happens: a big project takes minutes.
        stream.reconfigure(encoding="utf-8", line_buffering=True)
    if sys.argv[1:] in (["-h"], ["--help"]):
        print(__doc__.strip())
        return 0
    if len(sys.argv) < 2 or sys.argv[1].startswith("-"):
        sys.exit("Which folder? See --help")
    folder, only = Path(sys.argv[1]).expanduser(), set(sys.argv[2:])
    everything = list(tools())
    unknown = only - {tool["name"] for tool in everything}
    if unknown:
        sys.exit(f"Not in the list: {', '.join(sorted(unknown))}. It has: {', '.join(t['name'] for t in everything)}")

    folder.mkdir(parents=True, exist_ok=True)
    index = folder / "README.md"
    rows = {}
    if index.exists():
        rows = {m[1]: m[0] for m in re.finditer(r"^\| `([^`]+)\.zip` \|.*$", index.read_text(encoding="utf-8"), re.M)}

    order = [tool["name"] for tool in everything]
    intro = INTRO.format(name=everything[0]["name"], url=everything[0]["url"])
    failed = 0
    for tool in everything:
        name, url = tool["name"], tool["url"]
        target = folder / f"{name}.zip"
        if only and name not in only:
            continue
        try:
            newest = git("ls-remote", url, "HEAD").split()[0]
            if target.exists() and f"/{newest})" in rows.get(name, ""):
                print(f"same     {name}")
                continue
            with tempfile.TemporaryDirectory() as temporary:
                clone, packed = Path(temporary) / "clone", Path(temporary) / target.name
                git("clone", "-q", "--depth", "1", "--bare", url, str(clone))
                # Every file, also those that a project leaves out of its own downloads.
                (clone / "info").mkdir(exist_ok=True)
                (clone / "info" / "attributes").write_text("* -export-ignore -export-subst\n", encoding="utf-8")
                commit, date = git("-C", str(clone), "log", "-1", "--format=%H %cs").split()
                git("-C", str(clone), "archive", "--format=zip", f"--prefix={name}/", "-o", str(packed), "HEAD")
                shutil.copyfile(packed, target)
        except (subprocess.CalledProcessError, IndexError, OSError) as error:
            failed += 1
            print(f"FAILED   {name}: {error}", file=sys.stderr)
            continue
        rows[name] = (
            f"| `{name}.zip` | [{tool.get('displayName', name)}]({url}): {tool['description']} | {tool['license']} "
            f"| [{date}]({url}/tree/{commit}) | {datetime.date.today()} |"
        )
        # The index is written after each one, so a run that is stopped halfway can go on from there.
        table = sorted(rows, key=lambda row: (order.index(row) if row in order else len(order), row))
        with index.open("w", encoding="utf-8", newline="\n") as file:
            file.write(intro + "".join(rows[row] + "\n" for row in table))
        print(f"saved    {name}, {date}, {target.stat().st_size / 1e6:.2f} MB")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
