#!/usr/bin/env bash
# ai-dev-kit installer (Antigravity + OpenCode). Safe by default: prints what it would do.
#
#   ./install.sh                    preview the global Antigravity install
#   ./install.sh --apply            do it
#   ./install.sh --apply --opencode also wire OpenCode (Gemini API / DeepSeek) to the same rules, skills and agents
#   ./install.sh --project DIR      preview adding the project template to a repo
#   ./install.sh --project DIR --apply
#   ./install.sh --check            report what is installed and what is missing
#   ./install.sh --remove [--apply] remove only the links this kit made
#
# Never overwrites a file you already have. Existing files are kept and reported.
# Works with macOS bash 3.2 and Linux bash.

set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ANTIGRAVITY_HOME="${ANTIGRAVITY_HOME:-$HOME/.gemini/config}"
PLUGIN_DIR="$ANTIGRAVITY_HOME/plugins/ai-dev-kit"
OPENCODE_HOME="${OPENCODE_HOME:-$HOME/.config/opencode}"

APPLY=0; OPENCODE=0; CHECK=0; REMOVE=0; PROJECT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --opencode) OPENCODE=1 ;;
    --check) CHECK=1 ;;
    --remove) REMOVE=1 ;;
    --project) shift; PROJECT="${1:-}"; [ -n "$PROJECT" ] || { echo "ERROR: --project needs a folder" >&2; exit 2; } ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "ERROR: unknown option: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

WARN=0
say()  { printf '%s\n' "$*"; }
warn() { WARN=$((WARN + 1)); printf 'WARN  %s\n' "$*"; }
doit() { # doit "description" cmd args...
  local desc="$1"; shift
  if [ "$APPLY" = 1 ]; then "$@"; say "done   $desc"; else say "would  $desc"; fi
}

link() { # link SOURCE DESTINATION : symlink, never replace a real file
  local src="$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then say "ok     $dst"; return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then warn "$dst already exists and is not from this kit; kept yours"; return; fi
  doit "link $dst -> $src" bash -c 'mkdir -p "$(dirname "$2")" && ln -s "$1" "$2"' _ "$src" "$dst"
}

