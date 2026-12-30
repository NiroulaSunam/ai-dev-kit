#!/usr/bin/env bash
# Tests the Antigravity + OpenCode installer inside a throwaway HOME. Nothing real is touched.
set -euo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME/.gemini/config"
unset ANTIGRAVITY_HOME OPENCODE_HOME
fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "pass: $*"; }

# 0. SKILLS-CHEATSHEET.md lists exactly the skills in global/skills (AGENTS.md rule)
CS="$KIT/SKILLS-CHEATSHEET.md"
[ -f "$CS" ] || fail "SKILLS-CHEATSHEET.md missing"
for d in "$KIT"/global/skills/*/; do
  n="$(basename "$d")"
  [ -f "$d/SKILL.md" ] || fail "skill folder $n has no SKILL.md"
  grep -q "^| \`$n\` |" "$CS" || fail "skill $n is not in SKILLS-CHEATSHEET.md"
  grep -q "^name: $n$" "$d/SKILL.md" || fail "skill $n: frontmatter name does not match folder"
done
for n in $(grep -oE '^\| `[a-z0-9-]+` \|' "$CS" | tr -d '|` '); do
  [ -d "$KIT/global/skills/$n" ] || fail "SKILLS-CHEATSHEET.md lists $n but global/skills/$n does not exist"
done
pass "cheatsheet matches global/skills ($(ls -d "$KIT"/global/skills/*/ | wc -l | tr -d ' ') skills)"

# 1. preview changes nothing
"$KIT/install.sh" > "$T/preview.txt"
[ ! -e "$HOME/.gemini/config/plugins/ai-dev-kit" ] || fail "preview created plugin files"
grep -q "would" "$T/preview.txt" || fail "preview printed nothing"
pass "preview changes nothing"

# 2. apply
"$KIT/install.sh" --apply > "$T/apply.txt"
P="$HOME/.gemini/config/plugins/ai-dev-kit"
[ -f "$P/plugin.json" ] || fail "plugin.json link"
[ -f "$P/hooks.json" ] && grep -q 'stop-check.py' "$P/hooks.json" || fail "hooks.json link"
[ -f "$P/hooks/guard-bash.py" ] && [ -f "$P/hooks/stop-check.py" ] || fail "hooks dir link"
[ -f "$P/agents/explorer.md" ] && [ -f "$P/agents/reviewer.md" ] || fail "agents link"
[ -f "$P/rules/AGENTS.md" ] || fail "rules/AGENTS.md link"
[ -d "$P/project-template" ] && [ -f "$P/providers/providers.sh" ] || fail "project-template or providers link"
[ -f "$P/skills/verify/SKILL.md" ] && [ -f "$HOME/.gemini/config/skills/verify/SKILL.md" ] || fail "skill links"
pass "apply links Antigravity plugin and skills"

# 3. idempotent: second run adds nothing
"$KIT/install.sh" --apply > "$T/again.txt"
! grep -q '^done' "$T/again.txt" || fail "second run changed something: $(grep '^done' "$T/again.txt")"
pass "idempotent"

# 4. existing different file is kept, not overwritten
rm "$HOME/.gemini/config/skills/verify"; mkdir "$HOME/.gemini/config/skills/verify"; echo mine > "$HOME/.gemini/config/skills/verify/SKILL.md"
"$KIT/install.sh" --apply > "$T/keep.txt"
grep -q "WARN.*verify.*kept yours" "$T/keep.txt" || fail "no warning for existing skill"
[ "$(cat "$HOME/.gemini/config/skills/verify/SKILL.md")" = "mine" ] || fail "overwrote user skill"
rm -rf "$HOME/.gemini/config/skills/verify"; "$KIT/install.sh" --apply >/dev/null
pass "never overwrites existing files"

# 5. opencode: links rules, skills, OpenCode-format agents; keeps an existing config
mkdir -p "$HOME/.config/opencode"; echo '{"model":"mine/model"}' > "$HOME/.config/opencode/opencode.jsonc"
"$KIT/install.sh" --apply --opencode > "$T/oc.txt"
[ -L "$HOME/.config/opencode/AGENTS.md" ] || fail "opencode AGENTS.md link"
[ -f "$HOME/.config/opencode/skills/teach-mode/SKILL.md" ] || fail "opencode skill link"
grep -q '^mode: subagent' "$HOME/.config/opencode/agents/reviewer.md" || fail "opencode agent is not OpenCode format"
grep -q 'mine/model' "$HOME/.config/opencode/opencode.jsonc" || fail "overwrote user opencode config"
grep -q "kept your OpenCode config" "$T/oc.txt" || fail "no note about kept opencode config"
pass "opencode wiring"

# 6. project template (no CLAUDE.md or .claude/)
R="$T/repo"; mkdir -p "$R/.git"; echo "my rules" > "$R/AGENTS.md"; printf 'node_modules/\n.env' > "$R/.gitignore"
"$KIT/install.sh" --project "$R" > "$T/proj_preview.txt"
[ ! -e "$R/FEATURE-MAP.md" ] || fail "project preview wrote files"
"$KIT/install.sh" --project "$R" --apply >/dev/null
[ "$(cat "$R/AGENTS.md")" = "my rules" ] || fail "overwrote project AGENTS.md"
[ ! -e "$R/CLAUDE.md" ] && [ ! -e "$R/.claude" ] || fail "project template created Claude files"
[ -f "$R/.github/workflows/ci.yml" ] && [ -f "$R/FEATURE-MAP.md" ] && [ -f "$R/.github/workflows/ai-review.yml" ] && [ -f "$R/.github/scripts/ai-review.sh" ] || fail "template files"
grep -qxF '.DS_Store' "$R/.gitignore" || fail "gitignore lines"
[ "$(grep -cxF 'node_modules/' "$R/.gitignore")" = 1 ] || fail "duplicated gitignore line"
"$KIT/install.sh" --project "$R" --apply > "$T/proj2.txt"
! grep -q '^done' "$T/proj2.txt" || fail "project not idempotent"
pass "project template"

# 7. check, then remove only our links
"$KIT/install.sh" --check > "$T/check.txt"
grep -q "hook tests pass" "$T/check.txt" || fail "check output"
"$KIT/install.sh" --remove --apply >/dev/null
[ ! -e "$P/plugin.json" ] && [ ! -e "$P/hooks.json" ] && [ ! -e "$P/project-template" ] && [ ! -e "$P/providers" ] && [ ! -e "$HOME/.gemini/config/skills/verify" ] || fail "remove left Antigravity links"
[ ! -e "$HOME/.config/opencode/skills/verify" ] && [ -f "$HOME/.config/opencode/opencode.jsonc" ] || fail "opencode remove wrong"
pass "remove touches only kit links"
echo "ALL INSTALLER TESTS PASSED"
