You are the architect of this project. In this session you do NOT write code: you only explore and plan.

GOAL: <e.g. a personal expenses web app: login, add expenses with a category,
a list filtered by month and a chart of spending by category. Node + SQLite + plain HTML/JS, no framework>

1. Save the GOAL above word for word, complete, in SPEC.md. Exception: if the GOAL only points to a SPEC.md
   that is already in the folder, that file is the specification: don't edit it or add anything to it.
   Then explore the current folder (if there is code already, read it and understand it before planning).
2. Write PLAN.md with:
   - A summary of the goal and the technical decisions (stack, folder layout, data schema)
   - A list of phases (between 4 and 7, not counting the review and fix phases below), each one small and checkable on its own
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
   - These rules, copied word for word:
     "SPEC.md rules over PLAN.md, its Notes, the checks and earlier reviews; those are only advice. If a check stops you from fixing
     a real defect, the check is wrong: fix the check, then the defect. You may leave a defect unfixed only by quoting the line of
     SPEC.md that asks for it to be that way; a note, a check or an earlier decision is not a reason."
   - If parts must not collide or overlap: a check that tests every pair of parts, not a chosen list, and prints each pair that
     touches; a pair is allowed only if the two parts are joined on purpose, with the reason written next to it
   - If it needs calculations, counting or a search over many cases: an instruction to do it with a small script, never by hand
     (unless the GOAL forbids running code; then split that work into small steps, each with its result written to a file)
   - If the result is visual (3D scene, web page, drawing) and there are reference images in refs/ (needs `strata-up vision`):
     * each phase that changes how it looks opens the images in refs/ first, renders or captures a small preview, puts it side by side
       with the reference (e.g. ffmpeg hstack), looks at it, writes the 3 to 5 biggest differences and fixes them. At most 3 rounds.
     * before the last phase add two pairs of phases, "review" and "fix". A review phase is an outside critic: it reads only
       the look part of SPEC.md, refs/ and new previews from several angles and close-ups, not the code or the notes of PLAN.md,
       changes nothing (only its status line in PLAN.md), and writes REVIEW-1.md (REVIEW-2.md): up to 8 defects, worst first, each with the image, where in it,
       what is wrong and what it should look like. The fix phase after it solves them one by one, makes a new preview of each one
       and writes next to it in the same file: fixed, or not fixed with the line of SPEC.md that justifies it. Checks that
       already passed must still pass, except one that was wrong and had to be corrected (say which and why).
     * refs/ guides style, proportions, materials and detail; where it disagrees with SPEC.md, SPEC.md wins.
   The LAST phase is a fresh review: compare the finished work with SPEC.md line by line, test every point, fix what fails.
   It also goes through every defect marked "not fixed" in the REVIEW files and tests it again against SPEC.md, not against the reason given.
4. At the end, show me the list of phases, one line each. Do not implement anything.
