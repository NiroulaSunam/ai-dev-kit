#!/usr/bin/env bash
# Tests project-template/.github/scripts/ai-review.sh against a local fake API. No real keys, no network.
set -euo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
S="$KIT/project-template/.github/scripts/ai-review.sh"
T="$(mktemp -d)"; PID=""
trap '[ -n "$PID" ] && kill "$PID" 2>/dev/null; rm -rf "$T"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "pass: $*"; }
command -v jq >/dev/null || { echo "skip: jq not installed"; exit 0; }

cat > "$T/fake.py" <<'PY'
import http.server, json, os, sys
def mode(): return open(sys.argv[2]).read().strip()
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        open(os.path.join(sys.argv[3], "last_" + ("gemini" if "generateContent" in self.path else "deepseek") + ".json"), "w").write(json.dumps({"path": self.path, "body": body}))
        m = mode()
        if "generateContent" in self.path:
            if m == "gemini_down":
                self.send_response(429); self.end_headers(); self.wfile.write(b'{"error":"quota"}'); return
            out = {"candidates": [{"content": {"parts": [{"text": "thinking...", "thought": True}, {"text": "GEMINI-REVIEW Verdict: ready"}]}}]}
        else:
            out = {"choices": [{"message": {"content": "DEEPSEEK-REVIEW Verdict: ready"}}]}
        self.send_response(200); self.send_header("Content-Type", "application/json"); self.end_headers()
        self.wfile.write(json.dumps(out).encode())
http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY
PORT=$(( 20000 + RANDOM % 20000 ))
echo ok > "$T/mode"
python3 -I "$T/fake.py" "$PORT" "$T/mode" "$T" & PID=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT" 2>/dev/null && break; sleep 0.1; done

printf 'diff --git a/a.ts b/a.ts\n+const x = 1 // added helper\n' > "$T/diff"
run() { env -i PATH="$PATH" HOME="$T" DRY_RUN=1 DIFF_FILE="$T/diff" \
  GEMINI_BASE_URL="http://127.0.0.1:$PORT" DEEPSEEK_BASE_URL="http://127.0.0.1:$PORT" "$@" bash "$S"; }

# 1. no keys: skip quietly, exit 0
out=$(run 2>&1) || fail "no-key run exited non-zero"
echo "$out" | grep -q "Skipping" || fail "no-key run did not skip"
pass "skips when no secrets (fork PRs)"

# 2. Gemini works: its answer is used, thought parts dropped, default model gemini-helium
out=$(run GEMINI_API_KEY=g DEEPSEEK_API_KEY=d 2>/dev/null) || fail "gemini run failed"
echo "$out" | grep -q "GEMINI-REVIEW" || fail "gemini answer missing"
echo "$out" | grep -q "thinking" && fail "thought text leaked into comment"
grep -q '/models/gemini-helium:generateContent' "$T/last_gemini.json" || fail "default model not gemini-helium"
pass "uses Gemini first, hides thinking, default gemini-helium"

# 3. Gemini quota exhausted: falls back to DeepSeek with max_tokens >= 32768 and model deepseek-flash
echo gemini_down > "$T/mode"
out=$(run GEMINI_API_KEY=g DEEPSEEK_API_KEY=d 2>/dev/null) || fail "fallback run failed"
echo "$out" | grep -q "DEEPSEEK-REVIEW" || fail "deepseek fallback not used"
python3 -I - "$T/last_deepseek.json" <<'PY' || fail "deepseek request wrong"
import json, sys
b = json.load(open(sys.argv[1]))["body"]
assert b["model"] == "deepseek-flash", b["model"]
assert b["max_tokens"] >= 32768, b["max_tokens"]
assert "<diff>" in b["messages"][0]["content"]
PY
pass "falls back to DeepSeek (deepseek-flash, max_tokens >= 32768)"

# 4. big diff is cut and the comment says so
echo ok > "$T/mode"
head -c 5000 /dev/zero | tr '\0' 'x' > "$T/diff"
out=$(run GEMINI_API_KEY=g MAX_DIFF_CHARS=1000 2>/dev/null) || fail "truncation run failed"
echo "$out" | grep -q "cut at 1000 characters" || fail "truncation not reported"
pass "caps diff size to protect credits"
echo "ALL AI-REVIEW TESTS PASSED"
