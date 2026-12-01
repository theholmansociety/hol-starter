#!/usr/bin/env python3
"""Check this folder's setup and show one line per piece: ✓ working, ✗ broken, ○ not set up yet.

Usage (from the folder root, or ask Claude for /setup-check):
    python3 tools/setup_check.py

Checks what a script can see on this Mac: the folder and GitHub, the GitHub sign-in, the key
guard, the private .env, Notion, Python, the browser tool and the Claude app. The Claude app's connectors (Notion,
Gmail, Calendar, Drive) are checked by Claude itself in the setup-check skill.
Never prints a key or token. Standard library only. Exit 0 = nothing broken.
"""

import os
import shutil
import subprocess
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), ".."))
GREEN, RED, GREY, BOLD, OFF = "\033[32m", "\033[31m", "\033[90m", "\033[1m", "\033[0m"
if not sys.stdout.isatty():
    GREEN = RED = GREY = BOLD = OFF = ""

results = []  # (state, name, detail, fix)


def add(state, name, detail="", fix=""):
    results.append((state, name, detail, fix))


def run(*cmd, stdin=None):
    try:
        r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, input=stdin, timeout=60)
        return r.returncode, r.stdout.strip(), r.stderr.strip()
    except (OSError, subprocess.TimeoutExpired) as e:
        return 127, "", str(e)


def tool(name):
    """Find a command even when the app's PATH misses Homebrew."""
    return shutil.which(name) or next(
        (p for p in (f"/opt/homebrew/bin/{name}", f"/usr/local/bin/{name}") if os.path.exists(p)), None)


def check_folder():
    code, remote, _ = run("git", "remote", "get-url", "origin")
    if code != 0:
        add("✗", "Your folder on GitHub", "this folder isn't linked to GitHub",
            "Re-run the Mac setup: bash setup.sh")
        return
    name = remote.rstrip("/").removesuffix(".git").split("github.com")[-1].lstrip(":/")
    add("✓", "Your folder on GitHub", name)
    _, dirty, _ = run("git", "status", "--porcelain")
    run("git", "fetch", "-q", "origin")
    _, ahead, _ = run("git", "rev-list", "--count", "@{u}..HEAD")
    changes = len([l for l in dirty.splitlines() if l.strip()])
    unpushed = int(ahead) if ahead.isdigit() else 0
    if changes or unpushed:
        bits = [f"{changes} changed file(s) not saved"] if changes else []
        bits += [f"{unpushed} save(s) not sent to GitHub"] if unpushed else []
        add("○", "Work backed up", ", ".join(bits), "Run /done to save and back it up")
    else:
        add("✓", "Work backed up", "everything is saved on GitHub")


def check_github():
    gh = tool("gh")
    if not gh:
        add("✗", "GitHub sign-in", "GitHub's tool (gh) isn't installed", "Re-run the Mac setup: bash setup.sh")
        return
    code, _, _ = run(gh, "auth", "status", "-h", "github.com")
    if code != 0:
        add("✗", "GitHub sign-in", "signed out", "In Terminal: gh auth login")
        return
    _, login, _ = run(gh, "api", "user", "--jq", ".login")
    add("✓", "GitHub sign-in", f"signed in as {login}" if login else "signed in")


def check_guard():
    guard = os.path.join(ROOT, "tools", "check_secrets.py")
    settings = os.path.join(ROOT, ".claude", "settings.json")
    if not (os.path.exists(guard) and os.path.exists(settings)):
        add("✗", "Key guard", "tools/check_secrets.py or .claude/settings.json is missing",
            "Ask Claude to restore them from github.com/theholmansociety/hol-starter")
        return
    with open(settings) as f:
        hooked = "check_secrets.py" in f.read()
    fake = "ntn_" + "x" * 40  # built here so this file never holds a key-shaped string
    payload = '{"tool_name":"Write","tool_input":{"file_path":"%s","content":"T = \\"%s\\""}}' % (
        os.path.join(ROOT, ".tmp", "guard_test.py"), fake)
    code, _, _ = run(sys.executable, guard, stdin=payload)
    if hooked and code == 2:
        add("✓", "Key guard", "blocks any file Claude writes that holds a key")
    elif not hooked:
        add("✗", "Key guard", "it isn't switched on in .claude/settings.json", "Ask Claude to add the PreToolUse hook back")
    else:
        add("✗", "Key guard", "it let a test key through", "Ask Claude to restore tools/check_secrets.py from the starter")


