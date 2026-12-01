# Starter: Drive document filer

**Goal:** documents land in the right Google Drive folder with clear names, without you dragging
them around.

**Inputs:** the Google Drive connector (`workflows/connect_google_drive.md`).
**Run it by saying:** "File my documents" or "file this in Drive".
**Done when:** the files you named are in the agreed folders with the agreed names.

## Set up (once)

1. **Map your folders.** Claude lists the top folders in your Drive; you say which kinds of document
   go where (e.g. receipts → Money/Receipts, contracts → Work/Contracts). Write the map below.
2. **Pick a naming rule,** e.g. `YYYY-MM-DD what it is`.

## Each run

1. **Find the files:** the ones you name, or Drive's most recent files not in a mapped folder.
2. **Propose the moves** as a short list: file → folder, old name → new name.
3. **Move and rename on your yes.** Never delete; trash only when asked for that exact file.
4. **Report** what moved and anything that didn't fit the map.

## Folder map

<!-- kind of document → Drive folder, one per line -->

## Lessons

<!-- Add one line here each time something goes wrong and gets fixed. -->
