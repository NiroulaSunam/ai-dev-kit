---
name: correct
description: Use after a painful bug, a repeated AI mistake, or at the end of a feature/week to turn the root cause into a permanent guardrail and capture what you learned.
---

Inspired by `pstack`'s `/correct` and `gstack`'s `/retro`: fix the system, not just the symptom.

1. **Root cause & miss:** In 2–3 sentences, state what broke, why it happened, and why existing checks did not catch it.
2. **Cheapest permanent guardrail:** Propose the lightest deterministic check first:
   - Regression test (preferred)
   - Strict TypeScript or ESLint/Ruff rule
   - Guard hook in `global/hooks/`
   - 1-line gotcha in `FEATURE-MAP.md`
   - Last resort: 1-line rule in `AGENTS.md` (only when a mechanical check isn't practical)
   Wait for my OK before installing tools, adding lint rules, or editing `AGENTS.md`.
3. **Lessons learned:** Write 1–2 plain-English engineering takeaways (the pattern, failure mode, or concept worth remembering next time) and one official docs link if relevant.

Keep it short. Never touch unrelated code while hardening the guardrail.
