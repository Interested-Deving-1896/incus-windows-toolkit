# ReactOS and NTLinux integration

## Purpose

Add ReactOS as a second, selectable guest operating system in Incus-Windows-Toolkit while retaining the existing Windows implementation and user experience.

This is an additive integration. It must not rename the project, replace Windows image building, remove Windows profiles, change Windows defaults, or make Windows depend on ReactOS.

## Names and architectural boundaries

- **Windows guest:** the existing proprietary Windows guest path, including its ISO/image pipeline, Windows profiles, VirtIO and WinBtrfs driver handling, guest setup, RemoteApp, and Windows-specific lifecycle operations.
- **ReactOS guest:** a separate guest OS path based on the independently initialized `Interested-Deving-1896/ntlinux` repository, which is seeded from the user's existing ReactOS fork.
- **NTLinux repository:** the independently managed ReactOS-derived source and its NTLinux-specific build, provenance, release and integration metadata.
- **Shared toolkit layer:** host-side Incus lifecycle, image import/export, storage, snapshots, backup, artifact metadata, logging, capability detection, and test orchestration where those functions are genuinely OS-neutral.

NTLinux is not a replacement kernel for Windows. Windows must continue to boot and run its own Windows kernel. ReactOS must boot and run its own ReactOS kernel. Windows can reuse NTLinux-adjacent host-side tooling, image metadata conventions, orchestration contracts and compatibility-test infrastructure, but it must not load the ReactOS kernel or consume ReactOS system files as a Windows runtime dependency.

## OS image versus application package

The `.exe` and `.msi` formats are Windows application/installer formats, not operating-system image formats.

- Windows installation media and guest images remain managed by the existing Windows ISO-to-image path.
- ReactOS installation media should be acquired or built through a ReactOS/NTLinux-specific pipeline and then imported or converted into a tested Incus/QEMU-compatible disk image.
- A ReactOS guest may be tested for selected `.exe` and `.msi` application compatibility, but compatibility must be recorded per application/version and never assumed from the extension alone.
- Do not install Windows-only guest services, drivers, answer files, or WinBtrfs components into ReactOS.

## Backend separation

Use explicit OS selection rather than overloading the current Windows commands:

| Concern | Windows backend | ReactOS backend |
|---|---|---|
| Source | Windows installation media | NTLinux / ReactOS source and official ReactOS media |
| Build | Existing `image-pipeline` | Separate ReactOS build/import pipeline |
| VM profile | Existing `windows-desktop`, `windows-server` | Separate ReactOS profile(s), initially experimental |
| Guest setup | PowerShell/Windows guest tools | ReactOS-specific setup only after capability validation |
| Drivers | Existing Windows VirtIO/WinBtrfs/WOA flow | Independently verified ReactOS-compatible virtual devices/drivers |
| App compatibility | Native Windows behavior | Per-app ReactOS compatibility results |
| Lifecycle | Existing Windows commands | Shared Incus lifecycle primitives with OS-specific validation |

The initial CLI direction is an explicit `iwt os list`, `iwt reactos image ...`, and `iwt reactos vm ...` (or an equivalent documented command group). Existing `iwt image` and `iwt vm` Windows behavior must remain backward-compatible. The final command names should be implemented consistently with the existing CLI and completion system.

## Reuse model

The following may be shared between Windows and ReactOS when validated as OS-neutral:

- Incus VM creation, start/stop/status and resource configuration.
- Image catalog metadata, checksums, import/export and publishing.
- Btrfs storage, DwarFS compression, snapshots, backups and restore workflows.
- Host capability checks, QEMU/KVM detection and architecture reporting.
- Logging, telemetry, artifact retention and CI result reporting.
- A compatibility-test manifest and test-result schema for application/installer tests.

The following remain OS-specific:

- Kernel, boot chain, system image, installer, update channel and release identity.
- Guest agents, drivers, services and first-boot configuration.
- Windows activation/licensing and Windows-specific setup.
- ReactOS build configuration, compatibility status, and ReactOS-specific regression suite.

The toolkit may consume NTLinux as an independently versioned Git submodule, following the existing optional XnuLinux integration pattern in Incus-MacOS-Toolkit. The submodule must be pinned to a reviewed commit; it must not be copied into the toolkit or silently updated during normal builds. Its license and provenance files remain authoritative.

## Safety and maturity

ReactOS describes itself as alpha-quality software. Treat ReactOS VM support as experimental until the exact image, virtual hardware, storage, networking, reboot, snapshot and application-compatibility paths have passed repeatable tests. Use disposable VMs and non-sensitive disks for early validation.

Do not imply that Windows application compatibility is complete. Do not publish a ReactOS profile as production-ready merely because YAML validation passes.

## Delivery phases and acceptance criteria

1. **Repository foundation**
   - Create NTLinux independently from the existing ReactOS fork history.
   - Preserve history, branches/tags where importable, notices and licenses.
   - Configure explicit `reactos/reactos` upstream reconciliation through reviewed PRs.
2. **Toolkit integration boundary**
   - Add NTLinux as an optional pinned dependency only after repository verification.
   - Keep Windows commands, profiles, build scripts and guest behavior unchanged.
   - Define a separate ReactOS backend and image metadata contract.
3. **ReactOS guest implementation**
   - Add architecture-appropriate experimental profiles and image import/build commands.
   - Validate boot, console/display, disk, network, reboot, shutdown, snapshots and image export/import.
   - Add ReactOS-specific guest setup only where supported.
4. **Shared tooling**
   - Extract or reuse OS-neutral Incus/image/storage/backup/test primitives without making either OS depend on the other's guest components.
   - Ensure Windows and ReactOS can use the shared metadata and orchestration interfaces independently.
5. **End-to-end verification**
   - Build/import a ReactOS image and boot a disposable ReactOS VM.
   - Create and boot a Windows VM through the unchanged Windows path.
   - Run shared lifecycle/storage/backup tests against both guests.
   - Run selected `.exe`/`.msi` compatibility tests in ReactOS and native installer tests in Windows, recording separate results.
   - Confirm no Windows regression and no cross-OS runtime dependency.

## Current status

This document establishes the integration contract and acceptance gates. It does not claim that NTLinux has already been created, that a ReactOS image has booted under Incus, or that the ReactOS backend is implemented. Those outcomes require repository import, code changes and live validation.
