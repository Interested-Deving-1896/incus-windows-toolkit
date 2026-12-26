#!/usr/bin/env python3
"""Offline structural validation for the pinned WinRust integration contract."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "integrations" / "winrust" / "source-lock.json"

def main() -> int:
    data = json.loads(LOCK.read_text(encoding="utf-8"))
    assert data["schema_version"] == 1
    assert data["component"] == "WinRust"
    for section in ("upstream", "maintained_fork"):
        item = data[section]
        assert item["repository"].count("/") == 1
        assert re.fullmatch(r"[0-9a-f]{40}", item["commit"])
    assert data["upstream"]["commit"] == data["maintained_fork"]["commit"]
    assert data["build"]["minimum_toolchain"] == "1.95"
    assert data["build"]["target"] == "x86_64-pc-windows-msvc"
    assert data["build"]["publishing"] == "disabled"
    assert data["upstream_release_reference"]["tag"].startswith("v")
    policy = data["deployment_policy"]
    assert policy["default_enabled"] is False
    assert policy["automatic_install"] is False
    assert policy["automatic_update"] is False
    assert policy["replace_windows_shell"] is False
    assert policy["require_disposable_vm_and_snapshot"] is True
    print("WinRust source lock and deployment policy validated.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
