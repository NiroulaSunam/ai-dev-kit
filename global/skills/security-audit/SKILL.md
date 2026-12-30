---
name: security-audit
description: Read-only AppSec audit of changed code or specified files for OWASP Top 10 flaws (injection, NoSQL operator injection, broken auth/tenant isolation/IDOR, hardcoded secrets, SSRF, JWT/webhook replay). Requires a concrete exploit scenario before flagging an issue.
---

Audit only. Never edit files, and never run live exploits against external or production systems.

## 1. Scope & Threat Model
- Target `git diff <base>...HEAD` (or the files/routes named). Read surrounding auth middleware, schemas, and callers—never judge a diff in isolation.
- State the trust boundaries in 2 lines: untrusted inputs, authenticated actors, and sensitive assets/sinks.

## 2. Checklist (only areas touched by the code)
- **Injection:** SQL, **NoSQL/MongoDB operator injection** (`$ne`, `$gt`, `$where`, `$regex`, unvalidated request bodies passed into queries), shell (`exec`/`spawn`), HTML/XSS (`dangerouslySetInnerHTML`), template, or path traversal (`../`).
- **Broken Access Control / Tenant Isolation / IDOR:** Missing authn, missing ownership or tenant scoping (`where: { id }` without `userId`/`orgId`/`restaurantId`), mass assignment, privilege escalation.
- **Secrets & Sensitive Data:** Hardcoded keys/tokens, secrets in `NEXT_PUBLIC_*` or logs, weak crypto/hashing, non-constant-time secret comparison (`===` on HMAC/tokens).
- **SSRF & Open Redirect:** User-controlled URLs passed to `fetch`/HTTP clients or redirects without allowlist + private-IP blocking.
- **Auth, Session & Webhook Abuse:** Missing server-side schema validation, weak/unverified JWT claims (`alg: none`, missing `exp`/`aud`/issuer), unverified webhook signatures, missing replay/idempotency or rate limits on auth or payment endpoints.

## 3. Exploitability Gate (strict)
- **No exploit scenario = not a finding.** Before reporting a vulnerability, prove it in code:
  1. `path:line` of the vulnerable sink and missing guard.
  2. **Exploit scenario:** attacker precondition -> exact payload/request -> concrete impact.
- Drop speculative "defense-in-depth" noise from findings; put optional hardening ideas in a short "Hardening notes" list at the end.

## 4. Report
- Group by severity (**Critical / High / Medium**): title, OWASP category, `path:line`, exploit scenario, and smallest safe fix.
- Suggest 1 deterministic tool or test (`gitleaks`, `semgrep`, `bandit`, `eslint`, or a regression test) that would catch this class automatically.
