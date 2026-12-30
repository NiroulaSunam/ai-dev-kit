---
name: commit-and-pr
description: Use when I ask to commit and open a Draft PR or type /commit-and-pr. Commits current work on a feature branch and opens a Draft pull request. Never merges.
argument-hint: [optional PR title]
---

Turn the current work into clean commits and a Draft PR. Never merge. Never mark ready for review.

1. `git status` and `git branch --show-current`. If on `main` or `master`, stop and create a branch first: `feature/<issue>-<slug>` or `fix/<slug>`. If there are no changes, say so and stop.
2. Run the `verify` skill. If anything fails, stop and report. Do not commit failing work.
3. `git diff` to read what will be committed. Stage only files that belong to this change, by name. Never stage `.env*` files, build output or editor junk. If unrelated changes are mixed in, tell me and ask.
4. Show me the list of staged files and the proposed commit message(s). Wait for my OK.
5. Commit with a Conventional Commit message (`feat:`, `fix:`, `docs:`, `chore:`), imperative, under 72 characters, with a short body if the why is not obvious. One idea per commit. Never use `--no-verify`.
6. `git push -u origin <branch>`. Never push to `main` or `master`.
7. Open a Draft PR with `gh pr create --draft --base <default branch>`. If `.github/pull_request_template.md` exists, fill every section from the diff: what changed, why, how it was tested, screenshots needed. Title from `$1` if given, otherwise from the commits. Add `Closes #<n>` if the branch name has an issue number.
8. Print the PR URL, then stop: "PR opened as Draft. Review it and merge it yourself when ready."
