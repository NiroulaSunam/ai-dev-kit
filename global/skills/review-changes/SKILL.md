---
name: review-changes
description: Use when I ask for a review of my changes, a branch, a diff or a pull request, or ask "is this ready to merge". Read-only; reports findings by severity and never edits or posts anything.
---

Review only. Do not edit files, push, comment on the PR or approve anything.

1. **Pick the target.** If I gave a PR number, use `gh pr diff <n>` and `gh pr view <n>`. Otherwise review the current branch against the default branch (`git diff <base>...HEAD`). If there is nothing to review, say so.
2. **Get the intent.** Read the PR description, linked issue or commit messages. If the goal is unclear, state your assumption.
3. **Hand the diff to the `reviewer` agent.** Paste the full diff text and the intent into its prompt. It has no shell, so it cannot fetch the diff itself.
4. **Check the results yourself.** Open the files behind each finding and confirm it is real before reporting it. Drop findings you cannot confirm or label them "suspected".
5. **Report:** blockers first, then should-fix, then nits, each with `path:line`, the concrete failure and the smallest fix. Then "Checks status" (from `gh pr checks` if available) and "Not reviewed".
6. **Decision line:** ready, ready after fixes, or not ready, with the single most important reason.

Posting review comments is my decision. Offer the text; do not post it. For auth, payment, migration or other risky diffs, use `multi-eye-review` instead.

## Receiving review feedback
When I paste PR, teammate, or AI review comments:
1. Verify each claim against the real code before agreeing or editing.
2. Sort into real bugs/risks vs. style nitpicks vs. wrong or over-engineered suggestions.
3. Push back briefly (with `path:line` evidence) on suggestions that are inaccurate or out of scope.
4. Fix only confirmed issues, smallest diff, then run `verify`.
