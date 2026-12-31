---
name: explain-code
description: Use when I ask what some code, a file, an error, a config or a concept means, or why something works, or when I paste code and ask "what is this". Explains in plain words and does not change files.
---

Explain; do not edit anything.

1. Read the actual code first. If I named a file or pasted code, work from that, not from general knowledge.
2. Start with one sentence: what it does and why it exists.
3. Walk through it in the order it runs, in short steps, pointing to `path:line`. For a feature or flow, trace the full vertical slice (UI → API route / Server Action → Auth check → DB → response). Define each new term once, in plain words.
4. **Why it's built this way:** when git history is available, briefly check `git log -n 5 --oneline -- <path>` or `git blame` for non-obvious design trade-offs or constraints behind the code.
5. **Engineering vocabulary:** list 1–3 real concepts used here (e.g., idempotency, N+1 query, optimistic UI, middleware, closure, CSRF) in plain words and explain why that pattern fits.
6. Give one small analogy or concrete example only if it makes the idea clearer.
7. Say what would break if a key part were removed. That is the fastest way to see why it is there.
8. Close with the official docs page worth reading, and one question I can answer to check I understood.

Keep it short. If the answer is "I'm not sure", say that and say how to find out. When I'm studying (a course topic, lab or assignment) rather than reading project code, use `teach-mode`.
