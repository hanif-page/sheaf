#!/usr/bin/env python3
"""Antigravity PreToolUse safety guard for Sheaf.

Enforces:
1. Secret file & real Google OAuth Client ID protection on write_file/edit_file/run_command.
2. Strict main-branch protection: blocks force-pushes and blocks any `git push`
   whose target branch is NOT `stage/*` or `factory/*`.
"""

from __future__ import annotations

import json
import pathlib
import re
import shlex
import subprocess
import sys

SECRET_PATH_PATTERNS = [
    re.compile(r"(^|/)Config/Secrets\.plist$", re.IGNORECASE),
    re.compile(r"(^|/)Config/.*\.local\.plist$", re.IGNORECASE),
    re.compile(r"(^|/)GoogleService-Info\.plist$", re.IGNORECASE),
    re.compile(r"(^|/)\.env(\..+)?$", re.IGNORECASE),
    re.compile(r"\.(mobileprovision|p12|cer|pem)$", re.IGNORECASE),
    re.compile(r"(^|/)\.git(/|$)"),
]

REAL_OAUTH_RE = re.compile(
    r"[0-9]{8,}-[a-zA-Z0-9_-]{16,}\.apps\.googleusercontent\.com"
)
ALLOWED_BRANCH_PREFIXES = ("stage/", "factory/")
PROTECTED_BRANCHES = {"main", "master"}


def allow() -> None:
    print(json.dumps({"decision": "allow"}))
    sys.exit(0)


def deny(reason: str) -> None:
    print(json.dumps({"decision": "deny", "reason": reason}))
    sys.exit(0)


def is_secret_path(path_str: str) -> bool:
    normalized = path_str.replace("\\", "/")
    return any(pat.search(normalized) for pat in SECRET_PATH_PATTERNS)


def contains_real_oauth_secret(text: str) -> bool:
    for match in REAL_OAUTH_RE.finditer(text):
        if "REPLACE_WITH" not in match.group(0):
            return True
    return False


def current_git_branch(cwd: str) -> str:
    try:
        res = subprocess.run(
            ["git", "rev-parse", "--abbrev-ref", "HEAD"],
            cwd=cwd or ".",
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
        if res.returncode == 0:
            return res.stdout.strip()
    except Exception:
        pass
    return ""


def check_write_or_edit(args: dict) -> None:
    path_str = str(args.get("Path") or "")
    if is_secret_path(path_str):
        deny(f"Blocked by sheaf-safety-guard: writing to protected/secret path `{path_str}` is prohibited.")

    blobs: list[str] = []
    for key in ("Content", "Replacement"):
        if key in args and isinstance(args[key], str):
            blobs.append(args[key])
    edits = args.get("Edits")
    if isinstance(edits, list):
        for edit in edits:
            if isinstance(edit, dict) and isinstance(edit.get("Replacement"), str):
                blobs.append(edit["Replacement"])

    for blob in blobs:
        if contains_real_oauth_secret(blob):
            deny("Blocked by sheaf-safety-guard: real Google OAuth Client ID detected in file content.")


def normalize_ref_branch(ref: str, head_branch: str) -> str:
    target = ref.split(":", 1)[1] if ":" in ref else ref
    if target.startswith("+"):
        target = target[1:]
    if target.startswith("refs/heads/"):
        target = target[len("refs/heads/") :]
    if target == "HEAD":
        return head_branch
    return target


def check_git_push_segment(tokens: list[str], cwd: str) -> None:
    # Find "git" followed by "push"
    git_idx = None
    for idx, tok in enumerate(tokens):
        if pathlib.Path(tok).name == "git":
            git_idx = idx
            break
    if git_idx is None:
        return

    sub_tokens = tokens[git_idx + 1 :]
    # Skip git global options like -C <dir>, -c key=val
    i = 0
    while i < len(sub_tokens):
        t = sub_tokens[i]
        if t in ("-C", "-c", "--git-dir", "--work-tree"):
            i += 2
            continue
        if t.startswith("-"):
            i += 1
            continue
        break
    if i >= len(sub_tokens) or sub_tokens[i] != "push":
        return

    push_args = sub_tokens[i + 1 :]
    forbidden_flags = {
        "-f",
        "--force",
        "--force-with-lease",
        "--force-if-includes",
        "--mirror",
        "--all",
        "--delete",
        "-d",
    }
    positional: list[str] = []
    skip_next = False
    for arg in push_args:
        if skip_next:
            skip_next = False
            continue
        if arg in ("-o", "--push-option", "--receive-pack", "--exec", "--repo"):
            skip_next = True
            continue
        if arg in forbidden_flags or arg.startswith("--force"):
            deny(f"Blocked by sheaf-safety-guard: `{arg}` is prohibited on git push.")
        if arg.startswith("-"):
            continue
        positional.append(arg)

    head_branch = current_git_branch(cwd)

    # positional: [] or [remote] or [remote, refspec...]
    refspecs = positional[1:] if len(positional) >= 2 else []
    if not refspecs:
        target = head_branch
        if not target or target in PROTECTED_BRANCHES or not target.startswith(ALLOWED_BRANCH_PREFIXES):
            deny(
                f"Blocked by sheaf-safety-guard: auto-push is only allowed on `stage/*` or `factory/*` "
                f"branches (current branch: `{target or 'unknown'}`). User pushes `main` manually."
            )
        return

    for ref in refspecs:
        if ref.startswith("+") or ref.startswith(":"):
            deny(f"Blocked by sheaf-safety-guard: force/delete refspec `{ref}` is prohibited.")
        target = normalize_ref_branch(ref, head_branch)
        if not target or target in PROTECTED_BRANCHES or not target.startswith(ALLOWED_BRANCH_PREFIXES):
            deny(
                f"Blocked by sheaf-safety-guard: pushing to `{target or ref}` is blocked. "
                f"Only `stage/*` and `factory/*` branches may be pushed automatically; `main` is manual-only."
            )


def check_run_command(args: dict, cwd: str) -> None:
    cmd = str(args.get("CommandLine") or "")
    if not cmd.strip():
        return

    if contains_real_oauth_secret(cmd):
        deny("Blocked by sheaf-safety-guard: real Google OAuth Client ID detected in command.")

    # Block staging secret files
    if re.search(r"\bgit\s+add\b", cmd) and re.search(
        r"(Secrets\.plist|GoogleService-Info\.plist|(^|\s)\.env(\b|\.))", cmd
    ):
        deny("Blocked by sheaf-safety-guard: staging secret files is prohibited.")

    # Split shell command conservatively on chaining operators
    segments = re.split(r"(?:&&|\|\||;|\n)", cmd)
    for seg in segments:
        seg = seg.strip()
        if "git" not in seg or "push" not in seg:
            continue
        try:
            tokens = shlex.split(seg)
        except ValueError:
            tokens = seg.split()
        check_git_push_segment(tokens, cwd)


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        allow()
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError:
        allow()

    tool_call = payload.get("toolCall") or {}
    tool_name = str(tool_call.get("name") or "")
    args = tool_call.get("args") or {}
    cwd = str(payload.get("cwd") or "")
    if not cwd:
        workspaces = payload.get("workspacePaths") or []
        cwd = str(workspaces[0]) if workspaces else "."

    if tool_name in ("write_file", "edit_file"):
        check_write_or_edit(args)
    elif tool_name == "run_command":
        check_run_command(args, cwd)

    allow()


if __name__ == "__main__":
    main()
