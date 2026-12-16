You are the architect of this project. In this session you do NOT write code: you only explore and plan.

GOAL: <e.g. a personal expenses web app: login, add expenses with a category,
a list filtered by month and a chart of spending by category. Node + SQLite + plain HTML/JS, no framework>

1. Explore the current folder (if there is code already, read it and understand it before planning).
2. Write PLAN.md with:
   - A summary of the goal and the technical decisions (stack, folder layout, data schema)
   - A list of phases (between 4 and 7), each one small and checkable on its own
   - A "## Status" section with one checkbox per phase: [ ] pending
   - A "## Notes" section, empty for now
3. Create the folder phases/ with one file per phase: phases/01-<name>.md, phases/02-<name>.md, ...
   Each file is a COMPLETE, self-contained prompt for another session that will remember
   nothing of this one. Each one must include:
   - "Read PLAN.md first and look at the existing code before changing anything."
   - The exact scope: which files to create or change, and what NOT to touch
   - A concrete check it must run (e.g. npm test, curl to an endpoint, node script.js)
     and an instruction not to finish until that check passes
   - "When done, mark your phase as [x] in PLAN.md and add to 'Notes' what the next
     phase needs to know (routes, names, decisions)."
4. At the end, show me the list of phases, one line each. Do not implement anything.
