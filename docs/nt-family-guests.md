# NT-family guest targets

The toolkit supports Windows VM management today. ReactOS and LiberNT are
separate, opt-in integration targets under investigation; they are not Windows
profiles and must not inherit Windows 11 TPM/Secure Boot requirements.

## Target identifiers

| ID | Guest | State | Profile policy |
|---|---|---|---|
| `windows` | Windows | Existing toolkit target | Preserve all existing profiles and behavior |
| `reactos` | ReactOS | Investigation only | Separate profile only after image and QEMU validation |
| `libernt` | LiberNT | Experimental investigation | Separate profile only after pinned image and QEMU validation |

The ntlinux target contract is maintained at
[ntlinux/targets.json](https://github.com/Interested-Deving-1896/ntlinux/blob/main/targets.json).

## Safety and validation gates

- Use disposable VMs and isolated test networking.
- Do not mount host-sensitive directories by default.
- Pin source commits or official artifacts and record SHA-256 digests.
- Check Incus, QEMU, host architecture, machine type, firmware, storage,
  display, and network compatibility independently for each guest.
- Do not infer guest support from an upstream source tree listing architectures.
- Do not reuse Windows TPM, Secure Boot, VirtIO, Hyper-V, or guest-agent
  assumptions without evidence for the selected guest.
- Export guest identity, source revision, artifact digest, architecture, VM
  configuration, firmware, boot/install results, logs, and unsupported reasons.
- Never publish or sign artifacts from untrusted pull-request workflows.

## Current status

No ReactOS or LiberNT profile is declared supported by this document. The
existing Windows profiles are unchanged. A future profile must be added only
after the image format and boot configuration have been reproduced in a
disposable Incus/QEMU VM and covered by tests.
