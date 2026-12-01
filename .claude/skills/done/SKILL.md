---
name: done
description: "Run the moment the owner says a session is finished: 'done', 'finished', 'all good', 'that works', 'ship it', 'wrap up', or /done. Checks the session's work actually works and STOPS on any problem, records what was learned, files every new thing into its WAT layer, commits only this session's files, pushes to GitHub, and gives a short recap. Also load when finishing a work session so nothing is left unsaved or unfiled."
---

# /done

The owner's wrap-up for a work session. When they say "done", run it start to finish without asking
permission for each step. **The one stop is step 1:** if the check finds a problem, halt and report.
Otherwise never interrupt them mid-wrap-up.

Order is fixed: **check → learn → file → commit → push → recap.**

## 1 · Check the work, then stop on any problem

Check what is real now, not what you remember. Re-read the files and re-run the tools.

**1a. List what changed.** Every file this session created or changed, from your own turns. Then
compare with `git status`: a changed file you did not touch belongs to someone or something else.
Leave it out and mention it in the recap.

**1b. Test each item.** Not "looks right": actually tried.
- **Scripts:** run them (or their `--help` or a dry run) and read the output. At minimum
  `python3 -m py_compile <file>` on every changed Python file. A script never run is unverified; say so.
- **Workflows and docs:** re-read the file as written. Does it match what the tools really do?
- **Notion and Google Drive:** open what was built and confirm it reads right (notion-page skill).
- **Leftovers:** look for your own `TODO`, placeholder values and test data.
- **No secrets in the change.** `.env` must not be staged. Read `git diff` for anything that looks
  like a key, token or password.

**1c. Re-read every ask.** Walk through the owner's messages from the start. Confirm each request was
delivered, including changes they made mid-session, and nothing was quietly skipped.

**1d. The gate.** Two outcomes only:
- **Clean:** say so in one line and run steps 2 to 6 straight through.
- **Anything found** (broken, half-built, a missed ask, a leftover, something you could not test):
  **STOP. Commit nothing, push nothing.**

**The stop report:** lead with how many problems, then one block for each:
- **What's wrong:** the problem, with the file and line.
- **How you found it:** which check.
- **What breaks if it ships:** or "cosmetic".
- **The fix:** one recommendation.
- Close with: *"Say `fix it` and I'll apply them, then finish the wrap-up."*

After the owner answers, apply what they approve, **run step 1 again on the new changes**, then continue.
If they say ship as-is, list every unfixed problem in the recap as an open item.

## 2 · Record what was learned

- **A mistake or gotcha you hit and fixed:** add one line to the workflow it belongs to, so it never
  happens twice.
- **A new rule or preference the owner stated** ("always do X", "never do Y"): add it to `CLAUDE.md`
  in the right section.
- **Something now out of date** in `CLAUDE.md` or a workflow: correct it in place. A wrong note is
  worse than a missing one, because it gets trusted.
- **Nothing learned is a normal result.** Don't invent one.

## 3 · File every new thing in its WAT layer

Give each new thing from step 1a one layer and one home:

| What was built | Layer | Where it lives |
|---|---|---|
| A script that does the work | **Tool** | `tools/<area>/<verb_noun>.py`, first line of the docstring says what it does |
| Steps Claude follows to do a job | **Workflow** | `workflows/<job>.md`, names the goal |
| A routine triggered by name or phrase | **Skill** | `.claude/skills/<name>/SKILL.md` plus a row in the CLAUDE.md skills table |
| A standing rule about how Claude works here | **Rule** | `CLAUDE.md` |
| A one-off answer | **Nothing** | stays in the chat |

- **No orphans.** Every tool is named by a workflow or skill, or it will never be found again.
- **A skill isn't installed until its row is in the CLAUDE.md skills table.**
- **Scratch files** stay in `.tmp/`, which is never committed. Anything worth keeping moves out first.
- **Ask before creating or replacing a workflow.**
- **"Nothing new this session" is a normal result.**

## 4 · Commit only this session's files

Add files by name, never `git add .` or `git add -A`:

```bash
git add <file> <file> ...
git diff --cached --stat
```

- **Read the list.** Any file you did not touch is a problem: unstage it.
- **Commit** with a short message that says what changed:

```bash
git commit -m "What changed, in plain words"
```

## 5 · Push to GitHub

```bash
git push
```

- **If it is rejected** because GitHub has newer changes: run `git pull --rebase`, then `git push`.
- **On a conflict:** stop and tell the owner. Never force-push.

## 6 · Recap

Short bullets, plain words:
- **Saved:** what was committed and pushed, with the commit message.
- **Checked:** what step 1 tested, what it caught, and anything not tested.
- **Learned:** what was added to a workflow or `CLAUDE.md`, or "nothing new".
- **Filed:** each new thing with its layer and path, or "nothing new this session".
- **Open items:** anything shipped as-is or left for next time.

## Guardrails

- **A problem stops everything,** not just the step it belongs to.
- **Never fix quietly to keep moving.** The point of the stop is that the owner sees it.
- **"It ran without errors" is not a test** unless you read the output.
- **Never commit `.env`, `.mcp.json` or `.tmp/`.**
