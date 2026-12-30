# Providers: zero-waste routing

Facts checked on 2026-12-20. Model names, prices and limits change often; re-check before anything that costs money.

## The rule
Spend what expires first, keep what doesn't for last.

| Tier | Source | Models | Use it for | How |
|---|---|---|---|---|
| **1. Primary** | Antigravity subscription (quota windows) | `gemini-4-neon` daily coding · `gemini-helium` fast/small tasks · `gemini-4-carbon` hard debugging and architecture · separate Claude bonus bar: `claude-sonnet-5-5`, `claude-opus-5-5` | All interactive work, first | Antigravity app, model picker |
| **2. Secondary** | Google API credits, $10/month, **expire monthly** | `gemini-4-neon`, `gemini-helium` | OpenCode when Antigravity quota is out; automated PR reviews | `oc` (OpenCode), `ai-review.yml` (GitHub) |
| **3. Reserve** | DeepSeek API, prepaid, **does not expire** | `deepseek-flash` (= DeepSeek V4.1 Flash) | Only after the month's Google credits are gone | `oc-ds`, PR-review fallback |

Use Claude bonus quota in Antigravity as a second opinion (`multi-eye-review` eye 2) or when Gemini gets stuck, not as a first choice; it is a separate bar, so it adds capacity rather than replacing Gemini.

### Picking a model inside a tier
- `gemini-helium`: renames, small edits, explanations, commit messages, PR reviews. Cheapest ($1.50 in / $7.50 out per 1M tokens on the API; released 2026-12-18, replaces Gemini 4 Hydrogen).
- `gemini-4-neon`: normal feature work and planning ($3 / $15).
- `gemini-4-carbon`: only for bugs that survived `systematic-debugging` on Neon, or architecture decisions ($4 / $20, thinks longer). On the API it's the most expensive, so it lives in Tier 1 only.
- Gemini 4 thinking tokens bill as output. A long "thinking" answer on Carbon can cost more than several Neon turns.

## Model ID gotchas
- **DeepSeek:** the official API (`api.deepseek.com`) accepts `deepseek-flash` and `deepseek-v4-pro`. `deepseek-flash` *is* V4.1 Flash. The name `deepseek-v4.1-flash` only works on resellers (OpenRouter, Vercel, cloud marketplaces), not with your DeepSeek key.
- **DeepSeek output:** `max_tokens` covers reasoning *and* answer. DeepSeek's own default in thinking mode is 64K (128K at `max` effort), maximum 384K. Never set it lower than 32768 or reasoning gets cut off.
- **OpenCode's hidden cap:** OpenCode sends at most **32000** output tokens to every model unless `OPENCODE_EXPERIMENTAL_OUTPUT_TOKEN_MAX` is set (checked in OpenCode 1.19.6 source). `oc` and `oc-ds` set it to 65536 for each run.
  - **OpenCode Desktop** (the GUI) doesn't read your shell profile. Run `launchctl setenv OPENCODE_EXPERIMENTAL_OUTPUT_TOKEN_MAX 65536` once, then restart the app. It resets on reboot; add it to a login item if you want it permanent.
- **Gemini Helium and Neon** may not be in OpenCode's built-in model list yet; `~/.config/opencode/opencode.jsonc` defines them so they work today.

## Setup
1. Keys go in your shell profile as environment variables, never in a repo file:
   `export GEMINI_API_KEY=...` and `export DEEPSEEK_API_KEY=...`. Or save them once inside OpenCode with `/connect`.
2. `source "$HOME/.gemini/config/plugins/ai-dev-kit/providers/providers.sh"` (add the line to `~/.zshrc`).
3. `ai-which` shows what each command would use.
4. In the Google AI Studio and DeepSeek dashboards, set a spending cap. DeepSeek is your reserve: a cap stops a runaway loop from eating it.

## Daily flow
1. Work in Antigravity (Tier 1). Watch its quota bars.
2. Gemini bar empty → Claude bonus bar in Antigravity, or `oc` in a terminal / OpenCode Desktop on `google/gemini-4-neon` (Tier 2).
3. Google says quota or billing exhausted (HTTP 429 / 403 on every call) → `oc-ds` (Tier 3) until the 1st of next month.
4. PR reviews run on Tier 2 automatically and fall back to Tier 3 by themselves.

## Automated PR reviews (GitHub)
- Files: `project-template/.github/workflows/ai-review.yml` and `.github/scripts/ai-review.sh`. `./install.sh --project DIR --apply` copies them.
- Repo **Settings → Secrets and variables → Actions**: add secret `GEMINI_API_KEY`, optional secret `DEEPSEEK_API_KEY`, optional variable `AI_REVIEW_MODEL` (default `gemini-helium`; `gemini-4-neon` for deeper reviews).
- Runs when a PR is opened as ready, reopened, or moved out of Draft, not on every push. Run it by hand from the Actions tab with a PR number.
- Lockfiles and build output are excluded; diffs over 60,000 characters are cut, and the comment says so.
- It only comments. Treat its findings like any reviewer's: confirm in the code first.
- Fork PRs get no secrets, so it skips them. That's intended: it keeps your keys away from strangers' code.

## What stays the same on every provider
Rules (`AGENTS.md`), skills (`SKILL.md` folders) and project files are plain text, read by Antigravity and OpenCode alike. Switching models never means rewriting your setup.

What doesn't move: Antigravity lifecycle hooks (`guard-bash.py`, `guard-secrets.py`, `stop-check.py`). OpenCode uses its own `permission` rules instead. CI and branch protection on `main` are the guards that work everywhere.

## Guard rails
- Before sending code to an outside API (DeepSeek, Gemini), make sure it contains no secrets or customer data.
- Keep `main` protected on GitHub (require a PR and passing CI). No model can bypass that.
