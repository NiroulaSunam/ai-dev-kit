#!/usr/bin/env python3
"""Stop hook for Antigravity: if the agent edited code this turn without running a check, continue once.

Reads the Stop event JSON on stdin. Printing
{"decision": "continue", "reason": ...} makes Antigravity re-enter the loop once.
`continuationActive` is true on the second pass to prevent an endless loop.
Fails open: any problem reading the transcript prints {} and exits 0.
"""
import json
import re
import sys

CODE_EXT = (".js", ".jsx", ".ts", ".tsx", ".mjs", ".cjs", ".py", ".go", ".rs", ".sh", ".css", ".prisma", ".sql")
EDIT_TOOLS = {"edit_file", "write_file"}
CHECK = re.compile(
    r"(?:^|[\s;&|])(?:"
    r"(?:npm|pnpm|yarn|bun)\s+(?:run\s+)?(?:lint|test|typecheck|build|check|verify|vitest)"
    r"|npx\s+(?:tsc|eslint|vitest|jest|prettier\s+--check|next\s+build)"
    r"|(?:bash\s+|sh\s+)?(?:\./)?scripts/verify\.sh\b"
    r"|(?:python3?(?:\s+-I)?|bash|sh)\s+(?:\./)?tests/test_[\w-]+\.(?:py|sh)\b"
    r"|(?:\./)?install\.sh\s+--check\b"
    r"|(?:tsc|eslint|vitest|jest|pytest|ruff|mypy)\b"
    r"|python3?\s+-m\s+(?:pytest|unittest)"
    r"|go\s+(?:test|vet|build)|cargo\s+(?:test|check|clippy)"
    r")"
)


def unquote_arg(val):
    if isinstance(val, str) and val.startswith('"') and val.endswith('"'):
        try:
            decoded = json.loads(val)
            if isinstance(decoded, str):
                return decoded
        except ValueError:
            pass
    return val if isinstance(val, str) else ""


def unverified_edit(transcript_path):
    last_edit = None
    with open(transcript_path, errors="replace") as handle:
        for line in handle:
            try:
                record = json.loads(line)
            except ValueError:
                continue
            rec_type = record.get("type")
            if rec_type == "USER_INPUT":
                last_edit = None
                continue
            if rec_type != "PLANNER_RESPONSE":
                continue
            for call in record.get("tool_calls") or []:
                if not isinstance(call, dict):
                    continue
                name = call.get("name", "")
                args = call.get("args") or {}
                if name in EDIT_TOOLS:
                    path = unquote_arg(args.get("Path", ""))
                    if path.endswith(CODE_EXT):
                        last_edit = path
                elif name == "run_command" and last_edit:
                    cmd = unquote_arg(args.get("CommandLine", ""))
                    if CHECK.search(cmd):
                        last_edit = None
    return last_edit


def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        print("{}")
        return
    reason = event.get("terminationReason")
    if event.get("continuationActive") or (reason and reason != "NO_TOOL_CALL") or not event.get("transcriptPath"):
        print("{}")
        return
    path = unverified_edit(event["transcriptPath"])
    if path:
        print(json.dumps({
            "decision": "continue",
            "reason": (f"You edited {path} but ran no lint, typecheck, test, verify or build this turn. "
                       "Run the relevant check and report the result, or say plainly what is unverified."),
        }))
        return
    print("{}")


if __name__ == "__main__":
    try:
        main()
    except Exception:
        print("{}")
