---
name: secrets
description: "Load whenever a secret, API key, token, password or credential has to be ADDED, ROTATED or RETIRED in this folder. Owns the one safe path: Claude writes the empty KEY= line and the schema, opens the file on the owner's screen, the owner pastes the value themself, and nothing ever passes through chat. Triggers on: add the key, new API key, paste the token, where do I put the secret, connect Notion, connect Google, rotate the key, .env, .env.example, .mcp.json, credentials, the key expires, remove the integration."
---

# /secrets

**A secret never passes through chat.** The owner never pastes it to Claude, and Claude never prints it,
writes it into a commit, a Notion page, a workflow or a message. Claude prepares the empty slot,
The owner fills it, and the file stays off GitHub.

## Where secrets live

- **`.env`:** the only home for secret values. Gitignored, never committed, never read by Claude.
- **`.env.example`:** committed. Every key NAME with one comment line on what it is for, where it
  came from and when it expires. Never a value.
- **`.mcp.json`:** gitignored. Only when a connection needs a literal token in its config.
- **Not secrets, but still kept in `.env`:** Notion page and database ids, Google folder ids. Code
  reads them from `.env`; they are never typed into a script.

## Adding a secret

1. **Name it in the schema first.** Add the key to `.env.example` under the right section:

   ```
   # What it is · where to get it · which tool uses it · expires YYYY-MM-DD (if it does)
   KEY_NAME=
   ```

2. **Add the empty slot to `.env`.** If `.env` does not exist, run `cp .env.example .env`. If it
   does, append the one `KEY_NAME=` line. Never overwrite an existing `.env`.
3. **Open the file on their screen.** Finder hides dot files, so never tell them to find it in Finder.
   From the folder root, run:

   ```bash
   open -e .env
   ```

   Then tell them exactly: *"TextEdit is open. Find the line `KEY_NAME=` (line N). Paste your key
   right after the `=`, with no spaces and no quotes. Press Cmd + S, then close TextEdit."*
4. **Confirm it is filled without reading it.** This prints `1` when the line has a value:

   ```bash
   grep -c "^KEY_NAME=." .env
   ```

   Never `cat .env`, never print the line, never echo the value.
5. **Test the connection** with the tool that uses it (for Notion: `python3 tools/notion/notion_check.py`).
6. **If it expires:** write the date in its `.env.example` comment and tell the owner to set a reminder
   two weeks before it, with the rotate steps below in the reminder.

## Rotating a key

Make the new key at the provider → paste it into the SAME `KEY_NAME=` line (steps 3 to 4) → test a
real call → delete the old key at the provider → move the expiry date in `.env.example`.

## Removing a connection

Remove its keys from `.env`, `.env.example` and `.mcp.json` in the same change as the code that
used them. A dead key left in place is the one that leaks.

## The guard

- **`tools/check_secrets.py` runs before every file write** (`.claude/settings.json` hook). It blocks
  any file that contains a value from `.env` or a key-shaped string (Notion, Google, GitHub,
  Anthropic, OpenAI, Stripe, AWS, Slack). Never route around it. If it blocks, the value belongs in
  `.env` and the code reads it from there.
- **Claude is denied reading `.env`** in `.claude/settings.json`. That is on purpose.

## What Claude never does

- Ask for a secret in chat, even "just this once". If the owner pastes one anyway: do not repeat it,
  tell them to rotate that key (it is now in the chat history), and set up the new one through `.env`.
- Print, log or quote any `.env` value.
- Write a token into code as a "fallback".
- Put a secret in Notion or Google Drive. Those can hold key NAMES and what they are for, never values.
