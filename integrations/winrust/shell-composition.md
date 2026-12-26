# Cross-shell composition architecture

## Goal

Provide a common, optional desktop experience across the Windows, ReactOS, and
LiberNT guest families while preserving each guest's native shell as a
first-class, independently bootable and recoverable option.

This is a composition architecture, not a promise that one operating system's
shell binary can run inside another operating system. WinRust is a Windows
component. ReactOS and LiberNT require their own native-shell adapters and
compatibility evidence.

## Key distinction: compose capabilities, do not blindly nest shell processes

A desktop shell is more than a window. It commonly owns or coordinates the
interactive logon session, desktop window, taskbar, Start/menu surface, file
manager, shell namespace, file associations, notifications, shortcuts,
application launching, and system integration.

Consequently, embedding an entire shell by re-parenting its top-level windows
or starting two competing shell processes in one session is not a supported
default architecture. It can create duplicate taskbars/desktops, broken
focus and input routing, shell activation conflicts, Explorer restart loops,
or loss of the user's normal desktop.

The preferred model is a **shell composition host** with explicit capability
providers and adapters. It composes independently replaceable surfaces and
services through documented interfaces. It does not assume that the native
shell exposes an embeddable component API.

## Operating modes

| Mode | Behavior | Safety/default |
|---|---|---|
| Native | Boot and use the guest's native shell without WinRust takeover | Default for every guest |
| WinRust primary | WinRust owns the selected Windows desktop surfaces | Windows-only, opt-in, reversible |
| Side-by-side | Keep the native shell active and launch WinRust tools as ordinary applications | Preferred first interactive experiment |
| Composed | A composition host presents selected compatible providers (launcher, taskbar, search, file view) | Per-capability opt-in; one owner per desktop surface |
| Recovery | Restore native shell configuration and start the native shell | Always available and tested before activation |

"Nested" should mean a managed side-by-side session or a hosted application
surface where the OS explicitly supports it—not arbitrary re-parenting of a
whole shell desktop. A native file manager can be launched as a normal window
where supported; its desktop/taskbar ownership should remain native unless a
specific, tested integration point exists.

## Provider and adapter boundaries

The composition host should depend on a stable, OS-neutral capability contract,
not on WinRust internals or undocumented shell window handles.

Initial capability families:

- **Session and shell lifecycle:** detect active shell, request a controlled
  handoff, observe health, and restore the native shell.
- **Launcher and application activation:** enumerate and launch applications
  through each guest's supported mechanisms.
- **Taskbar/window inventory:** read window metadata and present a separate
  task switcher; do not take ownership of native taskbar state by default.
- **File browsing and associations:** delegate to the guest's native file
  manager or a separately implemented file provider.
- **Search:** expose a provider contract with explicit index scope, freshness,
  permissions, and result provenance. Never silently replace Windows Search.
- **Notifications, shortcuts, settings:** integrate only where the guest
  exposes documented and testable APIs.

Each adapter declares its OS family, supported versions/builds, capabilities,
permissions, lifecycle operations, limitations, and rollback behavior. Missing
capabilities degrade gracefully to the native guest implementation.

### Windows adapter

WinRust is a candidate provider for Windows-specific capabilities. Its
components must be independently selectable. The first usable integration
should be side-by-side, with WinRust tools launched without changing the
Windows shell registration. A later primary/composed mode requires verified
installation and removal behavior, shell handoff/recovery tests, and
per-component configuration ownership.

Do not assume every WinRust plugin has a public embeddable API. Until such an
API is established, treat each plugin as a standalone executable or service
with its own process boundary. Do not wrap the WinRust installer in a generic
"install everything" operation.

#### Pinned-source component inventory

The upstream README at the pinned source revision documents materially
different integration risks by component. This inventory is a design input,
not proof that any component has been tested inside an Incus guest.

| WinRust component | Documented behavior | Initial integration disposition |
|---|---|---|
| `rust-explorer-app` | Standalone file manager alongside the normal Windows taskbar; topbar not required; documented as adding a file and Start shortcut | Best candidate for a first low-impact app-launch/side-by-side experiment, after disposable-VM validation |
| `wiztree` | Disk-usage map; file and shortcut only | Ordinary application provider; no shell composition |
| `photoview` | Photo viewer; adds an Open With association but does not become default | Ordinary application provider; explicitly verify association rollback |
| `topbar` | Hides the stock taskbar and installs `reshell` hotkeys and supporting integration | Global desktop-surface takeover; exclude from the first side-by-side prototype |
| `rust-explorer` | Takes over Explorer as shell, requires topbar, and changes selected service startup/grouping settings | Shell takeover plus service-state changes; defer until full state capture and recovery tests exist |
| `rust-search` | Disables Windows Search, blocks SearchHost, and hides the taskbar search box | Search-provider replacement; defer and preserve Windows Search by default |
| `rtaskmgr-win32` | Redirects `taskmgr.exe` to the WinRust implementation | System association/command redirection; defer until exact restore behavior is validated |
| `debloat` / `purge` | Changes services/tasks/policies or removes applications; purge is documented as irreversible | Explicitly excluded from IWT shell integration |

