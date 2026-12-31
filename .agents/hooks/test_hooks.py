#!/usr/bin/env python3
"""Unit tests for Sheaf Antigravity PreToolUse & Stop closed-loop hooks."""

from __future__ import annotations

import json
import pathlib
import subprocess
import tempfile

HOOKS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = HOOKS_DIR.parent.parent


def run_hook(script: str, payload: dict) -> dict:
    res = subprocess.run(
        ["python3", str(HOOKS_DIR / script)],
        input=json.dumps(payload),
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(res.stdout)


def test_pre_tool_guard() -> None:
    # 1. Secret file write denied
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {
                "name": "write_file",
                "args": {"Path": str(REPO_ROOT / "Config/Secrets.plist"), "Content": "<plist/>"},
            },
        },
    )
    assert out["decision"] == "deny", f"Expected deny for Secrets.plist, got {out}"

    # 2. Example template allowed
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {
                "name": "write_file",
                "args": {
                    "Path": str(REPO_ROOT / "Config/Secrets.example.plist"),
                    "Content": "REPLACE_WITH_YOUR_IOS_OAUTH_CLIENT_ID.apps.googleusercontent.com",
                },
            },
        },
    )
    assert out["decision"] == "allow", f"Expected allow for example plist, got {out}"

    # 3. Real OAuth Client ID denied (built dynamically so static secret scans stay clean)
    fake_oauth = "123456789012-" + "abcdefghijklmnop123456" + ".apps." + "googleusercontent.com"
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {
                "name": "write_file",
                "args": {
                    "Path": str(REPO_ROOT / "Sources/SheafCore/Foo.swift"),
                    "Content": f'let id = "{fake_oauth}"',
                },
            },
        },
    )
    assert out["decision"] == "deny", f"Expected deny for real OAuth ID, got {out}"

    # 4. Push to main denied
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {"name": "run_command", "args": {"CommandLine": "git push origin main"}},
        },
    )
    assert out["decision"] == "deny", f"Expected deny for push main, got {out}"

    # 5. Force push to stage/* denied
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {"name": "run_command", "args": {"CommandLine": "git push --force origin stage/2-core"}},
        },
    )
    assert out["decision"] == "deny", f"Expected deny for force push, got {out}"

    # 6. Normal push to stage/* allowed
    out = run_hook(
        "pre_tool_guard.py",
        {
            "cwd": str(REPO_ROOT),
            "toolCall": {"name": "run_command", "args": {"CommandLine": "git push -u origin stage/2-core"}},
        },
    )
    assert out["decision"] == "allow", f"Expected allow for stage/* push, got {out}"

    print("PASS: pre_tool_guard.py (6/6 assertions)")


def test_stop_verify_circuit_breaker() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        repo = pathlib.Path(tmp) / "repo"
        artifacts = pathlib.Path(tmp) / "artifacts"
        repo.mkdir()
        artifacts.mkdir()

        subprocess.run(["git", "init", "-b", "stage/test"], cwd=repo, check=True, capture_output=True)
        (repo / "Package.swift").write_text("// swift-tools-version: 6.0\n", encoding="utf-8")
        core_dir = repo / "Sources" / "SheafCore"
        core_dir.mkdir(parents=True)
        bad_file = core_dir / "Bad.swift"
        # Trigger pure-core isolation failure
        bad_file.write_text("import SwiftUI\nstruct Bad {}\n", encoding="utf-8")

        base_payload = {
            "cwd": str(repo),
            "artifactDirectoryPath": str(artifacts),
            "conversationId": "test-conv-1",
            "terminationReason": "NO_TOOL_CALL",
        }

        # Attempts 1..4 must force continue
        for attempt in range(1, 5):
            payload = dict(base_payload, continuationActive=(attempt > 1))
            out = run_hook("stop_verify.py", payload)
            assert out["decision"] == "continue", f"Attempt {attempt} expected continue, got {out}"
            assert f"{attempt}/4" in out["reason"], f"Attempt {attempt} missing counter: {out}"

        # Attempt 5 must trip circuit breaker and allow stop
        out = run_hook("stop_verify.py", dict(base_payload, continuationActive=True))
        assert out["decision"] == "allow", f"Expected circuit breaker allow on attempt 5, got {out}"

        # Fixing the violation immediately allows stop on next turn
        bad_file.write_text("import Foundation\nstruct Good {}\n", encoding="utf-8")
        # Remove Package.swift invalid build? Use a tiny temp without swift failure by checking clean state
        subprocess.run(["git", "add", "."], cwd=repo, check=True, capture_output=True)
        subprocess.run(
            ["git", "-c", "user.name=Test", "-c", "user.email=t@e.st", "commit", "-m", "chore: clean"],
            cwd=repo,
            check=True,
            capture_output=True,
        )
        out = run_hook("stop_verify.py", dict(base_payload, continuationActive=False))
        assert out["decision"] == "allow", f"Expected allow on clean repo, got {out}"

    print("PASS: stop_verify.py circuit breaker (6/6 assertions)")


if __name__ == "__main__":
    test_pre_tool_guard()
    test_stop_verify_circuit_breaker()
