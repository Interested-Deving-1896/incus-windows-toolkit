#!/usr/bin/env bash
# Reject distro-specific literals used as fallback defaults in vendored code.
# See .github/workflows/enforce-agnostic-vendor.yml for the policy.
set -euo pipefail

scan_dir="${1:-vendor}"
case "$scan_dir" in
  vendor|vendor/*) ;;
  *)
    echo "Refusing to scan outside vendor/: $scan_dir" >&2
    exit 2
    ;;
esac

if [[ ! -d "$scan_dir" ]]; then
  echo "Vendor scan target does not exist: $scan_dir" >&2
  exit 2
fi

python3 - "$scan_dir" <<'PY'
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
fallback_patterns = (
    re.compile(r"\$\{[A-Za-z_][A-Za-z0-9_]*:-([^}]+)\}"),
    re.compile(r"\|\|\s*['\"]([^'\"]+)['\"]"),
    re.compile(r"\?\?\s*['\"]([^'\"]+)['\"]"),
)
distro_specific = re.compile(
    r"(?i)(?:"
    r"\b(?:ubuntu|debian|fedora|rhel|centos|rocky|alma(?:linux)?|"
    r"arch(?:linux)?|manjaro|alpine|opensuse|suse|gentoo|linux\s*mint)\b"
    r"|\b(?:apt-get|apt|dnf|yum|pacman|zypper|apk|xbps-install|emerge)\b"
    r"|(?:archive|security)\.ubuntu\.com"
    r"|deb\.debian\.org"
    r"|download\.opensuse\.org"
    r"|dl\.fedoraproject\.org"
    r"|mirror\.archlinux"
    r")"
)
text_suffixes = {".sh", ".bash", ".yml", ".yaml", ".json", ".toml", ".ts", ".tsx", ".js", ".mjs", ".py"}
violations = []

for path in sorted(p for p in root.rglob("*") if p.is_file() and p.suffix.lower() in text_suffixes):
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (UnicodeDecodeError, OSError):
        continue
    for line_number, line in enumerate(lines, 1):
        stripped = line.lstrip()
        if stripped.startswith(("#", "//")):
            continue
        for pattern in fallback_patterns:
            for match in pattern.finditer(line):
                fallback = match.group(1).strip()
                if distro_specific.search(fallback):
                    violations.append((path, line_number, fallback, line.strip()))

if violations:
    print("Distro-specific fallback defaults found in vendored code:", file=sys.stderr)
    for path, line_number, fallback, source in violations:
        print(f"{path}:{line_number}: fallback={fallback!r}: {source}", file=sys.stderr)
    sys.exit(1)

print(f"Vendor agnostic check passed: {root}")
PY
