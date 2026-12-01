# Connect Google Drive

**Goal:** when you ask, Claude can find, read, create and file documents in your Google Drive. Drive
is not a copy of this folder; GitHub is the backup. A document goes to Drive only when you ask.

**Inputs:** your Google account, signed in. About 5 minutes. Free.
**Tools:** the Google Drive, Google Docs and Google Sheets connectors (and Gmail and Google Calendar
if you want them). No keys, no Google Cloud project, no admin rights needed.
**Done when:** in a new session, Claude can find your most recent Google Doc by name.

## Steps

1. **In the Claude desktop app:** Settings → Customize → Connectors.
2. **Connect each one you want,** signing in with Google and clicking **Allow** each time:
   - **Google Drive:** find, read, create and organize files.
   - **Google Docs** and **Google Sheets:** edit a Doc or Sheet in place after it exists.
   - **Gmail** and **Google Calendar** (optional): read mail, draft replies, see your calendar.
3. **Check:** start a new session in this folder and ask "Find my most recent Google Doc." Claude
   should name it.

## What it can and can't do

- **Can:** search, read, create Docs, Sheets and Slides from content, upload a file, rename, move into
  a folder, trash.
- **Drive alone can't edit a file after making it.** That's what the Docs and Sheets connectors are for.
- **Work or school Google account:** if a connector says your organization blocked it, your admin has
  to allow Claude. Use a personal Google account for now, or ask the admin.

## Edge cases

- **Claude says it has no Drive tools:** the connector is off for this session. Settings → Customize → Connectors,
  check it's connected, then start a new session.
- **"Access blocked" at sign-in:** the account is managed by an organization. See the note above.

## Lessons

<!-- Add one line here each time something goes wrong and gets fixed. -->
