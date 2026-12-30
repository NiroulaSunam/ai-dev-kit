---
name: systematic-debugging
description: Use for a bug that survived a quick look, a flaky or intermittent failure, a bug deep in a call stack, or after one fix already failed. Reproduce, trace to the root cause, fix once, verify. Escalation path from debug-error.
---

Adapted from obra/superpowers `systematic-debugging` (MIT, see LICENSE). Condensed for this kit.

**Iron law: no fix without a root cause.** A fix for a symptom is a failure, even if the error goes away.

## 1. Reproduce
- Read the whole error and stack trace. Note file, line and error code.
- Make it happen on demand with one command or exact steps. Write that command down; you will run it again in step 4.
- Not reproducible? Gather evidence (logs, inputs, environment). Do not guess.
- Check what changed: `git log --oneline -10`, `git diff`, new dependencies, config, env vars.

## 2. Trace to the root cause
- Start where the error appears and walk **backwards**: what called this, with what value? Keep going until you find where the bad value was first created. Fix there, not where it crashed.
- Many layers (UI → API → DB, or CI → build → deploy)? Add one temporary log at each boundary, run once, and see which layer first shows the bad data. Log shapes and presence (`token: SET`), never secret values.
- Find a similar piece of code that works. List every difference between it and the broken one.

## 3. One hypothesis at a time
- Say it in one sentence: "I think X causes this because Y." Predict what a check will show, then run the cheapest check.
- Change one thing per test. If the prediction was wrong, form a new hypothesis. Do not stack a second fix on top.

## 4. Fix and verify
- Write a failing test (or a one-off script) that reproduces the bug **before** fixing it. Use `test-driven-development`.
- Make the smallest change at the root cause. No "while I'm here" edits.
- Re-run the reproduction command from step 1, then `verify`. Remove every temporary log.
- Report: root cause, fix, proof (command + result), how to spot it next time.

## Stop rules
- Two wrong hypotheses in a row: stop and tell me what you learned and what you are unsure of.
- Three fixes failed: the design is probably wrong. Stop and discuss before a fourth attempt.
- Red flags that mean "go back to step 1": "quick fix for now", "let me just try", several changes at once, proposing fixes before tracing the data.
- Diagnosis-only request: investigate, do not edit files.
