#!/bin/bash
# setup.sh: get this Mac ready for Claude, GitHub and your own folder, in one paste.
#
# First time (Terminal):
#   bash <(curl -fsSL https://raw.githubusercontent.com/theholmansociety/hol-starter/main/setup.sh) yourname
# Any time after (checks everything again, fixes what's missing):
#   bash ~/yourname-os/setup.sh
#
# It checks, in order: macOS, GitHub's tool (gh, via Homebrew if missing), git, your GitHub sign-in, your git name,
# your private folder (~/yourname-os, made from the starter), your .env file, Python, Node and Chrome
# (for the Playwright browser tool), the Claude app.
# Safe to re-run: anything already done is skipped. It never prints a password or token.
# Written for macOS's built-in bash 3.2.

TEMPLATE="theholmansociety/hol-starter"
ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$1"; }
note() { printf '    %s\n' "$1"; }
step() { printf '\n\033[1m%s\033[0m\n' "$1"; }
stop() { bad "$1"; [ -n "$2" ] && note "$2"; printf '\nFix that, then paste the same command again. It picks up where it stopped.\n\n'; exit 1; }

printf '\n\033[1mSetting up this Mac\033[0m  (re-run any time, it skips what is done)\n'

# ── 1 · macOS ────────────────────────────────────────────────
step "1 · This Mac"
[ "$(uname -s)" = "Darwin" ] || stop "This script is for a Mac." "On Windows or Linux, ask whoever sent you this guide."
ok "macOS $(sw_vers -productVersion 2>/dev/null) on $(uname -m)"

