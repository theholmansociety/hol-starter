#!/bin/bash
# setup.sh: get this Mac ready for Claude, GitHub and your own folder, in one paste.
#
# First time (Terminal):
#   bash <(curl -fsSL https://raw.githubusercontent.com/theholmansociety/hol-starter/main/setup.sh) yourname
# GitHub not letting you sign in yet? Add --later-github: your folder is made on this Mac only,
# and running the command again without it, once GitHub works, puts the folder on GitHub.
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
LATER_GITHUB=""
ARGS=""
for a in "$@"; do
  case "$a" in --later-github) LATER_GITHUB=1 ;; *) ARGS="$ARGS $a" ;; esac
done
set -- $ARGS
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
GH_OK=1
if ! gh auth status -h github.com >/dev/null 2>&1; then
  if [ -n "$LATER_GITHUB" ]; then
    GH_OK=""
    printf '  \033[90m○\033[0m %s\n' "Skipped for now (--later-github)."
    note "When GitHub lets you sign in, paste the same command without --later-github."
  else
    note "Signing in to GitHub. Steps:"
    note "  1. Copy the 8-character code it shows (like ABCD-1234)."
    note "  2. Press Return. Your browser opens on GitHub."
    note "  3. Paste the code, click Continue, then Authorize."
    note "  If it asks 'Authenticate Git with your GitHub credentials?', press Return (Yes)."
    gh auth login -h github.com -p https -w </dev/tty || stop "GitHub sign-in didn't finish." "Make sure you have a GitHub account (github.com/signup), then re-run. If GitHub says too many attempts, add --later-github to the end of the command to carry on without it."
  fi
fi
if [ -n "$GH_OK" ]; then
  LOGIN="$(gh api user --jq .login 2>/dev/null)"
  [ -n "$LOGIN" ] || stop "Signed in, but GitHub didn't answer." "Check the internet connection and re-run. If it repeats: gh auth logout, then re-run."
  gh auth setup-git >/dev/null 2>&1
  ok "Signed in to GitHub as $LOGIN"
fi

# ── 5 · Your git name ────────────────────────────────────────
step "5 · Your name on saved work"
if [ -n "$GH_OK" ]; then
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
else
  printf '  \033[90m○\033[0m %s\n' "Set once GitHub is connected."
fi

# ── 6 · Your private folder ──────────────────────────────────
step "6 · Your folder: ~/$REPO"
if [ -d "$DIR/.git" ] && [ -n "$GH_OK" ] && ! git -C "$DIR" remote get-url origin >/dev/null 2>&1; then
  # Made earlier with --later-github: put it on GitHub now, and drop the stand-in name.
  note "Putting your folder on GitHub as a private repo..."
  git -C "$DIR" config --unset user.name >/dev/null 2>&1; git -C "$DIR" config --unset user.email >/dev/null 2>&1
  git -C "$DIR" add -A >/dev/null 2>&1
  git -C "$DIR" rev-parse HEAD >/dev/null 2>&1 || git -C "$DIR" commit -q -m "Start from the Hol starter" >/dev/null 2>&1
  git -C "$DIR" diff --cached --quiet || git -C "$DIR" commit -q -m "Work saved before GitHub was connected" >/dev/null 2>&1
  if gh repo view "$LOGIN/$REPO" >/dev/null 2>&1; then
    stop "A $REPO repo is already on your GitHub." "Ask whoever sent you this guide before going on, so nothing gets overwritten."
  fi
  gh repo create "$REPO" --private --source "$DIR" --remote origin --push >/dev/null || stop "GitHub didn't take the folder." "Re-run in a minute. If it repeats, copy the error above to whoever sent you this guide."
  ok "~/$REPO is on GitHub now (private, $LOGIN/$REPO)"
elif [ -d "$DIR/.git" ]; then
  if git -C "$DIR" remote get-url origin >/dev/null 2>&1; then ok "~/$REPO is already here"
  else ok "~/$REPO is on this Mac (not on GitHub yet)"; fi
elif [ -e "$DIR" ]; then
  stop "~/$REPO exists but isn't a GitHub folder." "Rename it in Finder (e.g. add 'old' to the end), then re-run."
elif [ -z "$GH_OK" ]; then
  note "Making your folder on this Mac from the starter (GitHub comes later)..."
  mkdir -p "$DIR" && curl -fsSL "https://codeload.github.com/$TEMPLATE/tar.gz/refs/heads/main" | tar -xz --strip-components=1 -C "$DIR" \
    || { rm -rf "$DIR"; stop "The starter didn't download." "Check the internet connection and re-run."; }
  git -C "$DIR" init -q -b main >/dev/null 2>&1 || git -C "$DIR" init -q >/dev/null 2>&1
  [ -f "$DIR/CLAUDE.md" ] || stop "The starter downloaded empty." "Re-run in a minute."
  # A stand-in name for saved work until GitHub sets the real one (removed when the folder goes on GitHub).
  [ -n "$(git config --global user.name)" ] || git -C "$DIR" config user.name "$NAME"
  [ -n "$(git config --global user.email)" ] || git -C "$DIR" config user.email "$NAME@this-mac.local"
  git -C "$DIR" add -A >/dev/null 2>&1 && git -C "$DIR" commit -q -m "Start from the Hol starter" >/dev/null 2>&1
  ok "~/$REPO is ready on this Mac (it goes on GitHub when you re-run without --later-github)"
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

if [ -z "$GH_OK" ]; then
  printf '\n\033[32m\033[1mAll set on this Mac.\033[0m GitHub is still to connect: paste the same command without --later-github once it lets you sign in.\n'
else
  printf '\n\033[32m\033[1mAll set.\033[0m\n'
fi
printf 'Opening the Claude app now. In it: click </> (Code) at the top left, then pick the folder %s, then go back to your guide.\n\n' "~/$REPO"
[ -n "$HOL_SETUP_NO_OPEN" ] || open -a Claude >/dev/null 2>&1 || true
