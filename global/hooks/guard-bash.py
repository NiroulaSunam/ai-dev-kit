#!/usr/bin/env python3
"""PreToolUse hook for Antigravity's run_command tool.

Reads the tool call as JSON on stdin. Prints {"decision": "deny", "reason": ...}
and exits 0 to block, or {} and exits 0 to allow.

This is a guardrail, not a wall: it catches common slips and destructive
commands. It fails OPEN on its own bugs so a broken hook never locks you out.
"""
import json
import re
import shlex
import subprocess
import sys

PROTECTED = {"main", "master"}
ENV_READERS = {"cat", "less", "more", "head", "tail", "grep", "rg", "egrep", "sed", "awk",
               "bat", "source", ".", "cp", "mv", "scp", "xxd", "strings", "base64"}
DB_DESTRUCTIVE = [
    (r"prisma\s+migrate\s+reset", "prisma migrate reset wipes the database"),
    (r"prisma\s+db\s+push[^;&|\n]*(--force-reset|--accept-data-loss)", "prisma db push with data-loss flags"),
    (r"supabase\s+db\s+reset", "supabase db reset wipes the database"),
    (r"\bdrop\s+(table|database|schema)\b", "DROP statements delete data"),
    (r"\btruncate\s+table\b", "TRUNCATE deletes all rows"),
]


def deny(message):
    print(json.dumps({"decision": "deny", "reason": f"guard-bash: {message}"}))
    sys.exit(0)


def is_env_file(path):
    name = path.rstrip("/").split("/")[-1]
    if not name.startswith(".env"):
        return False
    return not name.endswith((".example", ".sample", ".template"))


def split_segments(command):
    return [s for s in re.split(r"&&|\|\||;|\n|\|", command) if s.strip()]


def tokens_of(segment):
    try:
        toks = shlex.split(segment)
    except ValueError:
        toks = segment.split()
    while toks and re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", toks[0]):
        toks.pop(0)          # leading VAR=value assignments
    if toks and toks[0] in {"sudo", "time", "command", "nice"}:
        toks.pop(0)
    return toks


def current_branch(cwd):
    try:
        out = subprocess.run(["git", "-C", cwd or ".", "symbolic-ref", "--short", "HEAD"],
                             capture_output=True, text=True, timeout=3)
        return out.stdout.strip()
    except Exception:
        return ""


def check_push(toks, cwd):
    args = toks[toks.index("push") + 1:]
    flags = [a for a in args if a.startswith("-")]
    positional = [a for a in args if not a.startswith("-")]
    for flag in flags:
        if flag in {"-f", "--force"} or re.fullmatch(r"-[a-zA-Z]*f[a-zA-Z]*", flag):
            deny("force-push can destroy shared history. Use --force-with-lease on your own feature branch, "
                 "or ask the user to run it.")
    refs = positional[1:]  # first positional is the remote
    for ref in refs:
        dest = ref.split(":")[-1].replace("refs/heads/", "")
        if dest in PROTECTED:
            deny(f"pushing to {dest} directly is not allowed. Push a feature branch and open a Draft PR.")
    if not refs and current_branch(cwd) in PROTECTED:
        deny("you are on a protected branch. Create a feature branch first (git switch -c feature/<name>).")


def check_rm(toks):
    recursive = any(t in {"-r", "-R", "--recursive"} or re.fullmatch(r"-[a-zA-Z]*[rR][a-zA-Z]*", t)
                    for t in toks[1:] if t.startswith("-"))
    if not recursive:
        return
    for t in toks[1:]:
        if t.startswith("-"):
            continue
        bare = t.rstrip("/") or "/"
        if bare in {"/", "~", "$HOME", ".", "..", "*", "~/*", "/*", "./*", ".git"} or t.endswith("/.git"):
            deny(f"recursive delete of '{t}' is blocked. Name the exact folder you mean (for example .next).")
        if t.startswith("/") and bare.count("/") <= 2:
            deny(f"recursive delete of system or top-level path '{t}' is blocked.")


def check(command, cwd):
    if re.search(r"(curl|wget)\b[^|;&\n]*\|\s*(sudo\s+)?(ba|z|da)?sh\b", command):
        deny("piping a download into a shell runs unknown code. Download it, read it, then run it.")
    if re.search(r"--no-verify|HUSKY=0|core\.hooksPath", command):
        deny("skipping git hooks is not allowed. Fix the failing check instead.")
    low = command.lower()
    for pattern, why in DB_DESTRUCTIVE:
        if re.search(pattern, low):
            deny(f"{why}. Ask the user to run this themselves after reading what it does.")
    if re.search(r"chmod\s+(-R\s+)?[0-7]*777\b", command):
        deny("chmod 777 makes files writable by everyone. Use a narrower permission.")
    for seg in split_segments(command):
        toks = tokens_of(seg)
        if not toks:
            continue
        cmd = toks[0]
        if cmd == "git":
            if "commit" in toks and any(re.fullmatch(r"-[a-zA-Z]*n[a-zA-Z]*", t) for t in toks[toks.index("commit") + 1:]):
                deny("git commit -n skips hooks (same as --no-verify). Fix the failing check instead.")
            if "push" in toks:
                check_push(toks, cwd)
            if "add" in toks and any(is_env_file(t) for t in toks[toks.index("add") + 1:] if not t.startswith("-")):
                deny("do not stage .env files. Add the name to .gitignore and keep a .env.example instead.")
        elif cmd == "rm":
            check_rm(toks)
        if cmd in ENV_READERS and any(is_env_file(t) for t in toks[1:] if not t.startswith("-")):
            deny("reading .env files is blocked because they hold secrets. Ask the user to check the value, "
                 "or read .env.example.")


def main():
    try:
        event = json.load(sys.stdin)
        args = (event.get("toolCall") or {}).get("args") or {}
        command = args.get("CommandLine", "")
        cwd = event.get("cwd", "")
    except Exception:
        print("{}")
        sys.exit(0)
    if not command:
        print("{}")
        sys.exit(0)
    try:
        check(command, cwd)
    except SystemExit:
        raise
    except Exception:
        pass   # fail open on our own bugs
    print("{}")
    sys.exit(0)


if __name__ == "__main__":
    main()
