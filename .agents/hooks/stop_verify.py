#!/usr/bin/env python3
"""Antigravity Stop hook: Local Closed-Loop Verification Gate for Sheaf.

Runs automatically before the agent ends a turn when Swift/project code is dirty:
1. Verifies `Sources/SheafCore/` has zero Apple UI/media imports.
2. Verifies `Sources/SheafUI/` has zero raw hex literals outside `SheafColors.swift`.
3. Verifies zero real Google OAuth Client IDs or tracked `Config/Secrets.plist`.
4. Runs `swift test` (Linux Swift 6 suite).

If any check fails, returns `{"decision": "continue", "reason": ...}` so the agent
self-heals in-loop up to MAX_RETRIES (4), then trips the circuit breaker and escalates.
"""

from __future__ import annotations

import json
import os
import pathlib
import re
import subprocess
import sys

MAX_RETRIES = 4

CODE_PREFIXES = (
    "Sources/",
    "Tests/",
    "Package.swift",
    "project.yml",
    "xtool.yml",
    ".github/workflows/",
)

FORBIDDEN_CORE_IMPORT_RE = re.compile(
    r"^\s*import\s+(UIKit|SwiftUI|VisionKit|PDFKit|PhotosUI|CoreImage)\b",
    re.MULTILINE,
)

RAW_HEX_RE = re.compile(r'(#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})\b|Color\(\s*hex\s*:)')
REAL_OAUTH_RE = re.compile(
    r"[0-9]{8,}-[a-zA-Z0-9_-]{16,}\.apps\.googleusercontent\.com"
)


def allow() -> None:
    print(json.dumps({"decision": "allow"}))
    sys.exit(0)


def force_continue(reason: str) -> None:
    print(json.dumps({"decision": "continue", "reason": reason}))
    sys.exit(0)


def state_file_path(payload: dict) -> pathlib.Path:
    artifact_dir = payload.get("artifactDirectoryPath")
    conv_id = re.sub(r"[^a-zA-Z0-9_-]", "_", str(payload.get("conversationId") or "default"))
    if artifact_dir:
        base = pathlib.Path(artifact_dir) / "scratch"
    else:
        base = pathlib.Path("/tmp")
    base.mkdir(parents=True, exist_ok=True)
    return base / f".sheaf_stop_loop_{conv_id}.json"


def load_attempts(path: pathlib.Path, continuation_active: bool) -> int:
    if not continuation_active:
        return 0
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        return int(data.get("attempts", 0))
    except Exception:
        return 0


def save_attempts(path: pathlib.Path, attempts: int) -> None:
    try:
        path.write_text(json.dumps({"attempts": attempts}), encoding="utf-8")
    except Exception:
        pass


def dirty_code_files(repo_root: pathlib.Path) -> list[str]:
    res = subprocess.run(
        ["git", "status", "--porcelain"],
        cwd=str(repo_root),
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )
    if res.returncode != 0:
        return []
    dirty: list[str] = []
    for line in res.stdout.splitlines():
        if len(line) < 4:
            continue
        rel = line[3:].strip()
        if " -> " in rel:
            rel = rel.split(" -> ", 1)[1].strip()
        if any(rel == p or rel.startswith(p) for p in CODE_PREFIXES):
            dirty.append(rel)
    return dirty


def check_core_isolation(repo_root: pathlib.Path) -> list[str]:
    errors: list[str] = []
    core_dir = repo_root / "Sources" / "SheafCore"
    if not core_dir.exists():
        return errors
    for swift_file in sorted(core_dir.rglob("*.swift")):
        text = swift_file.read_text(encoding="utf-8", errors="ignore")
        for match in FORBIDDEN_CORE_IMPORT_RE.finditer(text):
            rel = swift_file.relative_to(repo_root)
            errors.append(f"SheafCore isolation violation in {rel}: `{match.group(0).strip()}` is forbidden.")
    return errors


