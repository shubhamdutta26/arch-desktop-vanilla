# Git and GitHub CLI

Both combined installation modes install Git, GitHub CLI (`gh`), less and
Neovim. Git defaults are managed separately from desktop appearance. On an
existing installation, install missing packages with a full Arch upgrade:

```bash
sudo pacman -Syu --needed git github-cli less
bash scripts/setup-git.sh
bash scripts/setup-git.sh --apply
```

No sudo is needed for the configuration scripts. They can run in a desktop
session. Do not edit Git settings concurrently with setup.

The script installs the repository's `config/git/config` as
`~/.config/git/arch-desktop.conf` and prepends a marked include to
`~/.config/git/config`. All existing bytes after that block are retained;
explicit settings later in the file, in `~/.gitconfig` and per repository
have higher precedence. Edit your own settings rather than the managed file.
No Git identity, token, SSH key, authentication helper or login is installed
by this script. It refuses symlinked destinations, invalid syntax, custom
XDG/global paths and conflicting unmanaged defaults files.

Set identity locally, only if not already configured:

```bash
git config --global user.name "YOUR NAME"
git config --global user.email "YOUR EMAIL"
```

Authenticate manually if needed (`workflow` permission is needed to push
workflow file changes with the GitHub CLI's OAuth token):

```bash
gh auth login --hostname github.com --git-protocol https --web --scopes workflow
gh auth setup-git
```

Review effective options without printing credentials (do not restrict the query
to `--global`, since Git versions may select only one global file with that flag):

```bash
git config --show-origin --get core.editor
git config --show-origin --get alias.lg
git config --show-origin --get pull.rebase
```

Defaults include Neovim, less, main for new repositories, rebase on pull,
prune on fetch, simple push with automatic upstream setup, histogram diff,
zdiff3 merge conflicts and common aliases. Existing explicit settings win.

## Recovery

Each actual Git setup change saves previous file contents in a private
`~/.local/state/arch-desktop/git-config-*` directory (the exact directory is
printed). A failed write triggers a best-effort automatic restoration. For
manual rollback, first back up your current files, then restore the original
`config` and `arch-desktop.conf` from the appropriate backup; if a file has a
`.was-absent` marker instead, remove that corresponding managed destination
only after checking for newer edits. Backup files are private (0600), and
may contain existing sensitive configuration. Do not commit or share them.
This backup is separate from desktop rollback. No packages are removed.
