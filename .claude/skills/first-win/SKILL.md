---
name: first-win
description: "Load when the owner is picking or building their first real workflow, or asks 'what should I build first', 'what can you do for me', 'set up my first workflow', 'track my emails in Notion', 'plan my week', 'file my documents'. Offers the ready-made starters in workflows/first_wins/, picks one from a real pain the owner names, adapts it to their words, builds it, and runs it once with them. Triggers on: first win, first workflow, what should I build, starter, tracker, get started."
---

# /first-win

The first build should fix something that annoys the owner this week, not something generic. A
real pain beats an interview.

## How it goes

1. **Read `CLAUDE.md` → Who I am.** Don't re-ask anything already there.
2. **Ask one question:** "What's one thing you do every week that takes too long, or that you keep
   dropping?" Ask one follow-up if the answer is vague.
3. **Match it to a starter** in `workflows/first_wins/`:

   | If they say... | Starter |
   |---|---|
   | "I lose track of emails about X" (applications, orders, work requests, invoices) | `gmail_to_notion_tracker.md` |
   | "My week is a mess", "I forget what's next" | `weekly_plan_page.md` |
   | "My documents are everywhere" | `drive_doc_filer.md` |

   **No match:** write a new workflow the same shape (goal, inputs, steps, edge cases, lessons) and
   ask before saving it.
4. **Adapt it:** copy the starter to `workflows/<their_job>.md`, put their words in (what to track,
   which fields, which folder). Show them the plan in 5 bullets. Build nothing before their yes.
5. **Build it and run it once together.** Check the result in Notion or Drive with them.
6. **Add a skills-table row** in `CLAUDE.md` if it will run by name ("update my tracker").
7. **Then `/done`.**

## Rules

- **One workflow, finished and working,** before a second.
- **Their data stays in their accounts.** Nothing from their email or documents goes into this repo,
  only the workflow and tools.
- **Needs a connector that isn't on?** Say which one and where (Settings → Customize → Connectors), then wait.
