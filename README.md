# Arch Desktop

Minimal, vanilla, modular, security-focused Arch Linux + Hyprland + Noctalia.
Development status: **Phase 7 acceptance testing**. Installer v0.6.0-dev; not a stable release.

## Target

Arch x86_64, standard Linux kernel, Bash, Hyprland, Noctalia (including native
bar, launcher, notifications, locking, logout, wallpaper and clipboard), greetd
with Noctalia Greeter, Strata, Brave Stable with managed policies, Alacritty,
Neovim/LazyVim, PipeWire/WirePlumber, NetworkManager, BlueZ, Polkit with Noctalia's
native agent, Hyprland/GTK portals, grim/slurp, wl-clipboard, power-profiles-daemon.
No alternate greeter, locker, authentication agent, shell, bar or app launcher.
No Kitty, brave-debloater, Brave Origin, custom themes or personal configuration.
Essential dependencies may be pulled in by the selected packages.

## Phase 6 usage

From this repository as an ordinary user:

```bash
bash tests/run.sh
bash install.sh --plan
bash install.sh --check
```

`--plan` validates and prints manifests on any suitable Bash Linux host.
`--check` requires a booted x86_64 Arch installation with a normal user and
systemd. It checks local prerequisites only and writes a private log in
`${XDG_STATE_HOME:-$HOME/.local/state}/arch-desktop/` (mode 0700 directory, 0600 log).
It does not use sudo, connect to the network, install packages, change services,
or modify existing desktop configuration.

On a fresh Arch VM from a local TTY, `bash install.sh --install` runs all stages
with a private recovery record. Take a snapshot first; see [Phase 6](docs/PHASE6.md).
`--update` upgrades official packages and a current reviewed Brave recipe on a
completed installation; Strata/LazyVim updates remain separate. Signed release
bootstrap scripts are provided but no release or trust key is published yet.

For staged debugging only, `bash install.sh --install-desktop` installs
the Phase 2 graphical foundation. It performs a full system upgrade, configures
Noctalia and enables greetd for next boot; it does not reboot. See
[Phase 2 acceptance and recovery](docs/PHASE2.md) before running.
Before reboot, use `bash install.sh --install-apps` to add Phase 3 applications.
The two reviewed development revision pins are recorded; check for updates
and re-review before release. See
[Phase 3 source review and acceptance](docs/PHASE3.md). Phase 3 is clean-VM only;
restore a snapshot before retrying a failed application installation.
After Phase 3 and before reboot, use `bash install.sh --install-integration`
to install hardware-selected graphics packages and enable desktop services.
See [Phase 4 hardware and service acceptance](docs/PHASE4.md).
Before reboot, `bash install.sh --install-security` configures nftables and
conservative sysctl settings. See [Phase 5 security acceptance](docs/PHASE5.md).
All mutating commands now check effective official repository signature policy.
If Git/curl/sudo are missing, provision them during base installation or install
missing prerequisites using a normal full upgrade (`pacman -Syu --needed`).
Sudo authorization, actual internet access, storage capacity, package versions,
GPU support and signature policy are not validated by the read-only `--check`.

## Design

- Manifests contain package names only, one per line, comments begin with `#`.
- Modules are functions sourced by the entry point, never run implicitly.
- Future privileged operations must be narrow, explicit and fail closed.
- Keep upstream configuration defaults except necessary integration/security.
- No personal paths, keys, tokens, or private repository details in source.
- Full-system upgrades only; never use `pacman -Sy` followed by selective installs.
- Do not weaken package signature checks, browser sandboxing or sudo policies.
- Bootstrap verifies a versioned release using an independently trusted keyring;
  never pipe a moving remote branch to Bash.
- LUKS2 and Secure Boot are separate base-install decisions, not automated here.
- Arch rolling-release package manifests alone do not ensure identical versions.

## Testing

`bash tests/run.sh` performs Bash syntax checks, manifest validation tests, CLI
failure-path tests, OS fixture tests and private log tests. ShellCheck runs if
installed; GitHub Actions requires it. CI is not an Arch installation test.

For fresh-VM installation, post-reboot checks, failure recovery and release gates,
see [Phase 7 acceptance testing](docs/PHASE7.md). Run `bash tests/acceptance.sh`
only after graphical login on the disposable test system.

See [roadmap](ROADMAP.md), [sources](docs/SOURCES.md), and [changelog](CHANGELOG.md).
A public repository and license have not been created or selected by this scaffold.
Choose a license and review all files before publishing.
