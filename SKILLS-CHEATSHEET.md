# Skills cheatsheet

Every skill in `global/skills/`, in the order you use them. One line each: what it does, and when to call it.

**How to call a skill:** In Antigravity and OpenCode, type `/skill-name` if the menu lists it, or write "use the skill-name skill". Skills marked *auto* also start on their own when the request matches.

> Kept in sync by rule: when a skill is added, renamed or removed, this file changes in the same commit (`AGENTS.md` → repository rules). `tests/test_install.sh` fails if they disagree.

## 0. Start a project
| Skill | What it does | When |
|---|---|---|
| `project-init` | Adds `AGENTS.md`, `FEATURE-MAP.md`, CI and PR template filled from the real repo | Once per new or cloned repo |

## 1. Understand
| Skill | What it does | When |
|---|---|---|
| `explain-code` | *auto* Explains code, errors, config, and why it's built that way; edits nothing | "What does this file / error do?" in a project |
| `teach-mode` | *auto* Step-by-step lessons with check-in questions; no full assignment answers until you say "builder mode" | Studying CSIT, Cybersecurity Masters labs, exam prep |

## 2. Plan
| Skill | What it does | When |
|---|---|---|
| `plan-feature` | *auto* Short architecture check + plan (steps, files, risks), then waits for your go-ahead | Before anything touching more than 3 files, auth, payments or the schema |

## 3. Build and fix
| Skill | What it does | When |
|---|---|---|
| `work-issue` | GitHub issue → plan → branch → build → verify → review → Draft PR, with approval gates | Working a whole ticket end-to-end |
| `test-driven-development` | *auto* Failing test first, watch it fail, minimum code, refactor | Any new logic or bug fix in a repo with tests |
| `debug-error` | *auto* Quick path: read the error, reproduce, one hypothesis, fix the cause | You paste an error or say "it's broken" |
| `systematic-debugging` | *auto* Deep path: reproduce → trace to the root cause → one fix → verify, with stop rules | Flaky or deep bugs, or when a first fix failed |

## 4. Verify
| Skill | What it does | When |
|---|---|---|
| `verify` | *auto* Runs the real verify/typecheck/lint/test/build commands plus empirical runtime proof | Before saying "done", before every commit |

## 5. Review
| Skill | What it does | When |
|---|---|---|
| `review-changes` | *auto* Read-only review of a diff or PR by severity, findings confirmed in code | Every normal change before committing |
| `multi-eye-review` | *auto* Several independent review passes (subagent, other model, lenses), each finding proven | Risky diffs: auth, payments, migrations, permissions |
| `security-audit` | *auto* Read-only OWASP/NoSQL/tenant-isolation audit with a strict exploitability gate | Auth, API routes, webhooks, file/URL handling, or before shipping |

## 6. Ship
| Skill | What it does | When |
|---|---|---|
| `commit-and-pr` | Verify → stage by name → Conventional Commit → push branch → Draft PR. Never merges | When work is verified and reviewed |

## Always on
| Skill | What it does | When |
|---|---|---|
| `agent-token-saver` | *auto* Locate before reading, read line ranges, cap output, handoff/recall across sessions | Every session; saves quota windows and API credits |
