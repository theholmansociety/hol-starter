---
name: notion-page
description: "Load BEFORE creating or editing any Notion page or database, or writing code that builds Notion blocks. Holds the owner's Notion rules (every row has a filled page, detail in the body, everything under the root page, found by id, placed where it belongs, their own edits are the spec) and the Notion API gotchas that cost real work. Triggers on: Notion, add to Notion, Notion page, Notion database, dashboard, page body, property, build blocks, move a page, cover, chart."
---

# /notion-page

Rules for anything that lands in the owner's Notion. Connection setup: `workflows/connect_notion.md`.

## Where things go

- **Everything Claude builds lives under `NOTION_ROOT_PAGE`** (id in `.env`), in the section it
  belongs to. Never directly in the workspace, never under a page the integration can't see.
- **Find pages and databases by id, never by title.** Ids live in `.env`. Two pages can share a
  title, and a title search returns whichever one Notion finds first.
- **A new page or database gets its id added to `.env`** (name and purpose in `.env.example`), the
  same day it is made.

## How a page reads

- **Text must wrap.** A long value in a property gets cut off. Properties hold short values
  (status, date, number, a name). Explanations and lists go in the **page body**.
- **Every database row has a filled page.** When Claude creates a row, it writes the body in the
  same step: never a title and properties alone. A row with nothing inside is unfinished.
- **The shape of a page:** a 📌 callout with the one-line point, then `##` headings with short
  bullets. No paragraph over two sentences.
- **Facts only.** Nothing invented to fill a heading. A heading with nothing true under it is dropped.
- **Full width,** and a cover on every main page.
- **Don't double the emoji.** If the page icon is 📖, the title is `Field Notes`, not `📖 Field Notes`.

## Placement is part of the work

The API makes the top and bottom easy, so blocks end up there by accident. Instead:

1. **Find the section that already does that job and join it.** A new link joins the existing list
   of links. A new number joins the existing row of numbers.
2. **Match the blocks next to it exactly.** Read one and copy its shape.
3. **Invent a new position only when nothing fits,** and say where and why.

## The owner's edits are the spec

- **Before rebuilding a page the owner has touched, read the live page first** and keep their changes.
  They tune the page by hand against what they see; a rebuild that undoes it is a bug.
- **A script that rewrites a page rewrites only the part it owns.** Never wipe and redraw a whole
  page the owner also edits.

## API gotchas (each one cost real work)

- **Basics:** base `https://api.notion.com/v1`, header `Notion-Version: 2022-06-28`, token from
  `NOTION_TOKEN` in `.env`.
- **Always check the response status.** A loop that ignores it can print "10 updated" over ten
  failures. The proof is reading the page back.
- **You can't add a block at the TOP of a page by API.** Appends go to the bottom, and `after` only
  places after a block. Use the Notion connector's insert at start instead.
- **You can't MOVE a page by API.** The call returns success and moves nothing. Use the Notion
  connector's move pages, then re-read the parent to confirm.
- **Changing a heading's colour needs its text sent back too.** A colour-only update is rejected.
  Send the block's own `rich_text` unchanged with the new colour.
- **A wrong cover image link still "succeeds".** Notion saves it without checking. Open the page to
  confirm it shows.
- **`0` is a real value.** Never treat 0, an empty box or an unchecked checkbox as missing. Check
  for "is None" instead.
- **Reading a page's blocks returns 100 at most.** Page through the rest, or the bottom of the page
  looks missing.
- **`collection://…` ids from page text are not API ids.** Get the database, then use
  `data_sources[0].id`.

## Before calling a Notion build done

- **Open the page a person would open** and confirm it reads right, not just that the API said 200.
- **Every new row has a filled page,** every new id is in `.env`.
