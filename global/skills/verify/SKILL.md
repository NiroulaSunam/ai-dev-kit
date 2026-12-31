---
name: verify
description: Use before saying work is done, before committing, and before opening a PR. Runs the project's real lint, typecheck, test, verify, and build commands plus empirical runtime proof and reports exactly what passed, failed or could not be run.
---

Never say "done" without evidence run **after the last edit**.

1. **Find the real commands.** If the project has a `verify` script (`pnpm verify`, `npm run verify` or `./scripts/verify.sh`) or a "Verify" section in `FEATURE-MAP.md`, run that first. Otherwise read `package.json` scripts (and the project `AGENTS.md`). Typical: `lint`, `typecheck` or `npx tsc --noEmit`, `test`, `build`. Use the package manager the lockfile shows (`pnpm-lock.yaml` means pnpm, `package-lock.json` means npm). Do not invent scripts.
2. **Run them in this order**, cheapest first: typecheck, lint, tests, build. Stop at the first failure and fix the cause (see `debug-error`), then start the list again.
3. **Empirical runtime proof (not build-only).** Exercise the actual change:
   - UI flow (browser QA): test it with Chrome DevTools / Playwright / browser subagent — check (a) happy path, (b) one error or empty state, (c) console and failed network requests, and (d) mobile viewport width. Turn any bug found into a regression test.
   - API route / server action: run a real HTTP request or integration test covering the happy path and one failure case.
   - Fault/network/DB change: run the targeted fault or query check (e.g. `faults.sh` or test DB query).
   - If you cannot run it live, say so explicitly under **Not verified** and give the exact command/steps.
4. **Report in a table:** command, result (pass, fail, not run), and the one line that matters (pasted from real output, capped with `tail`, see `agent-token-saver`).
5. **Look at the diff once** (`git diff`) for leftovers: debug logs, commented-out code, unrelated edits, anything resembling a secret.

A passing build is not proof the feature works. Say which of the two you actually showed.
