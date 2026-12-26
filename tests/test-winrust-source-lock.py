#!/usr/bin/env python3
"""Offline structural validation for the pinned WinRust integration contract."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "integrations" / "winrust" / "source-lock.json"
COMPOSITION = ROOT / "integrations" / "winrust" / "shell-composition.md"


def main() -> int:
    data = json.loads(LOCK.read_text(encoding="utf-8"))
    assert data["schema_version"] == 1
    assert data["component"] == "WinRust"
    for section in ("upstream", "maintained_fork"):
        item = data[section]
        assert item["repository"].count("/") == 1
        assert re.fullmatch(r"[0-9a-f]{40}", item["commit"])
    assert data["maintained_fork"]["relationship"] == "downstream-fix-branch-based-on-upstream-commit"
    assert data["maintained_fork"]["change_reference"].startswith("https://github.com/")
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

    composition = COMPOSITION.read_text(encoding="utf-8").lower()
    for required in (
        "native", "side-by-side", "reactos", "libernt", "rollback",
        "re-parenting", "one component owns each global desktop surface",
        "rust-explorer-app", "automatic updater", "debloat", "purge",
    ):
        assert required in composition, f"missing shell-composition contract: {required}"
    print("WinRust source lock, deployment policy, and shell-composition contract validated.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
