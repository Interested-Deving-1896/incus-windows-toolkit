# NVMe storage capability engine

## Purpose and status

This document defines an additive NVMe workstream for Incus Windows Toolkit
(IWT). The first deliverable is a **read-only capability inventory**, not an
automatic storage reconfiguration feature. Existing Windows profiles and
storage defaults remain unchanged.

The design is informed by Microsoft's announced work on a native Windows
NVMe storage path and multi-queue I/O. The reported Windows Server benchmark
figures are not Windows 11 performance guarantees. Consumer Windows rollout,
driver compatibility, and SLC/DSM behavior must be verified against the exact
Windows build, firmware, and SSD before being described as supported.

## Scope and terminology

Keep these layers distinct:

1. **Host NVMe** — physical NVMe controllers visible to the Linux host.
2. **Virtual NVMe** — an NVMe controller/device model presented to a guest by
   QEMU through the Incus VM configuration. This does not pass through a
   physical SSD.
3. **Physical NVMe passthrough** — assigning a host PCI device to a VM. This
   has IOMMU, device ownership, host availability, and recovery implications.
   It is not enabled by this workstream.
4. **Guest NVMe stack** — the guest OS driver and storage class implementation.
   Host-side QEMU support does not prove that a Windows build has the expected
   native NVMe path or StorMQ behavior.
5. **SSD firmware features** — SLC caching, Dataset Management/TRIM hints,
   power states, and PCIe link behavior. These are device/firmware-specific and
   must not be inferred from the presence of an NVMe controller.

## Initial implementation

`storage/nvme-capabilities.sh` reports, without making changes:

- NVMe controller sysfs visibility on the host;
- whether `nvme-cli` and Incus are installed, and whether the Incus daemon
  responds to a read-only `incus info` query;
- whether installed x86-64 and ARM64 QEMU binaries advertise an NVMe device;
- visible IOMMU group count;
- explicit "not performed" status for guest driver, physical passthrough,
  SLC/DSM, and PCIe power-management validation.

Run it with:

```bash
bash storage/nvme-capabilities.sh
```

The optional `IWT_SYSFS_ROOT` environment variable exists for isolated tests.
The script does not enumerate serial numbers, mount devices, read/write SSD
contents, change kernel bindings, or modify Incus profiles.

## Architecture

The intended engine is split into independently testable capabilities:

- **Capability inventory:** host kernel/sysfs, QEMU model availability, Incus
  daemon reachability, architecture, and IOMMU visibility.
- **Virtual NVMe integration:** a separately named opt-in Incus/QEMU device
  configuration, only after checking the installed Incus and QEMU schemas.
- **Windows guest compatibility:** exact build/edition/architecture, driver
  provenance, boot/system-disk compatibility, and evidence-backed validation.
- **Physical passthrough assessment:** report-only preflight first; any future
  attach/detach operation requires a separate explicit confirmation and a
  tested recovery path.
- **SSD feature assessment:** identify supported DSM/TRIM, SLC cache, and
  power-management capabilities only through trustworthy device/firmware
  interfaces. Never claim that generic NVMe implies these features.
- **Benchmark and evidence:** reproducible, opt-in tests with baseline and
  candidate runs, device identity redaction, temperature/health safeguards,
  and machine-readable evidence.

Do not couple these capabilities to Btrfs, DwarFS, or BDFS implementation
details. Existing host storage backends can remain independent; NVMe is a
transport/device capability rather than a replacement filesystem.

## Guest-family boundaries

- **Windows:** primary target. Validate supported Windows releases and exact
  Insider/Canary builds independently. A Windows Server 2025 implementation
  or benchmark is reference material, not proof of consumer Windows support.
- **ReactOS and LiberNT:** remain experimental and isolated. Do not assume
  Windows NVMe drivers, StorMQ, DSM behavior, or performance parity. No
  experimental driver is installed automatically.
- Preserve the current Windows profile definitions and boot behavior unless
  a later, separately reviewed implementation demonstrates compatibility.

## Safety and acceptance gates

1. Inventory is read-only and works when Incus/QEMU/NVMe utilities are absent.
2. Virtual NVMe is opt-in, with a documented rollback to the existing disk
   model; no default profile is silently changed.
3. Physical passthrough is not implemented by the inventory script and must
   never bind/unbind a device or alter IOMMU configuration implicitly.
4. Guest driver source, version, signature, hash, license, and supported OS
   matrix are pinned and recorded before use.
5. System-disk boot, Secure Boot, snapshots, backup/restore, and rollback are
   validated per guest OS and architecture.
6. SLC/DSM and PCIe power claims require device-specific evidence. Benchmarks
   must disclose hardware, firmware, OS build, QEMU/Incus versions, cache state,
   workload, and run count.
7. CI uses stubs/fixtures only. It must not access physical NVMe devices,
   privileged host devices, external SSDs, or production VM fleets.
8. No signing, publishing, release, mirror propagation, live guest driver
   installation, or production activation is part of this PR.

## Phased delivery

- **Phase 0 — complete in this PR:** architecture, terminology, read-only
  inventory, and offline fixture tests.
- **Phase 1:** validate QEMU NVMe device schema and Incus disk-device
  configuration across supported versions; document opt-in virtual-device
  configuration without changing defaults.
- **Phase 2:** build disposable Windows guest tests for boot/data-disk paths,
  driver provenance, snapshots, and rollback.
- **Phase 3:** assess native Windows NVMe/StorMQ support by exact build and
  collect performance evidence against a documented baseline.
- **Phase 4:** investigate SLC/DSM and PCIe power features per SSD model and
  firmware; keep unsupported features clearly unavailable.
- **Phase 5:** evaluate ReactOS/LiberNT independently, only when their own
  pinned artifacts and drivers can be tested safely.

A phase is not complete merely because a command or device model exists. Each
phase requires reproducible evidence and independent review.
