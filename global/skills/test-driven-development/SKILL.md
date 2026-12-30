---
name: test-driven-development
description: Use when implementing new logic or fixing a bug in a project that has (or should have) tests. Write one failing test, watch it fail for the right reason, write the minimum code to pass, then clean up.
---

Adapted from obra/superpowers `test-driven-development` (MIT, see LICENSE). Condensed for this kit.

**Rule: no new production logic without a test that failed first.** If you never saw the test fail, you do not know it can catch the bug.

## Red, green, refactor
1. **Red.** Write one small test for one behavior. Clear name ("rejects empty email", not "test1"). Use real code; mock only what you cannot run (network, payments, time).
2. **Watch it fail.** Run only that test (`pnpm test path/to/file -t "name"` or `pytest path::name`). It must *fail*, not *error*, and the message must show the feature is missing. Passed already? You are testing existing behavior; change the test. Errored? Fix the typo or import and run again.
3. **Green.** Write the simplest code that passes. No extra options or "future" parameters.
4. **Watch it pass.** Run the test, then the whole suite. Nothing else may break.
5. **Refactor.** Remove duplication and rename while staying green. Run the tests after each change.
6. Next behavior: back to step 1.

## Bug fixes
Write a test that reproduces the bug and fails. Then fix. The test stays as a regression guard.

## Honest exceptions
- No test setup in the project yet: say so and propose the smallest one (for example Vitest for a Next.js app). Do not install it without my OK.
- Code already exists: keep it, add a regression test, and say it was **not** test-first. Never delete working code to fake the order.
- Config files, generated code, throwaway prototypes: ask me before skipping.

## Warning signs
- The test is hard to write: the design is too coupled. Simplify the interface.
- Every dependency needs a mock: pass dependencies in instead.
- The test asserts on a mock instead of a result: it proves the mock works, not the code.

## Report
For each behavior: the test name, the failure you saw (one line), and the passing run. Then hand over to `verify`.
