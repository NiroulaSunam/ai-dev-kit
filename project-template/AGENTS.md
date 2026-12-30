# {{project name}}

{{One or two sentences: what this app does and who uses it.}}

## Stack
- {{framework and version, for example Next.js 15 (App Router), React 19, TypeScript}}
- {{styling, for example Tailwind CSS}}
- {{data, for example Prisma + PostgreSQL, or Supabase}}
- {{hosting, for example Vercel}}

## Commands
Package manager: **{{pnpm | npm | yarn}}** only. Do not create a second lockfile.

| Task | Command |
| --- | --- |
| Install | `{{install command}}` |
| Dev server | `{{dev command}}` |
| Lint | `{{lint command}}` |
| Typecheck | `{{typecheck command}}` |
| Test | `{{test command, or "none yet"}}` |
| Build | `{{build command}}` |
| **Verify (all of the above)** | `{{verify command, for example pnpm verify}}` |

Run the verify command before calling any change done, and paste the last lines of its output as proof. If it cannot run, the change is **not verified**.

Architecture gotchas, where features live and extra checks are in `FEATURE-MAP.md`. Read it before touching an unfamiliar area, and update it in the same change when you add or move a feature or find a gotcha.

## Layout
{{Five or six lines: where pages/routes, components, server code, database schema and tests live. Name real folders.}}

## Conventions
- {{for example: server components by default; add "use client" only when needed}}
- {{for example: validate all input with zod in server actions and route handlers}}
- {{for example: database access only through lib/db.ts}}
- Use existing components and utilities before adding new ones.

## Keep the diff clean (subtract before you add)
- Smallest change that solves the task. Reuse or delete before adding.
- No narrating comments (`// added X`, `// changed Y`), no commented-out code, no stray logs, no single-caller wrappers or "future" options.

## Do not
- Do not edit `.env*` files or commit secrets. New variables go in `.env.example` with fake values.
- Do not change the database schema without a migration file for me to review. Never run destructive database commands.
- Do not add dependencies without saying why and what alternatives exist.
- Do not edit generated files ({{for example prisma client, .next, lockfiles by hand}}).

## Definition of done
The verify command ran in this session and passed, with output shown; the change itself was exercised (a test for the new behavior, a route called, a page loaded); the diff has no narrating comments, commented-out code or stray logs; `FEATURE-MAP.md` is updated if a feature or gotcha changed; a short "what changed and why" is ready for the PR.

## Project rules learned from corrections
<!-- One line each. Add only after the owner approves the proposed rule. -->