# ── Your name, which names your folder ───────────────────────
NAME="$1"
if [ -z "$NAME" ]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
  case "$here" in "$HOME"/*-os) NAME="$(basename "$here")"; NAME="${NAME%-os}";; esac
fi
if [ -z "$NAME" ]; then
  printf '\nYour first name (it names your folder, e.g. alex → ~/alex-os): '
  read -r NAME </dev/tty
fi
NAME="$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//; s/-*$//')"
NAME="${NAME%-os}"
[ -n "$NAME" ] || stop "No name given." "Add your first name at the end of the command, e.g. ... setup.sh) alex"
REPO="${NAME}-os"
DIR="$HOME/$REPO"

# ── 2 · GitHub's tool (gh), through Homebrew if it's missing ──
step "2 · gh (GitHub's tool) and Homebrew"
find_brew() { BREW=""; for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && BREW="$b" && return; done; }
ensure_brew() {
  [ -n "$BREW" ] && return
  note "Installing Homebrew first (it installs the other tools). It asks for your Mac login password: type it and press Return."
  note "Nothing shows while you type the password. That's normal. It takes 2 to 10 minutes."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
  find_brew
  [ -n "$BREW" ] || stop "Homebrew didn't finish installing." "Scroll up for the red error. Most often: the password was wrong, or the Mac needs an update (Apple menu → System Settings → General → Software Update)."
  eval "$("$BREW" shellenv)"
  remember_brew
}
remember_brew() {
  LINE="eval \"\$($BREW shellenv)\""
  if ! grep -qsF "$LINE" "$HOME/.zprofile"; then
    printf '\n%s\n' "$LINE" >> "$HOME/.zprofile"
    note "Added Homebrew to ~/.zprofile so new Terminal windows find it."
  fi
}
find_brew
[ -n "$BREW" ] && eval "$("$BREW" shellenv)"
if ! command -v gh >/dev/null 2>&1; then
  ensure_brew
  note "Installing gh..."
  "$BREW" install gh >/dev/null || stop "gh didn't install." "Run: brew install gh   and read the error it shows."
fi
if [ -n "$BREW" ]; then
  remember_brew
  ok "Homebrew $("$BREW" --version | head -1 | awk '{print $2}')"
fi
ok "gh $(gh --version | head -1 | awk '{print $3}')"

# ── 3 · git ──────────────────────────────────────────────────
step "3 · git (saves and syncs your work)"
git --version >/dev/null 2>&1 || stop "git isn't working." "Run: xcode-select --install   then click Install in the window that opens, wait for it to finish, and re-run this."
ok "$(git --version)"

# ── 4 · GitHub sign-in ───────────────────────────────────────
step "4 · Your GitHub sign-in"
if ! gh auth status -h github.com >/dev/null 2>&1; then
  note "Signing in to GitHub. Steps:"
  note "  1. Copy the 8-character code it shows (like ABCD-1234)."
  note "  2. Press Return. Your browser opens on GitHub."
  note "  3. Paste the code, click Continue, then Authorize."
  note "  If it asks 'Authenticate Git with your GitHub credentials?', press Return (Yes)."
  gh auth login -h github.com -p https -w </dev/tty || stop "GitHub sign-in didn't finish." "Make sure you have a GitHub account (github.com/signup), then re-run."
fi
LOGIN="$(gh api user --jq .login 2>/dev/null)"
[ -n "$LOGIN" ] || stop "Signed in, but GitHub didn't answer." "Check the internet connection and re-run. If it repeats: gh auth logout, then re-run."
gh auth setup-git >/dev/null 2>&1
ok "Signed in to GitHub as $LOGIN"

# ── 5 · Your git name ────────────────────────────────────────
step "5 · Your name on saved work"
if [ -z "$(git config --global user.name)" ]; then
  GHNAME="$(gh api user --jq '.name // empty' 2>/dev/null)"
  git config --global user.name "${GHNAME:-$LOGIN}"
fi
if [ -z "$(git config --global user.email)" ]; then
  ID="$(gh api user --jq .id 2>/dev/null)"
  git config --global user.email "${ID}+${LOGIN}@users.noreply.github.com"
  note "Using GitHub's private email for saved work, so your real email stays hidden."
fi
ok "Saved work is signed as $(git config --global user.name)"

# ── 6 · Your private folder ──────────────────────────────────
step "6 · Your folder: ~/$REPO"
if [ -d "$DIR/.git" ]; then
  ok "~/$REPO is already here"
elif [ -e "$DIR" ]; then
  stop "~/$REPO exists but isn't a GitHub folder." "Rename it in Finder (e.g. add 'old' to the end), then re-run."
else
  if gh repo view "$LOGIN/$REPO" >/dev/null 2>&1; then
    note "Your $REPO repo is already on GitHub. Downloading it..."
  else
    note "Making your private $REPO repo on GitHub from the starter..."
    gh repo create "$REPO" --template "$TEMPLATE" --private >/dev/null || stop "GitHub didn't create the repo." "Re-run in a minute. If it repeats, copy the error above to whoever sent you this guide."
  fi
  # A repo made from a template fills in a few seconds later, so wait for it.
  tries=0
  until (cd "$HOME" && gh repo clone "$LOGIN/$REPO" "$DIR" >/dev/null 2>&1) && [ -f "$DIR/CLAUDE.md" ]; do
    rm -rf "$DIR"; tries=$((tries + 1))
    [ $tries -ge 10 ] && stop "The repo was made but wouldn't download." "Wait a minute and re-run."
    sleep 3
  done
  ok "~/$REPO is ready (private, on GitHub as $LOGIN/$REPO)"
fi
if [ -f "$DIR/.env.example" ] && [ ! -f "$DIR/.env" ]; then
  cp "$DIR/.env.example" "$DIR/.env"
  note "Made your .env file (where your keys go; it never leaves this Mac)."
fi
[ -f "$DIR/.env" ] && ok ".env is in place"

# ── 7 · Python ───────────────────────────────────────────────
step "7 · Python (runs the small tools)"
if command -v python3 >/dev/null 2>&1 && python3 -c 'import sys' >/dev/null 2>&1; then
  ok "$(python3 --version)"
else
  stop "python3 isn't working." "Run: xcode-select --install   then re-run this."
fi

# ── 8 · Node and Chrome, for the browser tool (Playwright) ───
step "8 · Node and Chrome (let Claude use websites)"
if ! command -v npx >/dev/null 2>&1; then
  ensure_brew
  note "Installing Node (runs the browser tool)..."
  "$BREW" install node >/dev/null || stop "Node didn't install." "Run: brew install node   and read the error it shows."
fi
ok "Node $(node --version 2>/dev/null)"
if [ -d "/Applications/Google Chrome.app" ] || [ -d "$HOME/Applications/Google Chrome.app" ]; then
  ok "Google Chrome is installed (the browser tool drives its own copy, never your windows)"
else
  printf '  \033[90m○\033[0m %s\n' "Google Chrome isn't installed. The browser tool needs it."
  note "Download it from google.com/chrome and drag it to Applications. Everything else works without it."
fi

# ── 9 · The Claude app ───────────────────────────────────────
step "9 · The Claude app"
if [ -d "/Applications/Claude.app" ] || [ -d "$HOME/Applications/Claude.app" ]; then
  ok "Claude is installed"
else
  bad "The Claude app isn't installed yet."
  note "Download it from claude.com/download, drag it to Applications, open it and sign in."
  note "Then re-run this to finish the check."
  exit 1
fi

printf '\n\033[32m\033[1mAll set.\033[0m\n'
printf 'Opening the Claude app now. In it: Code (top) → choose the folder %s, then go back to your guide.\n\n' "~/$REPO"
[ -n "$HOL_SETUP_NO_OPEN" ] || open -a Claude >/dev/null 2>&1 || true
