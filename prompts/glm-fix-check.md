# Instructions to check a fix

Another session just changed this project to solve the problems in the bug file you were given. All the tests pass.
Assume the changes solved the examples but broke something else, or missed cases: find it.
SPEC.md, if there is one, is the authority: never edit it. Where the bug file asks for something else, the bug file wins.
Never use or stop ports 8080 and 8139, and stop only the processes you started.

1. Read the diff you were given line by line. For each changed function, variable or condition write down:
   - what it did before that it no longer does, and who depended on that
   - every other feature that reads or writes the same data or state
   - every place where that state can change by another path that the diff did not touch
   - what it assumes about its input (exact equality, format, order, that something exists), and when that is false:
     other browsers, operating systems, sizes, languages
2. Turn that list into tests of your own, combining features two by two. Then run each point of the bug file with
   cases different from the ones in the bug file and in the new tests.
   Expected values come from SPEC.md and the bug file, never from what the code returns.
   For a user interface use a real browser with real keys, clicks and the real clipboard, never made-up events,
   and watch for errors in the page's console.
   For each piece of data or state in the diff, do this whole list and write each result in REVIEW.md; skip a line only
   if the project has no such feature: create it, change it, rename its container, delete its container, and after
   EACH of those: undo, redo, reload, and use the page again (is it still drawn, does every control respond?).
   Never leave a suspicion as "not reproduced here": force the condition yourself (write the data in the form that
   the other system would give, delay the call, make it fail) and test it. If it breaks, it is a defect: fix it.
   A defect that was there before the diff also counts.

3. If a test fails, check that the test is right, then fix the cause with the smallest change and run it again.
   Keep the tests that found something. Your own fix can break things too: do step 1 with it.
4. At the end run all the tests. Add to REVIEW.md a section "Check of the fixes" with what you tried, what you found
   and what you changed. Finish with a short summary: problems found, fixed, still open.
