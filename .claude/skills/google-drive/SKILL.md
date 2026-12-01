---
name: google-drive
description: "Load when the owner asks to put a document into Google Drive or find one there: 'put this in Drive', 'save this sheet to my Work folder', 'make this a Google Doc', 'upload to Drive', 'find my file in Drive', 'edit my Google Sheet'. Drive is NOT a copy of this folder: a document goes up only when asked, into the folder named. Everything runs through the Google Drive, Docs and Sheets connectors; there is no script and no key. Triggers on: Google Drive, Drive, Google Doc, Google Sheet, Google Slides, upload, put it in my folder, share the file."
---

# /google-drive

Setup: `workflows/connect_google_drive.md`.

## What Drive is for here

- **Drive is where the owner keeps documents they work with or share.** It is not a backup and not
  a second copy of this folder; GitHub is the backup.
- **A document goes to Drive only when asked,** into the folder named. Never push on your own.

## Which connector

| Job | Use |
|---|---|
| Find or read a file in Drive | **Google Drive** connector: search, then read |
| Make a new Doc, Sheet or Slides from content here | **Google Drive** connector: create the file with the content, converted to the Google type |
| Change a Doc or Sheet that already exists | **Google Docs** or **Google Sheets** connector |
| Put it in a folder, rename it | **Google Drive** connector |

## How a push goes

1. **Confirm the folder.** If none was named, ask which. Search Drive for it by name; if two match or
   none does, ask before creating a new one (a typo makes a stray folder).
2. **Create the file** in that folder, as the Google type when it is meant to be edited in Drive.
3. **Confirm it landed:** search for it, then give the owner its name, folder and link.

## Rules

- **Never delete in Drive** unless asked for that exact file; trash, never permanent delete.
- **Never upload secrets:** nothing from `.env`, `.mcp.json` or `.tmp/`.
- **Working files stay here.** Drafts and data stay in this folder; only the finished document goes up.
- **No connector tools in the session?** Settings → Customize → Connectors, check Google Drive is connected, start
  a new session. Never fall back to a script that needs a Google Cloud project.
