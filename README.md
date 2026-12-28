# incus-windows-toolkit

[![AI agent ready](https://img.shields.io/badge/AI_agent-ready-2ea44f?style=flat-square)](https://github.com/Interested-Deving-1896/fork-sync-all/blob/main/DOCS/ai-agent-badges.md)
[![Open in Codex](https://img.shields.io/badge/Open_in-Codex-000000?style=flat-square&logo=openai&logoColor=white)](https://chatgpt.com/codex)
[![Open in Claude Code](https://img.shields.io/badge/Open_in-Claude_Code-d97757?style=flat-square&logo=anthropic&logoColor=white)](https://claude.ai/code)
[![Open in GitHub Copilot](https://img.shields.io/badge/Open_in-GitHub_Copilot-181717?style=flat-square&logo=githubcopilot&logoColor=white)](https://github.com/copilot)
[![Open in Cursor](https://img.shields.io/badge/Open_in-Cursor-111111?style=flat-square)](https://cursor.com/agents)
[![Use with Gemini CLI](https://img.shields.io/badge/Use_with-Gemini_CLI-4285f4?style=flat-square&logo=googlegemini&logoColor=white)](https://github.com/google-gemini/gemini-cli)
[![KDE Eco](https://img.shields.io/badge/KDE%20Eco-certified-brightgreen?logo=kde&logoColor=white&style=flat-square)](https://eco.kde.org/) [![Blue Angel](https://img.shields.io/badge/Blue%20Angel-DE--UZ%20215-0055a4?style=flat-square)](https://www.blauer-engel.de/en/certification/criteria)




<!-- AI:start:what-it-does -->
This project provides a toolkit for managing Windows virtual machines on Incus, a container and virtual machine manager based on QEMU/KVM. It addresses the setup and maintenance of Windows VMs by integrating Btrfs storage, WinBtrfs guest drivers, and DwarFS image compression. It is used by system administrators and developers working with Incus to streamline VM lifecycle management and optimize storage efficiency.
<!-- AI:end:what-it-does -->

## Architecture

<!-- AI:start:architecture -->
The Incus Windows Toolkit consists of several components for managing Windows virtual machines on Incus. The main components include:

1. **CLI Tools**: Located in the `cli` directory, these scripts handle VM lifecycle operations, backups, and configuration management.
2. **Image Pipeline**: Found in `image-pipeline`, this contains scripts for building VM images, downloading ISOs, managing drivers, and handling compressed image formats with DwarFS.
3. **Profiles**: The `profiles` directory contains YAML files for VM configurations and a validation script.
4. **Tests**: The `tests` directory includes unit and integration tests for verifying functionality.
5. **Documentation**: The `doc` directory holds markdown files and man page generation scripts.

The components interact through shared scripts and configuration files. The CLI tools invoke image pipeline scripts and use profiles for VM setup. The Makefile orchestrates common tasks like installation, testing, and documentation generation.

Directory structure:
```plaintext
.
├── cli
│   ├── iwt.sh
│   ├── lib.sh
│   ├── backup.sh
├── image-pipeline
│   ├── scripts
│   │   ├── build-image.sh
│   │   ├── download-iso.sh
│   │   ├── manage-drivers.sh
│   ├── answer-files
│   ├── drivers
├── profiles
│   ├── validate.sh
├── tests
├── doc
│   ├── iwt.1.md
├── Makefile
├── README.md
```
<!-- AI:end:architecture -->

## Feature Matrix

| Area | Available capability | Entry point |
|---|---|---|
| VM lifecycle | Create, start, stop, inspect, and manage Windows VMs | `cli/iwt.sh vm` |
| Image pipeline | Build and manage Windows VM images and answer files | `image-pipeline/scripts/` |
| Guest profiles | x86_64 and ARM64 Windows desktop/server profiles, plus GPU profiles | `profiles/` |
| Storage | Btrfs pools, DwarFS, EROFS, verity, and overlay storage helpers | `storage/` |
| Backup and fleet operations | VM backup, cloud sync, monitoring, and multi-VM orchestration | `cli/backup.sh`, `cli/cloud-sync.sh`, `cli/fleet.sh` |
| Host security | AppArmor profile and VM hardening helpers | `security/` |

Capabilities depend on host prerequisites, Incus configuration, and the selected guest architecture/profile. The matrix describes repository entry points; it does not imply that every optional backend is installed or active.

## Quick Start

The toolkit requires a Linux host with Incus configured for virtual machines. From a checkout:

```bash
git clone https://github.com/Interested-Deving-1896/incus-windows-toolkit.git
cd incus-windows-toolkit
./cli/iwt.sh doctor
./cli/iwt.sh --help
```

Install system-wide with `sudo make install` after reviewing the host prerequisites. Start with the doctor check before creating or modifying any VM.

## Install


### From source

```bash
git clone https://gitlab.com/openos-project/incus_deving/incus-windows-toolkit
cd incus-windows-toolkit
sudo make install          # installs to /usr/local
sudo make PREFIX=/usr install  # or /usr for distro packaging
```

### Run without installing

```bash
./cli/iwt.sh doctor
./cli/iwt.sh vm create --name test
```

### Uninstall

```bash
sudo make uninstall
```

## Usage

<!-- Add usage examples here. This section is yours — the AI will not modify it. -->

## Configuration


```bash
iwt config init    # create ~/.config/iwt/config
iwt config edit    # open in $EDITOR
iwt config show    # display current config
```

Environment variables: `IWT_VM_NAME`, `IWT_CONFIG_FILE`, `IWT_CACHE_DIR`, `IWT_BACKUP_DIR`

## CI

<!-- AI:start:ci -->
The repository uses GitHub Actions for continuous integration and automation. Below are the workflows and their purposes:

- **ci.yaml**: Runs linting, unit tests, and integration tests. No secrets required.
- **mirror-osp-to-ooc.yaml**: Mirrors the repository from the upstream open-source project (OSP) to an out-of-core (OOC) repository. Requires `OSP_TOKEN` and `OOC_TOKEN` secrets.
- **mirror.yaml**: Mirrors the repository to a secondary remote. Requires `MIRROR_TOKEN` secret.
- **release.yaml**: Automates the release process, including tagging and artifact generation. Requires `RELEASE_TOKEN` secret.
- **trigger-artifact-mirror.yml**: Triggers artifact mirroring to external storage. Requires `ARTIFACT_STORAGE_KEY` secret.

Ensure all required secrets are configured in the repository settings for workflows to function correctly.
<!-- AI:end:ci -->

## Mirror chain

<!-- AI:start:mirror-chain -->
This repo is maintained in [`Interested-Deving-1896/incus-windows-toolkit`](https://github.com/Interested-Deving-1896/incus-windows-toolkit) and mirrored through:

```
Interested-Deving-1896/incus-windows-toolkit  ──►  OpenOS-Project-OSP/incus-windows-toolkit  ──►  OpenOS-Project-Ecosystem-OOC/incus-windows-toolkit
```

Changes flow downstream automatically via the hourly mirror chain in
[`fork-sync-all`](https://github.com/Interested-Deving-1896/fork-sync-all).
Direct commits to OSP or OOC are detected and opened as PRs back to `Interested-Deving-1896`.
<!-- AI:end:mirror-chain -->

## Contributors

<!-- AI:start:contributors -->
| Contributor | Commits |
|---|---|
| [@Interested-Deving-1896](https://github.com/Interested-Deving-1896) | 59 |
| [@ona-agent](https://github.com/ona-agent) | 6 |
| [@actions-user](https://github.com/actions-user) | 1 |
<!-- AI:end:contributors -->

## Origins

<!-- AI:start:origins -->

Original project — toolkit for running and managing Windows VMs on Incus (QEMU/KVM) with Btrfs storage.

| Origin | Host | Fork in I-D-1896 |
|--------|------|-----------------|
| [lxc/incus](https://github.com/lxc/incus) | GitHub | ✅ |
<!-- AI:end:origins -->

## Resources

<!-- AI:start:resources -->
| File | Description |
|---|---|
| [dep-graph/origins.md](https://github.com/Interested-Deving-1896/incus-windows-toolkit/blob/main/dep-graph/origins.md) | Dependency graph (Markdown table) |
<!-- AI:end:resources -->

## Accessibility

<!-- AI:start:accessibility -->
This repo uses automated accessibility auditing via `check-accessibility.yml`.

Checks include: CODEOWNERS ownership coverage, README screen-reader compatibility,
WCAG 2.1 AA HTML compliance, audio overview (espeak-ng), and Braille output (liblouis).




Run the [Check Accessibility](https://github.com/Interested-Deving-1896/incus-windows-toolkit/actions/workflows/check-accessibility.yml)
workflow to generate the first report and accessibility artifacts.
See the [W3C Web Content Accessibility Guidelines (WCAG)](https://www.w3.org/WAI/standards-guidelines/wcag/)
for the underlying accessibility reference.
<!-- AI:end:accessibility -->

## License

<!-- AI:start:license -->
[Apache-2.0](https://github.com/Interested-Deving-1896/incus-windows-toolkit/blob/main/LICENSE) © 2026 [Interested-Deving-1896](https://github.com/Interested-Deving-1896)
<!-- AI:end:license -->
