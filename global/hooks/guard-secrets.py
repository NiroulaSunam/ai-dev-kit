#!/usr/bin/env python3
"""PreToolUse hook for Antigravity's read_file, write_file, and edit_file tools.

Blocks:
  1. reading or writing a real .env file (use .env.example with fake values instead)
  2. reading sensitive key/credential files (.pem, .key, id_rsa, .npmrc, etc.)
  3. writing text that looks like a live secret (API key, token, private key)

Prints {"decision": "deny", "reason": ...} and exits 0 to block, or {} to allow.
Fails open on its own bugs.
"""
import json
import re
import sys

PATTERNS = [
    (r"-----BEGIN (?:RSA |EC |OPENSSH |DSA |PGP )?PRIVATE KEY-----", "a private key"),
    (r"\bAKIA[0-9A-Z]{16}\b", "an AWS access key id"),
    (r"\bgh[pousr]_[A-Za-z0-9]{36,}\b", "a GitHub token"),
    (r"\bgithub_pat_[A-Za-z0-9_]{50,}\b", "a GitHub token"),
    (r"\bsk-[A-Za-z0-9_-]{24,}\b", "an API secret key (sk-...)"),
    (r"\bAIza[0-9A-Za-z_-]{35}\b", "a Google API key"),
    (r"\bxox[abprs]-[A-Za-z0-9-]{10,}\b", "a Slack token"),
    (r"\bsbp_[A-Za-z0-9]{40,}\b", "a Supabase access token"),
]


SENSITIVE_READ_EXTS = (".pem", ".key", ".p12", ".pfx")
SENSITIVE_READ_NAMES = {".npmrc", ".netrc"}


def deny(message):
    print(json.dumps({"decision": "deny", "reason": f"guard-secrets: {message}"}))
    sys.exit(0)


def is_secret_env(name):
    return name.startswith(".env") and not name.endswith((".example", ".sample", ".template"))


def is_sensitive_read_path(path, name):
    low_path = path.lower()
    low_name = name.lower()
    if is_secret_env(name):
        return True
    if low_name.endswith(SENSITIVE_READ_EXTS) or low_name in SENSITIVE_READ_NAMES:
        return True
    if "credentials" in low_name or low_name.startswith(("id_rsa", "id_ed25519")):
        return True
    return "/.ssh/" in low_path


def texts_of(tool_input):
    for key in ("Content", "Replacement"):
        if isinstance(tool_input.get(key), str):
            yield tool_input[key]
    for edit in (tool_input.get("Edits") or []):
        if isinstance(edit, dict) and isinstance(edit.get("Replacement"), str):
            yield edit["Replacement"]


def main():
    try:
        event = json.load(sys.stdin)
        tool_call = event.get("toolCall") or {}
        tool_name = str(tool_call.get("name", ""))
        tool_input = tool_call.get("args") or {}
        path = str(tool_input.get("Path", ""))
    except Exception:
        print("{}")
        sys.exit(0)
    name = path.rstrip("/").split("/")[-1]
    if tool_name == "read_file":
        if is_sensitive_read_path(path, name):
            deny(f"reading {name} is blocked because it may hold secrets or private keys.")
        print("{}")
        sys.exit(0)
    if is_secret_env(name):
        deny(f"{name} holds real secrets, so I will not write it. Create .env.example with fake values "
             "and ask the user to create their own .env.local.")
    for text in texts_of(tool_input):
        for pattern, label in PATTERNS:
            if re.search(pattern, text):
                deny(f"this text contains what looks like {label}. Never put secrets in code. "
                     "Read it from an environment variable (process.env.NAME) and document the name in .env.example.")
    print("{}")
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception:
        print("{}")
        sys.exit(0)