def check_ui_hex_tokens(repo_root: pathlib.Path) -> list[str]:
    errors: list[str] = []
    ui_dir = repo_root / "Sources" / "SheafUI"
    if not ui_dir.exists():
        return errors
    for swift_file in sorted(ui_dir.rglob("*.swift")):
        if swift_file.name == "SheafColors.swift":
            continue
        text = swift_file.read_text(encoding="utf-8", errors="ignore")
        for lineno, line in enumerate(text.splitlines(), start=1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            if RAW_HEX_RE.search(line):
                rel = swift_file.relative_to(repo_root)
                errors.append(f"Raw hex literal in {rel}:{lineno} — use SheafColors tokens instead.")
    return errors


def check_secrets(repo_root: pathlib.Path) -> list[str]:
    errors: list[str] = []
    tracked = subprocess.run(
        ["git", "ls-files"],
        cwd=str(repo_root),
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )
    if tracked.returncode == 0:
        for rel in tracked.stdout.splitlines():
            if rel.endswith("Config/Secrets.plist") or rel.endswith("GoogleService-Info.plist"):
                errors.append(f"Secret file `{rel}` must never be tracked in git.")
            full = repo_root / rel
            if full.is_file() and full.stat().st_size < 512_000:
                content = full.read_text(encoding="utf-8", errors="ignore")
                for m in REAL_OAUTH_RE.finditer(content):
                    if "REPLACE_WITH" not in m.group(0):
                        errors.append(f"Real Google OAuth Client ID found in tracked file `{rel}`.")
                        break
    return errors


def run_swift_test(repo_root: pathlib.Path) -> list[str]:
    env = os.environ.copy()
    swiftly_bin = str(pathlib.Path.home() / ".local" / "share" / "swiftly" / "bin")
    local_bin = str(pathlib.Path.home() / ".local" / "bin")
    env["PATH"] = f"{swiftly_bin}:{local_bin}:{env.get('PATH', '')}"

    which = subprocess.run(
        ["which", "swift"],
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    if which.returncode != 0:
        return []

    res = subprocess.run(
        ["swift", "test"],
        cwd=str(repo_root),
        env=env,
        capture_output=True,
        text=True,
        timeout=100,
        check=False,
    )
    if res.returncode == 0:
        return []

    combined = (res.stdout + "\n" + res.stderr).strip()
    tail_lines = combined.splitlines()[-35:]
    return ["`swift test` failed:\n" + "\n".join(tail_lines)]


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        allow()
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError:
        allow()

    # Never trap canceled, errored, or budget-exhausted turns
    if str(payload.get("terminationReason") or "NO_TOOL_CALL") != "NO_TOOL_CALL":
        allow()

    cwd = str(payload.get("cwd") or "")
    if not cwd:
        workspaces = payload.get("workspacePaths") or []
        cwd = str(workspaces[0]) if workspaces else "."
    repo_root = pathlib.Path(cwd).resolve()
    if not (repo_root / "Package.swift").exists():
        allow()

    state_path = state_file_path(payload)
    continuation_active = bool(payload.get("continuationActive", False))
    attempts = load_attempts(state_path, continuation_active)

    dirty = dirty_code_files(repo_root)
    if not dirty:
        save_attempts(state_path, 0)
        allow()

    failures: list[str] = []
    failures.extend(check_core_isolation(repo_root))
    failures.extend(check_ui_hex_tokens(repo_root))
    failures.extend(check_secrets(repo_root))
    failures.extend(run_swift_test(repo_root))

    if not failures:
        save_attempts(state_path, 0)
        allow()

    attempts += 1
    if attempts > MAX_RETRIES:
        save_attempts(state_path, 0)
        allow()

    save_attempts(state_path, attempts)
    summary = "\n\n".join(failures)
    force_continue(
        f"[Sheaf Closed-Loop Gate — Auto-Fix Attempt {attempts}/{MAX_RETRIES}]\n"
        f"Local verification failed on modified files ({', '.join(dirty[:8])}):\n\n"
        f"{summary}\n\n"
        f"Diagnose and fix every failure above, re-run `swift test`, and verify cleanly."
    )


if __name__ == "__main__":
    main()
