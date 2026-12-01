# Starter: Gmail to Notion tracker

**Goal:** one kind of email you keep losing track of (job applications, orders, client requests,
invoices, bookings) becomes one row each in a Notion database, kept up to date when you ask.

**Inputs:** the Gmail and Notion connectors (`workflows/connect_notion.md`), and what you want tracked.
**Run it by saying:** "Update my <name> tracker."
**Done when:** every matching email from the chosen window has one row, with no duplicates.

## Set up (once)

1. **Decide what counts.** Write the Gmail search that finds these emails, e.g.
   `subject:(application OR "thank you for applying") newer_than:60d`. Test it in a session: Claude
   lists the first 10 subjects and you confirm they're right.
2. **Decide the columns.** Keep it to 4 to 6. A typical set: Name (the company or person), Status,
   Date, Next step, Link to the email. Plus a hidden `Email id` column so rows never duplicate.
3. **Make the database** under your top Notion page (notion-page skill), with a board view grouped by
   Status and a table view sorted by Date.
4. **Write the rules for Status** in your own words, e.g. "an email saying 'unfortunately' means
   Rejected; 'schedule' or 'interview' means Interview".

## Each run

1. **Search Gmail** with the saved search, newest first, since the last run (or the last 60 days on
   the first run).
2. **For each email:** read it, pull out the columns, apply the Status rules.
3. **Update or add:** if a row with the same `Email id`, or the same Name, exists, update it (a later
   email moves the Status forward); otherwise add a row.
4. **Report:** how many added, how many updated, and anything unclear (listed, not guessed).

## Edge cases

- **Two emails about the same thing:** one row, the newer email wins the Status.
- **Unclear email:** add the row with Status "Check" and list it in the report.
- **The search misses some:** widen it and re-run; rows never duplicate.

## Lessons

<!-- Add one line here each time something goes wrong and gets fixed. -->
