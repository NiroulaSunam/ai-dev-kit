# Skills cheatsheet

Every skill in `global/skills/`: the **Core Workflow** runs start-to-finish in order; **On-Demand Specialists** run whenever needed outside the sequence.

**How to call a skill:** In Antigravity and OpenCode, type `/skill-name` if the menu lists it, or write "use the skill-name skill". Skills marked *auto* also start on their own when the request matches.

> Kept in sync by rule: when a skill is added, renamed or removed, this file changes in the same commit (`AGENTS.md` → repository rules). `tests/test_install.sh` fails if they disagree.

## Core workflow (Start → Finish)
| Skill | Step | What it does | When |
|---|---|---|---|
| `project-init` | 1 | Adds `AGENTS.md`, `FEATURE-MAP.md`, CI and PR template filled from the real repo | Once per new or cloned repo |
| `plan-feature` | 2 | *auto* Auto-grills ambiguities one question at a time, checks architecture, writes short plan, waits for go-ahead | Before anything touching more than 3 files, auth, payments or schema |
| `test-driven-development` | 3 | *auto* Failing test first, watch it fail, minimum code, refactor | Any new logic or bug fix in a repo with tests |
| `verify` | 4 | *auto* Runs real typecheck/lint/test/build plus browser QA checklist for UI changes | Before saying "done", before every commit |
| `review-changes` | 5 | *auto* Read-only review of your diff, or critically verifies incoming PR/AI review comments | Before committing, or when receiving review feedback |
| `commit-and-pr` | 6 | Verify → stage by name → Conventional Commit → push branch → Draft PR. Never merges | When work is verified and reviewed |
| `correct` | 7 | Post-mortem: root cause → permanent test/lint/hook guardrail → 1–2 lessons learned | After a painful bug, repeated AI mistake, or weekly retro |

---

## On-demand specialists (Whenever needed)
| Skill | What it does | When |
|---|---|---|
| `explain-code` | *auto* Traces vertical slice (UI → API → auth → DB), why it's built that way, and engineering vocabulary | "What does this file / flow / error do?" in a project |
| `teach-mode` | *auto* Step-by-step lessons with check-in questions; no full assignment answers until you say "builder mode" | Studying CSIT, Cybersecurity Masters labs, exam prep |
| `work-issue` | GitHub issue → plan → branch → build → verify → review → Draft PR, with approval gates | Working a whole ticket end-to-end |
| `debug-error` | *auto* Quick path: read the error, reproduce, one hypothesis, fix the cause | You paste an error or say "it's broken" |
| `systematic-debugging` | *auto* Deep path: reproduce → trace to the root cause → one fix → verify, with stop rules | Flaky or deep bugs, or when a first fix failed |
| `ui-review` | Lightweight Next.js/Tailwind visual, loading/error states, a11y, mobile, and anti-AI-slop review | Whenever building or polishing UI |
| `multi-eye-review` | *auto* Several independent review passes (subagent, other model, lenses), each finding proven | Risky diffs: auth, payments, migrations, permissions |
| `security-audit` | *auto* Read-only OWASP/NoSQL/tenant-isolation audit with a strict exploitability gate | Auth, API routes, webhooks, file/URL handling, or before shipping |

## Always on
| Skill | What it does | When |
|---|---|---|
| `agent-token-saver` | *auto* Locate before reading, read line ranges, cap output, 60% handoff template, multi-day recall | Every session; saves quota windows and API credits |
