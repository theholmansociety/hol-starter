# Your Claude folder

Your own operating system for Claude: instructions, small tools and skills, in a private repo that
only you can see. Made from The HolMan Society's starter.

## Start here

Follow the setup guide you were sent. The short version:

1. **Install the Claude app** (claude.com/download) and sign in.
2. **In Terminal, paste** (put your first name at the end):

   ```bash
   bash <(curl -fsSL https://raw.githubusercontent.com/theholmansociety/hol-starter/main/setup.sh) yourname
   ```

3. **In the Claude app:** click </> (Code) at the top left, then pick the folder `~/yourname-os`.

## What's inside

| Path | What it is |
|---|---|
| `CLAUDE.md` | How Claude works with you. "Who I am" gets filled in on day one |
| `.claude/skills/` | secrets, done, notion-page, google-drive, first-win, setup-check |
| `.claude/settings.json` | Keeps Claude out of your keys, checks every file it writes for one, and switches on the Playwright browser plugin |
| `tools/` | `setup_check.py` (a ✓ for every piece that works), `check_secrets.py` (the key guard), `notion/notion_check.py` (is Notion connected) |
| `workflows/` | connect Notion, connect Google Drive, and `first_wins/` starters |
| `setup.sh` | The Mac check. Re-run any time: `bash ~/yourname-os/setup.sh` |

## Rules that keep it safe

- **Keys live only in `.env`,** which never leaves your Mac. Never paste a key into a chat.
- **`/done`** checks, saves and pushes your work at the end of every session.
