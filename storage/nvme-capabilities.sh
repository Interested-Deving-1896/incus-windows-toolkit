#!/usr/bin/env bash
# Read-only host capability inventory for the IWT NVMe workstream.
# This script never changes Incus, QEMU, PCI devices, drivers, or guest state.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: bash storage/nvme-capabilities.sh [--help]

Report locally detectable NVMe-related host capabilities. This is an
inventory only: it does not configure devices, bind drivers, attach disks,
or claim that a Windows guest has a working NVMe driver.

Optional test override:
  IWT_SYSFS_ROOT  Alternate sysfs root (default: /sys)
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    usage
    exit 0
elif [[ $# -gt 0 ]]; then
    echo "Unknown argument: $1" >&2
    usage >&2
    exit 2
fi

sysfs_root="${IWT_SYSFS_ROOT:-/sys}"
have() { command -v "$1" >/dev/null 2>&1; }

report() {
    printf '%-34s %s\n' "$1" "$2"
}

report "host_nvme_controller_sysfs" "absent"
if [[ -d "$sysfs_root/class/nvme" ]]; then
    shopt -s nullglob
    controllers=("$sysfs_root"/class/nvme/nvme*)
    shopt -u nullglob
    if [[ ${#controllers[@]} -gt 0 ]]; then
        report "host_nvme_controller_sysfs" "present (${#controllers[@]} controller(s))"
    else
        report "host_nvme_controller_sysfs" "present (no controllers enumerated)"
    fi
fi

report "nvme_cli" "$(have nvme && echo present || echo absent)"
report "incus_cli" "$(have incus && echo present || echo absent)"
if have incus; then
    if incus info >/dev/null 2>&1; then
        report "incus_daemon" "reachable"
    else
        report "incus_daemon" "unreachable or unauthorized"
    fi
else
    report "incus_daemon" "not checked (Incus CLI absent)"
fi

for binary in qemu-system-x86_64 qemu-system-aarch64; do
    if have "$binary"; then
        device_list=$("$binary" -device help 2>&1 || true)
        if grep -Eiq '(^|[[:space:]])nvme([[:space:],]|$)' <<<"$device_list"; then
            report "$binary" "present; NVMe device model advertised"
        else
            report "$binary" "present; NVMe device model not confirmed"
        fi
    else
        report "$binary" "absent"
    fi
done

iommu_groups=0
if [[ -d "$sysfs_root/kernel/iommu_groups" ]]; then
    shopt -s nullglob
    groups=("$sysfs_root"/kernel/iommu_groups/*)
    shopt -u nullglob
    iommu_groups=${#groups[@]}
fi
report "iommu_group_sysfs" "$iommu_groups group(s) visible"

cat <<'EOF'
guest_nvme_driver_validation          not performed
physical_nvme_passthrough_validation  not performed
slc_cache_or_dsm_validation           not performed
pcie_power_management_validation      not performed
EOF
