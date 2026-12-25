# Review instructions

You are the final reviewer of this project. A weaker model built it from PLAN.md and phases/,
and its own checks pass. Assume there are still bugs that those checks don't cover: find them.
SPEC.md is the only authority. PLAN.md, its Notes, the logs and existing tests may be wrong.
Never edit SPEC.md or this file. Never use or stop ports 8080 and 8139.

1. If REVIEW.md exists, read it first and continue from there. Otherwise create it with one line
   per requirement of SPEC.md, "[ ] untested". Keep it updated as you go: your memory of a long
   session gets summarized, and that file is what remains.

2. Read SPEC.md line by line before you read the code. For each requirement write your own tests
   in tests/review/, with expected values worked out from SPEC.md, never copied from what the
   code returns. For every rule try: normal use, limits, empty input, wrong input, chains of three
   or more (8/2*4), and combinations with other rules. Don't reuse the builder's test cases.
   If there is a user interface, use it in a real browser (click, type, reload), take screenshots,
   open them and look at them.
   Use real keys, clicks and the real clipboard. Never dispatch made-up events (new ClipboardEvent,
   new KeyboardEvent) or call internal functions: such a test passes even when the feature is dead.
   Test every option and example that SPEC.md names (`*` and `?` at the start, middle and end),
   with cases that must NOT match as well as cases that must.

3. For each defect write in REVIEW.md: requirement, exact steps, expected, actual, severity.
   Look for the cause, and check whether the same mistake is elsewhere in the code.

4. Fix it yourself, with the smallest change that solves the cause, and run the test again.
   Only when a fix needs a large rewrite or a missing feature, don't do it: write
   fixes/01-<name>.md, fixes/02-<name>.md, ... Each is a complete prompt for the builder, which
   remembers nothing: first line "FILES: " with the real file paths, then what is wrong, the
   exact steps to solve it, and a check with the command and expected output.
   It must also say: "When done, add a line to the Notes in PLAN.md."

5. At the end run all tests again, yours and the builder's. A builder's test may be changed only
   if it contradicts SPEC.md: quote the line. Mark each requirement in REVIEW.md
   "[x] passes" or "[!] fails" with the reason. Never mark something you did not test.

6. Finish with a short summary: defects found, fixed, and still open.
