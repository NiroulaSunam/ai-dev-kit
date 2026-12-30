# ai-dev-kit repository rules

- Whenever a skill folder in `global/skills/` is added, renamed, or removed, update `SKILLS-CHEATSHEET.md` in the same change at the right workflow step, with one line on what it does and when to use it. `tests/test_install.sh` fails if they disagree.
- Run `./tests/test_install.sh` and `python3 tests/test_hooks.py` before finishing changes to this repo.