unlink_ours() { # remove a symlink only if it points into this kit
  local dst="$1"
  if [ -L "$dst" ]; then
    case "$(readlink "$dst")" in
      "$KIT"|"$KIT"/*) doit "remove $dst" rm "$dst" ;;
      *) say "skip   $dst (not from this kit)" ;;
    esac
  fi
}

each_item() { # each_item DIR : print entries (not hidden) one per line
  local d="$1" f
  [ -d "$d" ] || return 0
  for f in "$d"/*; do [ -e "$f" ] && printf '%s\n' "$f"; done
}

require_python() { command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 is required (hooks use it)." >&2; exit 1; }; }

# ----------------------------------------------------------------- remove
if [ "$REMOVE" = 1 ]; then
  say "Removing links made by this kit ($( [ "$APPLY" = 1 ] && echo apply || echo preview ))"
  unlink_ours "$PLUGIN_DIR/plugin.json"
  unlink_ours "$PLUGIN_DIR/hooks.json"
  unlink_ours "$PLUGIN_DIR/agents"
  unlink_ours "$PLUGIN_DIR/hooks"
  unlink_ours "$PLUGIN_DIR/skills"
  unlink_ours "$PLUGIN_DIR/project-template"
  unlink_ours "$PLUGIN_DIR/providers"
  unlink_ours "$PLUGIN_DIR/rules/AGENTS.md"
  for f in $(each_item "$KIT/global/skills"); do unlink_ours "$ANTIGRAVITY_HOME/skills/$(basename "$f")"; done
  unlink_ours "$OPENCODE_HOME/AGENTS.md"
  for f in $(each_item "$KIT/global/skills"); do unlink_ours "$OPENCODE_HOME/skills/$(basename "$f")"; done
  for f in $(each_item "$KIT/global/opencode/agents"); do unlink_ours "$OPENCODE_HOME/agents/$(basename "$f")"; done
  say "Left alone: $OPENCODE_HOME/opencode.jsonc and any user-modified files."
  [ "$APPLY" = 1 ] || say "Preview only. Add --apply to do it."
  exit 0
fi

# ------------------------------------------------------------------ check
if [ "$CHECK" = 1 ]; then
  require_python
  ok()  { printf 'ok     %s\n' "$*"; }
  bad() { printf 'MISSING %s\n' "$*"; WARN=$((WARN + 1)); }
  [ -e "$PLUGIN_DIR/plugin.json" ] && ok "antigravity plugin.json" || bad "antigravity plugin.json (run ./install.sh --apply)"
  [ -e "$PLUGIN_DIR/hooks.json" ] && grep -q 'guard-bash.py' "$PLUGIN_DIR/hooks.json" && grep -q 'stop-check.py' "$PLUGIN_DIR/hooks.json" && ok "antigravity hooks.json (guard-bash, guard-secrets, stop-check)" || bad "antigravity hooks.json incomplete"
  [ -e "$PLUGIN_DIR/hooks/stop-check.py" ] && ok "antigravity hooks directory" || bad "antigravity hooks directory"
  [ -e "$PLUGIN_DIR/agents/explorer.md" ] && [ -e "$PLUGIN_DIR/agents/reviewer.md" ] && ok "antigravity agents" || bad "antigravity agents"
  [ -e "$PLUGIN_DIR/project-template/AGENTS.md" ] && ok "antigravity project-template" || bad "antigravity project-template"
  [ -e "$PLUGIN_DIR/providers/providers.sh" ] && ok "antigravity providers" || bad "antigravity providers"
  [ -e "$PLUGIN_DIR/rules/AGENTS.md" ] && ok "global rules (AGENTS.md)" || bad "global rules (AGENTS.md)"
  for f in $(each_item "$KIT/global/skills"); do
    n="$(basename "$f")"
    [ -e "$ANTIGRAVITY_HOME/skills/$n/SKILL.md" ] && ok "skill $n" || bad "skill $n"
  done
  if [ -d "$OPENCODE_HOME" ]; then
    for f in $(each_item "$KIT/global/skills"); do
      n="$(basename "$f")"
      [ -e "$OPENCODE_HOME/skills/$n/SKILL.md" ] && ok "opencode skill $n" || bad "opencode skill $n (run ./install.sh --apply --opencode)"
    done
  fi
  python3 -I "$KIT/tests/test_hooks.py" >/dev/null 2>&1 && ok "hook tests pass" || bad "hook tests failed (python3 -I tests/test_hooks.py)"
  command -v opencode >/dev/null 2>&1 && ok "opencode installed" || say "note   opencode not installed (optional Tier 2/3 CLI)"
  command -v gh       >/dev/null 2>&1 && ok "gh installed"       || say "note   gh (GitHub CLI) not installed; PR skills need it"
  [ -n "${DEEPSEEK_API_KEY:-}" ] && ok "DEEPSEEK_API_KEY is set (value not shown)" || say "note   DEEPSEEK_API_KEY not set (only needed for oc-ds)"
  [ "$WARN" = 0 ] && say "All good." || say "$WARN item(s) need attention."
  exit 0
fi

# ---------------------------------------------------------------- project
if [ -n "$PROJECT" ]; then
  [ -d "$PROJECT" ] || { echo "ERROR: $PROJECT is not a folder" >&2; exit 1; }
  PROJECT="$(cd "$PROJECT" && pwd -P)"
  [ -d "$PROJECT/.git" ] || warn "$PROJECT is not a git repository (continuing)"
  say "Project template -> $PROJECT ($( [ "$APPLY" = 1 ] && echo apply || echo preview ))"
  T="$KIT/project-template"
  copy_if_absent() { # relative path
    local rel="$1"
    if [ -e "$PROJECT/$rel" ]; then say "keep   $rel (already exists)"; return; fi
    if [ ! -e "$T/$rel" ]; then warn "template file $rel is missing from the kit; skipped"; return; fi
    doit "create $rel" bash -c 'mkdir -p "$(dirname "$2")" && cp "$1" "$2"' _ "$T/$rel" "$PROJECT/$rel"
  }
  copy_if_absent "AGENTS.md"
  copy_if_absent "FEATURE-MAP.md"
  copy_if_absent ".github/workflows/ci.yml"
  copy_if_absent ".github/pull_request_template.md"
  copy_if_absent ".github/workflows/ai-review.yml"
  copy_if_absent ".github/scripts/ai-review.sh"
  GI="$PROJECT/.gitignore"
  missing=""
  while IFS= read -r line || [ -n "$line" ]; do
    [ -z "$line" ] && continue
    grep -qxF "$line" "$GI" 2>/dev/null || missing="$missing$line
"
  done < "$T/gitignore-additions.txt"
  if [ -n "$missing" ]; then
    if [ "$APPLY" = 1 ]; then
      { [ -s "$GI" ] && [ -n "$(tail -c1 "$GI")" ] && echo; printf '# added by ai-dev-kit\n%s' "$missing"; } >> "$GI"
      say "done   appended missing lines to .gitignore"
    else
      say "would  append to .gitignore:"; printf '%s' "$missing" | sed 's/^/         /'
    fi
  else
    say "ok     .gitignore already has every line"
  fi
  say ""
  say "Next: open the repo in Antigravity and run /project-init to fill AGENTS.md from the real project."
  [ "$APPLY" = 1 ] || say "Preview only. Add --apply to do it."
  exit 0
fi

# ----------------------------------------------------------------- global
require_python
say "Installing the global kit from $KIT ($( [ "$APPLY" = 1 ] && echo apply || echo preview ))"

link "$KIT/global/antigravity/plugin.json" "$PLUGIN_DIR/plugin.json"
link "$KIT/global/antigravity/hooks.json" "$PLUGIN_DIR/hooks.json"
link "$KIT/global/antigravity/agents" "$PLUGIN_DIR/agents"
link "$KIT/global/hooks" "$PLUGIN_DIR/hooks"
link "$KIT/global/skills" "$PLUGIN_DIR/skills"
link "$KIT/project-template" "$PLUGIN_DIR/project-template"
link "$KIT/providers" "$PLUGIN_DIR/providers"
link "$KIT/global/AGENTS.md" "$PLUGIN_DIR/rules/AGENTS.md"
for f in $(each_item "$KIT/global/skills"); do link "$f" "$ANTIGRAVITY_HOME/skills/$(basename "$f")"; done

if [ "$OPENCODE" = 1 ]; then
  say "OpenCode: same rules and skills, OpenCode-format agents"
  link "$KIT/global/AGENTS.md" "$OPENCODE_HOME/AGENTS.md"
  for f in $(each_item "$KIT/global/skills"); do link "$f" "$OPENCODE_HOME/skills/$(basename "$f")"; done
  for f in $(each_item "$KIT/global/opencode/agents"); do link "$f" "$OPENCODE_HOME/agents/$(basename "$f")"; done
  if [ -e "$OPENCODE_HOME/opencode.jsonc" ] || [ -e "$OPENCODE_HOME/opencode.json" ]; then
    say "note   kept your OpenCode config; compare it with $KIT/global/opencode/opencode.jsonc"
  else
    doit "create $OPENCODE_HOME/opencode.jsonc (Tier 2 Gemini, Tier 3 DeepSeek)" bash -c 'mkdir -p "$(dirname "$2")" && cp "$1" "$2"' _ "$KIT/global/opencode/opencode.jsonc" "$OPENCODE_HOME/opencode.jsonc"
  fi
fi

say ""
say "Shell helpers (optional, one line in ~/.zshrc):"
say "  source \"\$HOME/.gemini/config/plugins/ai-dev-kit/providers/providers.sh\""
if [ "$APPLY" = 1 ]; then say "Installed. Restart Antigravity, then run: ./install.sh --check"
else say "Preview only. Add --apply to do it."; fi
[ "$WARN" = 0 ] || say "$WARN warning(s) above need your attention."
