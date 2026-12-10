# Applications: installation and acceptance

Do not run mutating commands on a working desktop. Take a clean VM snapshot.
Desktop and application installation must run from a local TTY before the first graphical login.
No desktop manager, authentication agent or locker is added. Alacritty is unchanged.

## Source review gate (maintainer, not end-user setup)

The two pin files contain recorded revisions. A release maintainer must review the
actual commits and commit their full 40-character SHA values. Pinning an arbitrary
latest revision without review is not a security check. Review all files in the
AUR recipe (including wrapper, desktop entry and any install hooks), the upstream
binary source URL, hashes and package privileges. Review the LazyVim starter Lua
and its bootstrap chain. For example, clone in a scratch directory:

```bash
review=$(mktemp -d)
git clone https://aur.archlinux.org/brave-bin.git "$review/brave"
git clone https://github.com/LazyVim/starter.git "$review/lazyvim"
git -C "$review/brave" rev-parse HEAD
git -C "$review/brave" ls-tree -r --name-only HEAD
git -C "$review/brave" show HEAD:PKGBUILD
git -C "$review/lazyvim" rev-parse HEAD
git -C "$review/lazyvim" ls-tree -r --name-only HEAD
```

After reviewing every relevant file and confirming these are current, supported
revisions, write each reviewed SHA to `sources/brave-bin.commit` and
`sources/lazyvim-starter.commit`. Commit the pins. The installer checks out these
exact commits and will refuse to install without them. Refresh browser pins for
security updates; don't leave an old browser pinned indefinitely. AUR checksums
are recipe-provided, not an independent vendor signature. No AUR helper is used.
LazyVim still downloads plugins and tools at bootstrap; its generated lockfile
is not a pre-reviewed lockfile. Full supply-chain review, plugin locks and browser
update automation are deferred. Treat this as a development installer, not a
security-hardened production release.

## Installation (fresh VM only)

```bash
bash tests/run.sh
bash install.sh --plan
bash install.sh --check
bash install.sh --install-desktop
bash install.sh --install-apps
sudo reboot
```

Application installation deliberately refuses to overwrite existing app configurations. On a
partial failure restore the VM snapshot rather than deleting files blindly.
Standard XDG paths are required. Application installation uses a full pacman upgrade and build
prerequisites (`base-devel`); some dependencies are substantial. No optional
SMB, phone, RAW or file chooser replacement integrations are selected. Signed
Strata stable archive is verified against a pinned upstream key; no checksum-only
fallback. It is installed per-user, including its launcher and FileManager1
service. No PATH change: launch from the application menu or `~/.local/bin/strata`.
The browser retains its binaries, sandbox, Shields, updates and Safe Browsing.
Sponsored new-tab content lacks a confirmed dedicated policy in the current policy;
check the new-tab settings manually. `brave://policy` will display managed status.

## Acceptance

- Log in through Noctalia Greeter. Test lock, logout and native Polkit prompt.
- Super+Q opens Alacritty; Super+E opens Strata; Super+B opens Brave.
- `xdg-mime query default inode/directory` returns `io.github.lgse.Strata.desktop`.
- `xdg-mime query default x-scheme-handler/https` returns `brave-browser.desktop`.
- Use Brave's downloaded-file “Show in folder” and check Strata opens.
- Inspect `brave://policy` and confirm every managed setting is recognized and OK.
- Confirm Brave sandbox status at `brave://sandbox`; do not bypass it.
- Run `nvim` and `:LazyHealth`, verify installed plugins and parser support.
- Review private installer log. No runtime or Arch install is validated by fixture tests.
