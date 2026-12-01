---
name: setup-check
description: "Load when the owner asks whether their setup works, or after any setup step: 'check my setup', 'is everything connected', 'what's not working', 'green ticks', /setup-check. Runs tools/setup_check.py for what a script can see (GitHub, the key guard, .env, Notion, Python, the Claude app), then tests each Claude app connector with one small read, and shows one line per piece: ✓ working, ✗ broken with its fix, ○ not set up yet. Triggers on: setup check, check my setup, is it connected, did it work, health check."
---

# /setup-check

One answer: a list of everything this folder relies on, each with a ✓, ✗ or ○.

## 1 · Run the script

```bash
python3 tools/setup_check.py
```

Read every line. It never prints a key.

## 2 · Test each connector with one small read

For each connector this session has, make one read and look only at whether it worked. Never
quote what comes back (no email subjects, no event names, no file names): counts only.

| Connector | The read | ✓ when |
|---|---|---|
| Notion | search for any page, 1 result | a page comes back |
| Gmail | search the inbox, 1 result | a message comes back |
| Google Calendar | list the next event | the call answers (an empty calendar is still ✓) |
| Google Drive | search for any file, 1 result | the call answers |
| Playwright browser | open https://example.com and read the page title | the title reads "Example Domain" |

- **No tools for one in this session:** ○ "not connected", fix: Claude app → Settings → Customize → Connectors → Connect, then a new session.
  For Playwright the fix is: quit and reopen the Claude app, open this folder, and accept the plugin when asked.
- **The call errors:** ✗ with the error in plain words, fix: Settings → Customize → Connectors → that connector → reconnect.

## 3 · Show the result

One list, the script's lines first, then the connectors:

```
✓ Claude app            installed
✓ GitHub sign-in        signed in as <login>
○ Notion for building   not set up yet → step 6 of the setup guide
✓ Gmail connector       answers
```

End with one line: "N of M ready." and the single next thing to do (the first ✗, else the first ○,
else "Everything works.").

## Rules

- **Fix nothing on your own.** Show the list; fix a ✗ only when the owner says so.
- **Never print a key, token or `.env` line,** and never quote personal data a connector returns.
