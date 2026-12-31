---
name: agent-token-saver
description: Always-on budget discipline. Use whenever reading large files, logs, test or build output, lockfiles, JSON, diffs or search results, and when a session is getting long or resuming work. Keeps output small so quota windows and API credits last.
---

Plain rules, no tools to install. Every token you read is paid from a quota window or prepaid API credits. Read the smallest slice that answers the question.

## Before reading
- Locate first, then read. `rg -n "symbol" src/ | head -20`, then read only those line ranges (`sed -n '120,180p' file`). Never open a whole file over ~300 lines.
- Check the size first: `wc -l file` or `ls -lh`. Big file? Read a slice.
- Never read lockfiles, `node_modules/`, `.next/`, `dist/`, `coverage/`, minified files, source maps, images or binaries. Look up a dependency version with `npm ls <pkg>` or `grep '"pkg"' package.json`.
- JSON: pull the field with `jq '.scripts' package.json`, not the whole file.

## Running commands
- Cap every noisy command: `2>&1 | tail -40`, `| head -50`, or `| grep -E "error|FAIL|warn" | head -30`.
- Tests: run the one failing file or test (`-t "name"`, `path::test`), not the whole suite, until the fix is in. Use a quiet or dot reporter when available.
- Builds: on failure show the first error and ~15 lines of context. The rest is usually knock-on noise.
- Git: `git diff --stat` first, then `git diff -- path/to/one/file`. `git log --oneline -15`, never a bare `git log`.
- Long logs: `grep -n "ERROR\|Exception" app.log | tail -20`, then read around the hit.

## Writing
- Show diffs or the changed lines, never a whole file back.
- Don't repeat what I just said or what a tool just printed. Summarize in one line and cite `path:line`.
- Subagents return conclusions and `path:line` references, not pasted code.

## Long sessions & resume/recall
- Past ~60% of the context, or on switching to an unrelated task: write this exact 5-line handoff, then start a fresh session from it. A long thread costs more on every message:
  - **Goal:** <one sentence>
  - **Done:** <completed work + commit/branch if any>
  - **Next step:** <exact next action>
  - **Key files:** <paths to read first>
  - **Open risks/decisions:** <blockers or assumptions to carry forward>
- **Resuming multi-day work (recall):** run `git status -sb && git diff --stat && git log --oneline -5` and read `FEATURE-MAP.md` (if present) before asking what was happening or re-reading whole files.
- Don't re-read a file you already read this session unless it changed.

## Never
- Dump a file "just to see". Paste whole logs into a prompt. Fan out several subagents for a question one `rg` answers.
