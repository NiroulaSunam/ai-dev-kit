---
name: project-init
description: Use when I ask to initialize a repo for AI-assisted work or type /project-init. Adds AGENTS.md, FEATURE-MAP.md, CI workflow, and PR template filled from the real project.
---

Add the project-level files from the kit's template to the current repository, without overwriting anything that exists. The template lives at `$HOME/.gemini/config/plugins/ai-dev-kit/project-template/`.

1. **Inspect the repo** (read-only): `package.json` scripts and dependencies, which lockfile exists (`pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`), framework (`next.config.*`), ORM (`prisma/`, `supabase/`), test runner, `tsconfig.json`, `.env.example`, and any existing `AGENTS.md` or `.github/`.
2. **Report what you found** in a short list, and flag problems worth fixing: more than one lockfile, a committed `.DS_Store` or `.env`, no tests, no CI, no `.env.example`.
3. **Create only missing files:**
   - `AGENTS.md` from `project-template/AGENTS.md`, replacing every `{{placeholder}}` with real values from step 1. Delete a section instead of leaving a guess. Commands must be ones that exist in `package.json`.
   - `FEATURE-MAP.md` from the template: real feature locations, gotchas you noticed in step 1, and the real verify commands.
   - A `verify` script in `package.json` that chains the existing checks (for example `"verify": "pnpm typecheck && pnpm lint && pnpm test && pnpm build"`), only with my OK, because it edits `package.json`.
   - `.github/workflows/ci.yml` and `.github/pull_request_template.md` from the template.
   - Optional, only if I ask: `.github/workflows/ai-review.yml` and `.github/scripts/ai-review.sh` (Gemini PR review with DeepSeek fallback; needs repository secrets).
   - Append any missing lines from `project-template/gitignore-additions.txt` to `.gitignore`.
4. If a file exists, do not touch it. Show me a short diff of what you would add and ask.
5. Run the `verify` skill commands to confirm the commands you wrote into `AGENTS.md` actually work.
6. List the files created. Do not commit; I will review them first.
