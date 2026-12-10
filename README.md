# Arch Desktop

Minimal, vanilla, modular, security-focused Arch Linux + Hyprland + Noctalia.
Status: **v0.6.1-dev**. Clean installation on physical hardware reported successful; full acceptance and release verification remain pending.

## Target

Arch x86_64, standard Linux kernel, Bash, Hyprland, Noctalia (including native
bar, launcher, notifications, locking, logout, wallpaper and clipboard), greetd
with Noctalia Greeter, Strata, Brave Stable with managed policies, Alacritty,
Neovim/LazyVim, Starship (Bash prompt), PipeWire/WirePlumber, NetworkManager, BlueZ, Polkit with Noctalia's
native agent, Hyprland/GTK portals, grim/slurp, wl-clipboard, power-profiles-daemon.
No alternate greeter, locker, authentication agent, shell, bar or app launcher.
No Kitty, brave-debloater or Brave Origin in the base install. An optional
[personal desktop profile](profiles/personal/README.md) is maintained separately.
Essential dependencies may be pulled in by the selected packages.

## Quick start

Start with a fresh x86_64 Arch installation, the standard `linux` kernel,
a working NetworkManager connection and an ordinary sudo-capable user.
Use a local TTY, not SSH or an existing graphical session. Take a VM snapshot
or a verified independent backup before installation. From the repository:

```bash
bash install.sh --check
bash install.sh --install
```

When installation completes successfully:

```bash
sudo reboot
```

After graphical login, run `bash tests/acceptance.sh` to check the installed system.
See [installation, updates and recovery](docs/INSTALLATION.md) for details.

## Installer commands

| Command | Purpose |
| --- | --- |
| `bash install.sh` or `bash install.sh --check` | Check local prerequisites; no installation. |
| `bash install.sh --plan` | Validate manifests and show planned components. |
| `bash install.sh --install` | Install the complete desktop and applications. |
| `bash install.sh --update` | Upgrade official packages and the current reviewed Brave recipe on a completed installation. |
| `bash install.sh --help` | Show all options. |
| `bash install.sh --version` | Print the installer version. |

`--check` writes only a private log in
`${XDG_STATE_HOME:-$HOME/.local/state}/arch-desktop/` (0700 directory, 0600 log).
It does not use sudo, connect to the network or modify packages, services or
configuration. Sudo authorization, internet access, storage capacity, package
versions, GPU support and signature policy are not validated by this check.
`--plan` is non-mutating and works on a suitable Bash Linux host.

For staged debugging on a fresh test system only, run these in order before reboot:

1. `bash install.sh --install-desktop` — [graphical desktop](docs/DESKTOP.md).
2. `bash install.sh --install-apps` — [applications and source review](docs/APPLICATIONS.md).
3. `bash install.sh --install-integration` — [hardware and services](docs/INTEGRATION.md).
4. `bash install.sh --install-security` — [security configuration](docs/SECURITY.md).

The combined install is the recommended path; do not mix it with the individual
commands or blindly retry a partial installation. Restore the clean snapshot
or backup if installation fails. Mutating commands check effective official
repository signature policy. If Git/curl/sudo are missing, provision them during
base installation or use a full upgrade (`pacman -Syu --needed`).
Strata and LazyVim updates are separate; reviewed pins must be kept current.
Signed development bootstrap scripts are provided, but release trust setup
and verification are still pending.

## Design

- Manifests contain package names only, one per line, comments begin with `#`.
- Modules are functions sourced by the entry point, never run implicitly.
- Privileged operations must be narrow, explicit and fail closed.
- Keep upstream configuration defaults except necessary integration/security.
- No personal paths, keys, tokens, or private repository details in source.
- Full-system upgrades only; never use `pacman -Sy` followed by selective installs.
- Do not weaken package signature checks, browser sandboxing or sudo policies.
- Bootstrap verifies a versioned release using an independently trusted keyring;
  never pipe a moving remote branch to Bash.
- LUKS2 and Secure Boot are separate base-install decisions, not automated here.
- Arch rolling-release package manifests alone do not ensure identical versions.

## Personal desktop profile

See [profile capture, restoration and rollback](profiles/personal/README.md). The base
installer does not apply this profile. Preview with `bash scripts/apply-desktop.sh`;
apply from a local TTY after logging out with `bash scripts/apply-desktop.sh --apply`.

## Testing

`bash tests/run.sh` performs Bash syntax checks, manifest validation tests, CLI
failure-path tests, OS fixture tests and private log tests. ShellCheck runs if
installed; GitHub Actions requires it. CI is not an Arch installation test.

For fresh-VM installation, post-reboot checks, failure recovery and release gates,
see [native acceptance testing](docs/ACCEPTANCE.md). Run `bash tests/acceptance.sh`
only after graphical login on the disposable test system.

See [roadmap](ROADMAP.md), [sources](docs/SOURCES.md), and [changelog](CHANGELOG.md).
This is a private project. Keep the repository private; review licensing and
release trust before any future publication.
