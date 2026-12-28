# FSA consumer boundary

This repository consumes the `infra-core` profile from fork-sync-all; it is not the fork-sync-all control plane.

The consumer profile intentionally does not include the FSA-owned validator package, control-plane manifests, or the root `.yamllint.yml` policy. A workflow that invokes those validators therefore cannot be inherited by this repository as part of `infra-core`. Keep FSA control-plane validation in the source repository/profile that owns those contracts, and keep this repository's own CI focused on the toolkit's profiles, scripts, tests, and guest-integration contracts.

Do not make a consumer appear compliant by adding empty placeholder manifests or no-op validator scripts. If a future consumer needs an FSA contract, add the complete contract and its validator as an explicit, reviewed profile dependency.

The canonical profile correction is tracked in [fork-sync-all#1782](https://github.com/Interested-Deving-1896/fork-sync-all/pull/1782); the toolkit-side CI baseline and consumer correction are tracked in [#40](https://github.com/Interested-Deving-1896/incus-windows-toolkit/pull/40).
