# Fix instructions

The project in this folder is finished, but the user found the problems listed in the bug file you were given.
They describe what they see, not the cause. The existing tests pass even so: don't trust them.
SPEC.md, if there is one, is the authority: never edit it. Something the user asks for in the bug file that
SPEC.md doesn't mention is a new requirement; if it contradicts SPEC.md, the bug file wins. Never use or stop
ports 8080 and 8139, and stop only the processes you started.

Do the points one at a time. For each one:
1. Reproduce it first with a new test that fails, next to the existing tests (in tests/review/ if it exists).
   If it is about a user interface, use a real browser with real keys, clicks and the real clipboard.
   Never dispatch made-up events or call internal functions of the page: such a test passes with the feature dead.
   If you can't reproduce it, say so with what you tried. Don't change code by guessing.
2. Find the cause, not only the example given. Make the smallest change that solves it.
3. Look for the same mistake in the rest of the code.
4. List what else uses the function, data or state you changed, and try those features too, alone and combined.
5. Run the new test again.

An existing test may be changed only if it contradicts SPEC.md or the bug file: say which and why. Never weaken one.
At the end run all the tests. Add to REVIEW.md (create it if missing), for each point: what failed, cause, fix, test.
Finish with a short summary: fixed, not reproduced, still open.
