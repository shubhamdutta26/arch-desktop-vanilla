# Changelog

## 0.7.0-dev

- Add Strata user PATH setup, GVFS SMB/MTP backends and RealtimeKit; preserve signed installation.
- Automatically configure the native Strata file chooser after sudo authorization is released, preserving existing portal backends.
- Seed the Noctalia theme and stable signed Strata update checks on fresh installs; retain existing Strata settings.
- Disable automatic greeter appearance sync in both profiles without changing authorization policy.

- Add modular personal Hyprland and Noctalia profiles with portable preferences.
- Fix native acceptance for the nftables oneshot loader; live rule inspection remains required.
- Retain the scratchpad shortcut and remove its duplicate screenshot binding.
- Remove tracked Python bytecode; document public-repository hygiene and release gates.

- Create a private screenshot output directory when missing; retain existing files.
- Extend portable Noctalia capture and restoration to include corner radii, workspace pill sizes and screenshot output preferences.
- Document the screenshot shortcuts and fresh-install profile acceptance checks.

- Integrate optional personal profile restoration into the combined installer; record the selected profile.
- Add GitHub CLI and portable Git defaults, with non-destructive standalone setup and private backups.

- Add portable desktop profile capture, validated offline restoration and private rollback backups.
- Include less and Starship in the base manifest; initialize Starship in Bash without replacing user settings.

- Replace development-stage labels with descriptive installer messages and documentation.
- Retain legacy generated configuration markers for compatibility; no installation logic changes.

## 0.6.1-dev

- Fix missing /var/backups on barebones Arch for greeter and firewall backups.
- Install base dependencies before desktop and application integration, including xdg-utils.
- Check application tools before third-party downloads/builds and verify all manifest packages before marking completion.
- Add non-mutating regression tests for the first physical installation failures.

## 0.6.0-dev

- Combine installation stages with inventory, failure marker and deferred LazyVim bootstrap.
- Isolate Brave builds in a temporary restricted system service and require a current reviewed recipe.
- Add official package/Brave update command and development release signing/bootstrap.
- Remove redundant Mesa VA-API virtual package name and declare Brave build dependencies.
- Document snapshot recovery and outstanding dependency-lock and native-test blockers.

## 0.5.0-dev

- Require trusted signatures for official repository packages in mutating actions.
- Add dual-stack nftables firewall and conservative sysctl hardening, deferred to reboot.
- Protect existing firewall and security configuration; log enabled services.
- Fix ShellCheck false positive in mocked service test.

## 0.4.0-dev

- Add PCI vendor graphics detection, Mesa/VA-API, Intel audio firmware and VM Vulkan fallback.
- Enable selected system/user services without restarting the live network.
- Add portal activation integration, fixture tests and acceptance guide.

## 0.3.0-dev

- Add signed Strata installation, reviewed Brave AUR build and managed policies,
  reviewed LazyVim starter bootstrap, application dependencies and MIME/keybindings.
- Require source review pins before application installation; clean VM only.
- Add signature and archive tamper tests.


## 0.2.0-dev

- Add partial official-package desktop installation, upstream Lua integration,
  native Polkit configuration, Noctalia Greeter setup and safe TTY checks.
- Add fixture tests and VM acceptance/recovery instructions.

## 0.1.0-dev

- Added non-destructive installer entry point, private logs and preflight checks.
- Added declarative package manifests and upstream source inventory.
- Added Bash tests and read-only GitHub Actions CI definition.
- Full desktop installation and security configuration remain unimplemented.
