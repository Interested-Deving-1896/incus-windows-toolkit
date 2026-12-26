# WinRust integration contract

## Decision and boundary

WinRust is an optional **Windows guest desktop/shell component** for Incus
Windows VMs. It is not a Linux-host dependency, a storage backend, a Windows
driver, or a mandatory part of the Windows image pipeline.

The first integration slice is source provenance plus isolated Windows build
and test validation. It deliberately does not download or execute a release
installer, change a guest shell, disable Windows Search, replace Explorer,
publish artifacts, or change a VM profile.

## Cross-shell composition

The intended long-term design is not to force WinRust to replace every guest
shell. It is a capability-based composition layer that preserves each guest's
native shell, supports side-by-side use first, and permits selective blending
only through documented and tested interfaces.

See [shell-composition.md](shell-composition.md) for the operating modes,
Windows/ReactOS/LiberNT adapter boundaries, process/session isolation rules,
recovery contract, and phased delivery plan. In particular, arbitrary
re-parenting of shell windows or running two competing desktop shells in one
session is not treated as safe shell nesting.

## Source-of-truth and pinning

- Upstream: [HuhDept/WinRust](https://github.com/HuhDept/WinRust).
- Project-owned fork: [Interested-Deving-1896/WinRust](https://github.com/Interested-Deving-1896/WinRust).
- The selected upstream baseline is
  `7df251ce10644c08e9ee38305b83b7abbc2c3dc0`; the project fork shares that
  baseline and carries a narrowly scoped Clippy fix candidate at
  `27865766bc4f8e4e3d675628cc397842a7306be2`.
- The fork change is tracked in
  [WinRust PR #1](https://github.com/Interested-Deving-1896/WinRust/pull/1)
  and is still draft/unmerged. The toolkit build pin intentionally follows
  that exact fork commit so its validation can test the proposed fix without
  treating it as merged or released.
- The selected source pin and release reference live in
  [source-lock.json](source-lock.json). Update the lock only through a reviewed
  change that records the upstream/fork comparison and provenance.
- The release reference `v0.8.9` is distinct from the newer source commit.
  Do not assume a release binary was built from that later commit.

No WinRust source is vendored into this repository. The validation workflow
checks out the pinned fork commit in an ephemeral Windows runner, verifies the
checked-out SHA, and invokes the upstream build and test scripts.

## Rust build and FSA release-pipeline alignment

WinRust uses a Rust Cargo workspace and Windows MSVC toolchain. The upstream
agent/build notes identify the supported build entry points:

- `scripts/build-all.ps1` builds plugins, payloads, and the installer.
- `scripts/check.ps1` runs Clippy and tests across the workspace and the
  separately maintained `plugins/rust-search` project.
- The workspace excludes `plugins/rust-search` and `vendor/rust-glass`
  because they have distinct panic/build requirements.
- The installer output is `target/release/plugin-launcher.exe`.

This is the intended hand-off to FSA's Rust release-pipeline engine:
1. resolve the reviewed source lock;
2. build on a Windows MSVC runner with a pinned source revision;
3. run the upstream lint/test suite;
4. collect build metadata, commit SHA, toolchain, target, and test evidence;
5. later, stage an artifact only after provenance and signature policy gates;
6. require a separate release authorization before signing, publishing,
   mirroring, or deploying.

The current workflow stops after build and tests. It does not upload an
artifact, create a release, or invoke a publishing script.

## Guest integration model

WinRust is a shell-replacement suite, not a single innocuous utility. Depending
on selected components, it can change taskbar/Start behavior, Windows Search,
Explorer shell registration, scheduled tasks, services, startup entries, and
other Windows settings. Its installer requests elevation for installation.
The upstream project documents that its current release executable is not
Authenticode code-signed and may trigger SmartScreen.

Accordingly, future guest integration must be:
- opt-in and disabled by default;
- component-selective, with a clear dry-run/preview and an inventory of every
  Windows setting touched;
- tested first on a disposable Incus VM with a pre-change snapshot;
- reversible, with a verified restore path for the original shell, taskbar,
  Search, services, registry values, and scheduled tasks;
- isolated from the Windows image's first-boot defaults and from host-side
  Incus, Btrfs, DwarFS, BDFS, and NVMe configuration;
- unavailable to ReactOS and LiberNT unless separately ported and validated.

Do not install WinRust silently as part of image creation, first boot, guest
setup `--all`, or a general-purpose Windows profile. Do not run its purge or
debloat features as part of this integration.

## Performance claims and measurement

The upstream README and press coverage report substantial reductions in shell
memory and faster file searches. These are upstream-reported results, not
toolkit acceptance criteria. The search comparison uses WinRust's prebuilt
NTFS MFT index and compares against an unindexed directory walk; it is not a
like-for-like comparison with Windows Search's indexed results. Index memory
also changes the measured footprint.

Any IWT benchmark must compare equivalent workloads and disclose:
- guest Windows edition/build and architecture;
- VM CPU, memory, storage controller, virtual disk, and Incus/QEMU versions;
- warm/cold cache state and index-build state;
- identical indexed/unindexed search semantics;
- process set and memory accounting method;
- repeated runs, median/variance, and raw machine-readable results.

Do not publish the 185x or 87% figures as IWT results without independent
reproduction.

## Compatibility and release gates

| Area | Initial status | Required before guest deployment |
|---|---|---|
| Windows 10/11 x64 | Upstream documents support | Test each selected guest build |
| Windows ARM64 | Upstream CI has an ARM64 build path | Separate ARM64 guest and package validation |
| Secure Boot | Not assumed | Validate installer and each selected binary/driver policy |
| Shell replacement | Not enabled | Per-component rollback and snapshot restore tests |
| Automatic updates | Not enabled by IWT | Verify signature, pin policy, rollback, and explicit update consent |
| ReactOS / LiberNT | Unsupported | Independent port and compatibility evidence |

## Acceptance criteria for this slice

- Source lock parses and pins full 40-character commit SHAs.
- Upstream and project fork are recorded separately.
- Windows build workflow verifies the checked-out source SHA.
- Upstream build and test scripts run without publishing or deploying.
- Existing Windows profiles and default guest setup remain unchanged.
- No host shell, guest shell, services, registry, or VM state are modified.
