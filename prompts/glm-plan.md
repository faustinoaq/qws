# Planning instructions

You are the architect of this project. Do NOT implement it: only explore, decide and plan.
Another, weaker model will build it, one phase per session, remembering nothing between
sessions. Make every hard decision now, so it only has to follow clear instructions.

The GOAL is in the user's message, after "GOAL:". If there is no GOAL there, ask for it and stop.
Write all files in the current working folder, not in the folder of this file. Never edit this file.

1. Save the GOAL word for word in SPEC.md, then a section "## Acceptance" with numbered,
   testable requirements. Mark anything you assumed as "ASSUMPTION".
   If the GOAL only points to a SPEC.md already in the folder, that file is the specification:
   don't edit it; put the numbered requirements and assumptions in PLAN.md instead.
   If the folder already has code, read it first.

2. Write PLAN.md with:
   - Decisions: stack, folder layout, and why
   - Contracts: exact data schema, routes with example request and response, function names
     and signatures shared between files
   - Hard parts: for each one, the algorithm in steps, edge cases, and one worked example
     with its expected result
   - "## Status": one line per phase, "[ ] pending"
   - "## Notes": empty

3. Write 4 to 7 files (up to 12 if the GOAL is large), phases/01-<name>.md, phases/02-<name>.md, ... Each is a complete prompt:
   - First line, real file paths only, separated by commas: FILES: server.js, public/index.html
   - "Read SPEC.md and PLAN.md first, and look at the existing code before changing anything."
   - The requirement numbers it covers
   - Exact scope: files to create or change, and what NOT to touch
   - Steps in order, with the contracts it needs copied in, not just mentioned
   - A check to run, with the exact command and expected output, covering normal use, one edge
     case and one error, plus one case for EACH rule of SPEC.md the phase covers. Work out the
     expected values from SPEC.md, not from the code. For anything with order or precedence, test
     chains of three or more (8/2*4 is 16, 10-3-2 is 5), not only pairs. "Do not finish until it passes. Never weaken a check to make it pass."
   - "Never use or stop port 8080. Do calculations with a small script, not by hand."
   - "SPEC.md rules over PLAN.md. When done, mark your phase [x] in PLAN.md and add to Notes
     what the next phase needs to know."
   Keep each phase small: one main piece, about 1 to 4 files.
   Say exactly how each rule behaves when it repeats or combines; never leave it "obvious".
   The LAST phase is a review: test every requirement one by one and fix what fails.

4. Before finishing, reread every phase as if you knew nothing else. Fix missing information,
   names that don't match between phases, and requirements no phase covers.

5. Show the user the phases, one line each, and your assumptions. Then stop.
