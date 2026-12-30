# Feature map

Short pointers for humans and agents. Keep it under ~80 lines. Update it in the same change when a feature moves, a gotcha is found or a verify command changes.

## Verify locally
| Check | Command |
| --- | --- |
| Everything | `{{pnpm verify}}` |
| One test file | `{{pnpm test path/to/file -t "name"}}` |
| Run the app | `{{pnpm dev}}` then open `{{http://localhost:3000}}` |

## Features
| Feature | Where it lives | How to check it by hand |
| --- | --- | --- |
| {{Auth / sign-in}} | `{{app/(auth)/, lib/auth.ts}}` | {{sign in with the seed user}} |
| {{Example feature}} | `{{path}}` | {{what to click or call}} |

## Architecture gotchas
<!-- One line each: the trap, and the rule that avoids it. -->
- {{Example: server actions must check the session themselves; middleware does not cover them.}}

## Data and environment
- {{Database, migrations folder, seed command, required env vars (names only, never values).}}
