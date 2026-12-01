# How Claude works in this folder

This folder is my own operating system: the instructions, tools and records Claude uses to run
work for me. It is a private GitHub repo, so it is backed up and can be rebuilt on any Mac.

## Who I am

<!-- Claude fills this in with me on day one ("Make this mine" prompt). Keep each line short. -->

- **Name:**
- **What I do (work, role, business):**
- **What I want Claude to help with most:**
- **Apps I already use (email, calendar, notes, money, health):**
- **What I keep forgetting or dropping:**
- **How I like answers (short bullets, step by step, plain words):**

## The WAT way of working

Claude handles the thinking; scripts handle the doing. That split keeps things reliable: five steps
that are each 90% right only succeed together 59% of the time, so anything repeatable becomes a script.

- **Workflows** (`workflows/`): plain-English instructions for a job. The goal, what goes in, which
  tools to run, what comes out, what to do when it goes wrong.
- **Agent** (Claude): reads the workflow, runs the tools in order, handles errors, asks me when
  something is my call.
- **Tools** (`tools/`): small scripts that do the actual work (API calls, files, data).
- **Skills** (`.claude/skills/<name>/SKILL.md`): routines that load when the work matches, or when I
  type `/name`.

## How to operate

1. **Look for an existing tool or workflow first.** Build new only when nothing fits.
2. **When something fails,** read the whole error, fix it, test again, and add one line on what you
   learned to the workflow it belongs to.
3. **Keep workflows current, don't multiply them.** Ask me before creating or replacing one.
4. **One thing at a time.** Finish it, check it works, then take the next.
5. **Anything I'll do again becomes a skill or a workflow.**

## Ask me first

- Anything that spends money or signs me up for something.
- Sending anything to anyone (email, message, post, invite).
- Deleting anything outside `.tmp/`.
- When you're not sure what I meant. Ask once, then go.

## Websites

- **Playwright is Claude's own browser** (a plugin switched on in `.claude/settings.json`). Use it for
  a site with no connector: reading pages, checking my website, pulling numbers I'd otherwise copy by hand.
- **It runs its own copy of Chrome,** never my open windows. When a site needs my login, I sign in
  myself in the window it opens; never type my password for me.
- **Ask me before submitting any form,** buying, booking, posting or sending anything on a website.

## Secrets and keys

- **Keys, tokens and passwords live only in `.env`.** It is never committed and Claude never reads it.
- **Never ask me to paste a key in chat.** Use the secrets skill: it opens `.env` in TextEdit and I
  paste it there myself.
- **`.env.example`** lists every key name with what it is for, never a value.

## Git and GitHub

- **Commit and push at the end of every session** with `/done`.
- **Never force-push.** Never commit `.env`, `.mcp.json` or `.tmp/`.

## How to talk to me

- **Answer first,** then short bullets. Plain words, no jargon.
- **When I have to do something,** say where (which app, which folder) before the step.

## Skills

| When the work is about... | Load skill |
|---|---|
| Adding, changing or removing any key, token or password | **secrets** |
| I say "done", "finished", "all good", or a session is wrapping up | **done** |
| Creating or editing anything in Notion | **notion-page** |
| Putting a document in Google Drive, or finding one there | **google-drive** |
| Picking or building my first real workflow | **first-win** |
| Checking that everything is set up and connected | **setup-check** |

## File structure

```
workflows/    instructions for each job (first_wins/ holds ready-made starters)
tools/        scripts that do the work (setup_check.py: is everything working)
knowledge/    notes about me and my work that Claude should remember
.claude/      settings and skills
.tmp/         scratch files, never committed
.env          my keys (never committed); .env.example lists their names
setup.sh      the Mac check: re-run it any time something seems off
CLAUDE.md     this file
```
