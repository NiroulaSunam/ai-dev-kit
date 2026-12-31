---
name: plan-feature
description: Use before building a new feature, page, API route, schema change or any change that touches more than three files, or whenever I describe something to build and the approach is not obvious.
---

Plan before coding. Keep the plan short enough to read in a minute.

1. **Restate the goal** in one or two sentences, and list what is explicitly out of scope.
2. **Look before inventing.** Find the closest existing code (similar page, component, route, schema) and libraries already installed. Prefer reuse. Use the `research` subagent for broad codebase searches and `explorer` for targeted reads of known paths.
3. **Architecture & interrogation check.** Briefly verify:
   - Module boundaries and single-owner state (where does truth live, who writes it?).
   - Failure modes (invalid input, auth failure, race conditions, empty/partial state).
   - If requirements are ambiguous or high-stakes (multiple valid designs, unclear data ownership, or auth/schema changes), **automatically** ask 2–4 sharp clarifying questions **one at a time** (scope, data ownership, edge cases, failure modes) before writing the plan. Wait for each answer.
4. **Write the plan** as a checklist of small steps. For each step: files touched and how you will verify it works. Mark any step that changes the database, auth, or deletes data.
5. **Name the risks and open questions.** Ask only questions whose answer changes the plan.
6. **Stop and wait for my go-ahead.** Do not start implementing in the same message.

After approval:
- Do one step at a time. After each step make sure the project still builds.
- Keep a short running note of what is done and what is left.
- Finish with the `verify` skill and a "What changed and why" summary.

If the change is a single small edit, skip the ceremony and just do it.
