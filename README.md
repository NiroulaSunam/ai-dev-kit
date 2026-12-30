# ai-dev-kit

A compact, tested AI-coding setup for **Antigravity** and **OpenCode** (Gemini + DeepSeek). One source of truth in plain files, portable across laptops, with deterministic Python guard hooks that fail safe.

This is the live kit I daily-drive and evolve as I work. Fork it and tweak `global/AGENTS.md` for your own stack and learning preferences.

## What is inside

| Folder / File | What it is |
| --- | --- |
| `global/AGENTS.md` | Personal rulebook loaded across every project |
| `global/skills/` | Fourteen concise, reusable `SKILL.md` workflows (indexed in [SKILLS-CHEATSHEET.md](./SKILLS-CHEATSHEET.md)) |
| `global/antigravity/` | Native Antigravity plugin manifest, `hooks.json`, and `explorer` / `reviewer` agents |
| `global/opencode/` | OpenCode config (Tier 2 Gemini / Tier 3 DeepSeek) and OpenCode-format agents |
| `global/hooks/` | Three tested Antigravity lifecycle hooks (`guard-bash.py`, `guard-secrets.py`, `stop-check.py`) |
| `project-template/` | Per-repo `AGENTS.md`, `FEATURE-MAP.md`, CI workflow, AI PR-review workflow, PR template |
| `providers/` | `oc` / `oc-ds` switchers, tiered provider routing guide, and evaluation template |
| `tests/` | Unit tests proving the hooks, installer, and AI PR-review script work |

## New laptop quick start

```bash
git clone https://github.com/NiroulaSunam/ai-dev-kit.git ~/ai-dev-kit
cd ~/ai-dev-kit
./install.sh                    # preview only: prints what it would link
./install.sh --apply --opencode # link into Antigravity + OpenCode
./install.sh --check            # verify links, skills, hooks, and tests
```

Optional shell helpers (`oc`, `oc-ds`, `ai-which`):

```bash
echo 'source "$HOME/.gemini/config/plugins/ai-dev-kit/providers/providers.sh"' >> ~/.zshrc
```

Per repository:

```bash
./install.sh --project ~/code/my-app            # preview
./install.sh --project ~/code/my-app --apply    # copy missing template files
# open the repo in Antigravity and run: /project-init
```

The installer never overwrites existing files, uses portable symlinks, and `--remove --apply` removes only links created by this kit.

## Daily workflow

1. `git switch -c feature/12-short-name`
2. For anything non-trivial: `plan-feature`, approve, build in small steps.
3. `verify` until clean (real checks + empirical runtime proof). `review-changes` (or `multi-eye-review` for risky diffs). Full workflow order: [SKILLS-CHEATSHEET.md](./SKILLS-CHEATSHEET.md).
4. `commit-and-pr` opens a Draft PR. You review and merge it yourself.
5. For a GitHub issue end to end: `work-issue`.

## Provider routing

Tier 1 **Antigravity** (subscription) → Tier 2 `oc` (OpenCode on expiring Google API credits) → Tier 3 `oc-ds` (OpenCode on non-expiring DeepSeek credits). See [providers/PROVIDERS.md](./providers/PROVIDERS.md).

## How it grows over time

- **Update every few months:** add new lint rules, regression guardrails, skills, or hook patterns as real mistakes happen.
- **Keep it honest:** run the test suite before committing (`SKILLS-CHEATSHEET.md` must stay in sync with `global/skills/`, enforced by `tests/test_install.sh`):

```bash
python3 -I tests/test_hooks.py && bash tests/test_install.sh && bash tests/test_ai_review.sh
```

- **Sync a new machine:** `git pull && ./install.sh --apply --opencode && ./install.sh --check`.

## References & Credits

- **[obra/superpowers](https://github.com/obra/superpowers)** (MIT) — `systematic-debugging` and `test-driven-development` are condensed adaptations (original MIT `LICENSE` files included inside each skill folder).
- **Lauren Tan (`pstack`)** — Inspired `teach-mode` and the "why it's built this way" engineering mindset.
- **Andrej Karpathy** — Inspired the simplicity-first, surgical-change, and verification-driven coding guidelines.

## License

[MIT License](./LICENSE) © 2026 Sunam Niroula.
