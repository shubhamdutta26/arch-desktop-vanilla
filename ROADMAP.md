# Roadmap

The modular installer, application setup, hardware integration, security baseline,
combined installation and update workflow are implemented. A successful clean
physical installation has been reported; detailed runtime acceptance results
are not yet recorded.

## Remaining release checks

- [ ] Verify both combined installation modes, first-login theme generation, Git setup and native rollback on fresh Arch.
- [ ] Capture final live desktop preferences; verify square window/bar corners, workspace indicators and screenshot folder/shortcuts on the personal installation.

- [ ] Record the successful hardware install and post-reboot acceptance results.
- [ ] Complete fresh VM, failure/recovery and update-path testing.
- [ ] Verify graphics, audio, networking, Bluetooth, suspend and firewall behavior.
- [ ] Review LazyVim bootstrap and plugin/tool locks, Strata release pinning and update strategy.
- [ ] Define package reproducibility scope and verify release signing/bootstrap with trusted keys.
- [ ] Approve the supported hardware scope and prepare a private stable release.

See [native acceptance](docs/ACCEPTANCE.md) and [installation and recovery](docs/INSTALLATION.md).
Do not mark unchecked acceptance items complete or publish a stable release until verified.
