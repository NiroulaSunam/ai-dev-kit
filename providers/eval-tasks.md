# One-week provider test

Goal: decide with your own work, not with benchmarks. Cost: about an hour of setup.

## Rules
- Pick 5 real tasks from your own repos. Use the same text of each task for every provider.
- Run each task on each provider you want to compare, starting from a clean branch each time (`git switch -c eval/<task>-<provider>`).
- Use the same skills (`/plan-feature`, `/verify`). Do not give one provider extra help.
- Do not look at the score until all runs are done.

## Suggested tasks
1. Explain an unfamiliar file in one of your repos and say what would break if a function were removed.
2. Fix a real bug or lint/type error.
3. Add a small feature touching 2 to 4 files (for example a form with validation).
4. Write tests for something that has none.
5. Review one of your own recent diffs and list real problems.

## Log (copy a row per run)

| Task | Provider/model | Passed verify? (y/n) | My edits needed (0-3) | Wrong or invented things? | Minutes | Usage used (limit % or $) | Notes |
|---|---|---|---|---|---|---|---|

## Reading the result
- Quality: count passes and wrong claims first. A cheap run that needs a rewrite is not cheap.
- Cost: for a plan, note the percentage of the usage window used. For API, note dollars from the provider dashboard.
- Speed: only matters if you wait on it.
- Decide: one provider for planning/review, one for routine work, or switch. Write down the decision and the date, and re-test in three months.