The upstream installer also documents a **15-minute try-without-installing**
mode for its bar, Start, and quick settings. That is a useful disposable-VM
preview gate, but it is not evidence that WinRust can be embedded inside
another shell or that all components can coexist with the native taskbar.
Observe exactly which surfaces are active during the preview before treating
it as a side-by-side implementation.

The upstream README documents an automatic updater task that runs as SYSTEM
at boot and hourly after installation. IWT must not silently inherit that
behavior: any future guest installation must explicitly inspect and gate the
updater, verify its signed-manifest flow, and provide a tested disable/rollback
path before installation is permitted. The IWT source-lock policy remains
automatic-update-disabled; that policy is not a claim that the upstream
installer itself defaults to updates being disabled.

The pinned upstream README also states that the installer executable is not
code-signed. Do not treat the upstream signed update manifest as equivalent
to Authenticode signing of the installer. Artifact intake must verify the
project's manifest/signature using its documented verifier and separately
record the artifact digest.

### ReactOS adapter

ReactOS must keep its own shell and system services. The adapter should first
inventory the actual shell, application-launch, window-management, file
manager, and search capabilities of each supported ReactOS build. WinRust
binaries are not presumed to run on ReactOS, and Windows API compatibility
alone is not proof that the complete shell suite is compatible.

The common composition host may offer a shared launcher or management surface
only after a native ReactOS implementation/provider is built and tested.
Otherwise it should simply launch or expose the native ReactOS applications.

### LiberNT adapter

LiberNT remains a separate experimental guest family. Its shell, session
model, ABI/API surface, and application model must be discovered and
documented independently. Do not infer ReactOS compatibility or Windows
binary compatibility. Until the adapter passes its own test matrix, retain
native-only mode and mark composed/WinRust modes unavailable.

## Process and session isolation

- One component owns each global desktop surface at a time.
- Keep providers in separate processes; use versioned IPC with explicit
  capability negotiation and least privilege.
- Do not inject code into the native shell or patch system binaries.
- Do not re-parent arbitrary top-level shell windows as a substitute for an
  integration API.
- Keep the composition host unprivileged; elevation is a separate, explicit
  operation with a narrow action list.
- Treat guest shell configuration as guest-local state. It must not alter
  Incus host services, Btrfs/DwarFS/BDFS storage, VM profiles, or other guests.

## Rollback and recovery contract

Before enabling a primary or composed mode, capture the current shell
configuration and relevant per-user/per-machine settings. Provide a tested
recovery path that can be invoked without the composition host. Validate
recovery after forced termination, failed startup, user logoff/logon, update
failure, and snapshot restore. Never delete or disable the native shell as a
cleanup step.

## Delivery phases

1. **Architecture and inventory (this change):** define modes, capability
   contracts, compatibility boundaries, component-specific risks, and
   recovery requirements. No guest changes.
2. **Windows preview and low-impact app prototype:** use the upstream
   non-installing preview only on a disposable VM, then validate
   `rust-explorer-app` (or another component documented not to replace shell
   ownership) alongside the unchanged native desktop. Record all processes,
   registry/association changes, services, scheduled tasks, and rollback
   evidence.
3. **Windows composition prototype:** only use documented interfaces; choose
   one owner per desktop surface; test native fallback and rollback. Do not
   start with topbar, Explorer replacement, search replacement, debloat, or
   purge.
4. **ReactOS native adapter:** implement and validate its own providers. Do not
   reuse WinRust binaries by assumption.
5. **LiberNT native adapter:** discover and validate independently.
6. **Cross-family conformance:** run the same capability and recovery tests
   against each adapter, reporting supported/unsupported features explicitly.

## Acceptance criteria before any default-on behavior

- Native mode remains the default and can be restored offline.
- Each guest family has an independently verified adapter and support matrix.
- No unsupported shell-window embedding, DLL injection, or system-binary patching.
- Each global desktop surface has a single declared owner.
- Every privileged or destructive action is previewed, consented to, logged,
  and reversible.
- Failed provider startup returns the user to the native shell.
- Search results and file operations preserve guest permissions and provenance.
- Windows, ReactOS, and LiberNT compatibility claims are tested separately.
- Incus host and storage configuration remain unchanged.