def check_env():
    env = os.path.join(ROOT, ".env")
    if not os.path.exists(env):
        add("✗", "Private keys file (.env)", "missing", "In Terminal, in this folder: cp .env.example .env")
        return
    code, _, _ = run("git", "check-ignore", "-q", ".env")
    tracked, _, _ = run("git", "ls-files", "--error-unmatch", ".env")
    if code == 0 and tracked != 0:
        add("✓", "Private keys file (.env)", "present, and never sent to GitHub")
    else:
        add("✗", "Private keys file (.env)", "it could be sent to GitHub", "Ask Claude: make .env ignored by git and untracked")


def check_notion():
    script = os.path.join(ROOT, "tools", "notion", "notion_check.py")
    if not os.path.exists(script):
        add("○", "Notion for building", "not set up yet", "Step 6 of the setup guide")
        return
    code, out, _ = run(sys.executable, script)
    lines = out.splitlines()
    if code == 0:
        root = next((l.split("Root page:", 1)[1].strip() for l in lines if "Root page:" in l), "")
        add("✓", "Notion for building", f"connected, top page: {root}" if root else "connected")
    elif any("NOTION_TOKEN is empty" in l or "No .env" in l for l in lines):
        add("○", "Notion for building", "not set up yet", "Step 6 of the setup guide")
    else:
        first = next((l.lstrip("✗ ").strip() for l in lines if l.startswith("✗")), "the check failed")
        add("✗", "Notion for building", first, "Run: python3 tools/notion/notion_check.py and follow its line")


def check_python():
    add("✓", "Python", "runs the small tools (" + sys.version.split()[0] + ")")


def check_browser():
    """The Playwright browser plugin: switched on here, with Node to run it and Chrome to drive."""
    settings = os.path.join(ROOT, ".claude", "settings.json")
    with open(settings) as f:
        on = "playwright@" in f.read()
    if not tool("npx"):
        add("✗", "Browser tool (Playwright)", "Node isn't installed, so it can't start", "Re-run the Mac setup: bash setup.sh")
    elif not on:
        add("○", "Browser tool (Playwright)", "not switched on in this folder", "Ask Claude to add the playwright plugin to .claude/settings.json")
    elif not (os.path.isdir("/Applications/Google Chrome.app") or os.path.isdir(os.path.expanduser("~/Applications/Google Chrome.app"))):
        add("○", "Browser tool (Playwright)", "Google Chrome isn't installed", "Download it from google.com/chrome")
    else:
        add("✓", "Browser tool (Playwright)", "Node, Chrome and the plugin are in place")


def check_app():
    if os.path.isdir("/Applications/Claude.app") or os.path.isdir(os.path.expanduser("~/Applications/Claude.app")):
        add("✓", "Claude app", "installed")
    else:
        add("✗", "Claude app", "not in Applications", "Download it from claude.com/download")


def main():
    for fn in (check_app, check_github, check_folder, check_guard, check_env, check_python, check_browser, check_notion):
        try:
            fn()
        except Exception as e:  # one broken check never hides the others
            add("✗", fn.__name__.replace("check_", "").title(), f"the check itself failed: {e}")
    colour = {"✓": GREEN, "✗": RED, "○": GREY}
    print(f"\n{BOLD}Your setup{OFF}\n")
    for state, name, detail, fix in results:
        print(f"  {colour[state]}{state}{OFF} {BOLD}{name}{OFF}  {detail}")
        if fix and state != "✓":
            print(f"      → {fix}")
    ok = sum(1 for r in results if r[0] == "✓")
    broken = sum(1 for r in results if r[0] == "✗")
    print(f"\n{ok} of {len(results)} ready" + (f", {broken} to fix" if broken else "") + ".\n")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main())
