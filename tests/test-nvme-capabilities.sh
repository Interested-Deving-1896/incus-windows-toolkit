#!/usr/bin/env bash
# Offline tests for the read-only NVMe capability inventory.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/bin" "$TMP/sys/class/nvme/nvme0" "$TMP/sys/kernel/iommu_groups/0"
cat > "$TMP/bin/qemu-system-x86_64" <<'STUB'
#!/usr/bin/env bash
printf 'name "nvme", bus PCI\n'
STUB
cat > "$TMP/bin/incus" <<'STUB'
#!/usr/bin/env bash
[[ "${1:-}" == "info" ]]
STUB
cat > "$TMP/bin/nvme" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB
chmod +x "$TMP/bin/"*

output="$(PATH="$TMP/bin:/usr/bin:/bin" IWT_SYSFS_ROOT="$TMP/sys" bash "$ROOT/storage/nvme-capabilities.sh")"
grep -q 'host_nvme_controller_sysfs.*present (1 controller' <<<"$output"
grep -q 'nvme_cli.*present' <<<"$output"
grep -q 'incus_daemon.*reachable' <<<"$output"
grep -q 'qemu-system-x86_64.*NVMe device model advertised' <<<"$output"
grep -q 'iommu_group_sysfs.*1 group' <<<"$output"
grep -q 'guest_nvme_driver_validation.*not performed' <<<"$output"

output="$(PATH="/usr/bin:/bin" IWT_SYSFS_ROOT="$TMP/empty-sys" bash "$ROOT/storage/nvme-capabilities.sh")"
grep -q 'host_nvme_controller_sysfs.*absent' <<<"$output"
grep -q 'incus_cli.*absent' <<<"$output"
grep -q 'guest_nvme_driver_validation.*not performed' <<<"$output"

bash "$ROOT/storage/nvme-capabilities.sh" --help >/dev/null
if bash "$ROOT/storage/nvme-capabilities.sh" --unexpected >/dev/null 2>&1; then
    echo "unexpected argument should fail" >&2
    exit 1
fi

echo "NVMe capability inventory tests passed."
