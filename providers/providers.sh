# ai-dev-kit provider switcher. Source this from ~/.zshrc or ~/.bashrc:
#   source "$HOME/.gemini/config/plugins/ai-dev-kit/providers/providers.sh"
#
# It only defines functions. Nothing runs until you call one, no key is stored
# in any file, and each command sets its variables for that one run only.
#
# Priority (see PROVIDERS.md):
#   Tier 1  Antigravity app (subscription): gemini-4-neon / gemini-helium / gemini-4-carbon,
#           plus its separate Claude bonus quota. GUI only, nothing to run here.
#   Tier 2  oc       OpenCode on Google API credits (gemini-4-neon; AI_OC_MODEL=google/gemini-helium oc for fast work)
#   Tier 3  oc-ds    OpenCode on DeepSeek API (deepseek-flash = V4.1 Flash), when Google credits run out
#   ai-which         Show what each command would use right now.

# OpenCode caps output at 32000 tokens unless this is set; DeepSeek and Gemini reasoning needs more.
AI_OUTPUT_TOKEN_MAX="${AI_OUTPUT_TOKEN_MAX:-65536}"

oc() {
  if [ -z "${GEMINI_API_KEY:-}${GOOGLE_GENERATIVE_AI_API_KEY:-}${GOOGLE_API_KEY:-}" ]; then
    echo "oc: no Google key in this shell; OpenCode will use the key saved with /connect (if any)." >&2
  fi
  env OPENCODE_EXPERIMENTAL_OUTPUT_TOKEN_MAX="$AI_OUTPUT_TOKEN_MAX" \
    opencode --model "${AI_OC_MODEL:-google/gemini-4-neon}" "$@"
}

oc-ds() {
  if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
    echo "oc-ds: no DEEPSEEK_API_KEY in this shell; OpenCode will use the key saved with /connect (if any)." >&2
  fi
  env OPENCODE_EXPERIMENTAL_OUTPUT_TOKEN_MAX="$AI_OUTPUT_TOKEN_MAX" \
    opencode --model "deepseek/${AI_DS_MODEL:-deepseek-flash}" "$@"
}

ai-which() {
  echo "Tier 1 Antigravity -> GUI app (subscription quota bars; Claude bonus quota is separate)"
  echo "Tier 2 oc     -> opencode: $(command -v opencode 2>/dev/null || echo 'not installed'), model ${AI_OC_MODEL:-google/gemini-4-neon}, Google key in shell: $([ -n "${GEMINI_API_KEY:-}${GOOGLE_GENERATIVE_AI_API_KEY:-}${GOOGLE_API_KEY:-}" ] && echo yes || echo 'no (uses /connect)')"
  echo "Tier 3 oc-ds  -> opencode on deepseek/${AI_DS_MODEL:-deepseek-flash}, DEEPSEEK_API_KEY in shell: $([ -n "${DEEPSEEK_API_KEY:-}" ] && echo yes || echo 'no (uses /connect)')"
  echo "Output token cap for oc/oc-ds: $AI_OUTPUT_TOKEN_MAX"
}
