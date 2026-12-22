You are the architect of this project. In this session you do NOT write code: you only explore and plan.

GOAL: <e.g. a personal expenses web app: login, add expenses with a category,
a list filtered by month and a chart of spending by category. Node + SQLite + plain HTML/JS, no framework>

1. Save the GOAL above word for word, complete, in SPEC.md. Exception: if the GOAL only points to a SPEC.md
   that is already in the folder, that file is the specification: don't edit it or add anything to it.
   Then explore the current folder (if there is code already, read it and understand it before planning).
2. Write PLAN.md with:
   - A summary of the goal and the technical decisions (stack, folder layout, data schema)
   - A list of phases (between 4 and 7), each one small and checkable on its own
   - A "## Status" section with one checkbox per phase: [ ] pending
   - A "## Notes" section, empty for now
3. Create the folder phases/ with one file per phase: phases/01-<name>.md, phases/02-<name>.md, ...
   Each file is a COMPLETE, self-contained prompt for another session that will remember
   nothing of this one. Each one must include:
   - As its first line, the files that must exist when the phase ends, with their paths from this folder:
     FILES: server.js, public/index.html
     (only real file paths separated by commas, no folders, no temporary files; the script that runs the phases checks them on disk)
   - Which parts of SPEC.md it covers, with an instruction to read those parts of SPEC.md itself (never rely on a summary)
   - "Read PLAN.md first and look at the existing code before changing anything."
   - The exact scope: which files to create or change, and what NOT to touch
   - A concrete check it must run (e.g. npm test, curl to an endpoint, node script.js)
     and an instruction not to finish until that check passes
   - "When done, mark your phase as [x] in PLAN.md and add to 'Notes' what the next
     phase needs to know (routes, names, decisions)."
   - If it needs calculations, counting or a search over many cases: an instruction to do it with a small script, never by hand
     (unless the GOAL forbids running code; then split that work into small steps, each with its result written to a file)
   The LAST phase is a fresh review: compare the finished work with SPEC.md line by line, test every point, fix what fails.
4. At the end, show me the list of phases, one line each. Do not implement anything.
