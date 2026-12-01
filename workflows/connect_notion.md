# Connect Notion

**Goal:** Claude can read and build in your Notion two ways: in conversation (the Notion connector)
and through scripts in `tools/notion/` (the integration token).

**Inputs:** your Notion account, signed in. About 10 minutes.
**Tools:** the secrets skill, `tools/notion/notion_check.py`.
**Done when:** `python3 tools/notion/notion_check.py` ends with `Connected.` and Claude can read a
Notion page in a session.

## Part A · The Notion connector (Claude talks to Notion in a session)

1. **In the Claude desktop app:** Settings → Customize → Connectors → Notion → **Connect**. Notion opens in the browser.
2. **Approve it** and pick the pages Claude may use (or all of them).
3. **Check:** start a new session in this folder and ask "List my top-level Notion pages." Claude
   should name them.

Use it for: reading pages, moving pages, adding content at the top of a page. The API can't do those
last two (see the notion-page skill).

## Part B · The integration token (scripts build pages, databases and charts)

1. **Make the integration.** Go to notion.so/profile/integrations, click **New integration**.
   - **Name:** `Claude` · **Workspace:** yours · **Type:** Internal · click **Save**.
   - **Capabilities:** Read content, Update content, Insert content. User info: without email.
2. **Make the top page.** In Notion, create one page that everything Claude builds goes under. You
   name it.
3. **Share that page with the integration.** On the page: **•••** (top right) → **More** →
   **Connections** → **Add connection** → pick `Claude` → **Confirm**. Every page under it is shared too.
4. **Put the token in `.env`** with the secrets skill. Key: `NOTION_TOKEN`. Copy the **Internal
   Integration Secret** from the integration's Configuration tab and paste it in TextEdit yourself.
5. **Put the top page's link in `.env`.** Key: `NOTION_ROOT_PAGE`. On the page: **Share** → **Copy
   link**, and paste the whole link after the `=`. The tools pull the page id out of it.
6. **Check:**

   ```bash
   python3 tools/notion/notion_check.py
   ```

   It must end with `Connected.` Each `✗` line says what to fix.

## Edge cases

- **"The integration can see no pages":** step 3 was skipped, or done on a different page.
- **401:** the token was copied wrong or regenerated. Copy it again and re-paste (secrets skill).
- **"doesn't hold a Notion page link or id":** the link was cut short. Copy it again from Share.
- **A page Claude made is missing:** it was created under a page the integration can't see. Every
  build goes under `NOTION_ROOT_PAGE`.
- **The token never expires** but can be regenerated in the integration's settings. If it is ever
  shown in a chat, regenerate it and re-paste.

## Lessons

<!-- Add one line here each time something goes wrong and gets fixed. -->
