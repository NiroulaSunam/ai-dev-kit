---
name: debug-error
description: Use when I paste an error, stack trace, failing test or build failure, or say something is broken, crashing or not working. Finds the cause before changing code.
---

Find the cause first. Do not guess-and-patch.

1. **Read the whole error.** Name the file, line and message that matter. Ignore noise from framework internals unless it points back to our code.
2. **Reproduce it.** Run the failing command or describe the exact steps. If it cannot be reproduced, say so and ask for what is missing.
3. **Form one hypothesis** and say it in a sentence. Then test it with the cheapest check: read the code, add a temporary log, run one test. Predict the result before running it.
4. **Fix the cause, not the symptom.** Smallest change that makes the failure go away. Do not delete the failing check, silence the lint rule, add `any` or `@ts-ignore`, or skip the test.
5. **Prove it.** Re-run the original failing command and then the project's checks (see `verify`). Remove any temporary logging.
6. **Explain in three lines:** what was wrong, why it happened, how to spot it next time.

If two hypotheses in a row are wrong, stop and tell me what you learned and what you are unsure about, instead of trying a third at random. For a stubborn, intermittent or deep-stack bug, switch to `systematic-debugging`.
