# shellrc

Personal shell configuration for **Fedora on WSL**, built around **Zsh + `z-shell/zi`** and **Starship**.

## Installation

Clone inside the WSL filesystem (not under `/mnt/`), then run the installer:

```bash
sudo dnf install -y git
git clone https://github.com/baliestri/shellrc.git ~/.shellrc
~/.shellrc/tools/install.sh
```

The installer is idempotent and uses `sudo` only when something is missing. It:

1. Installs the missing packages with `dnf`: `zsh`, `git`, `curl`, `fzf`, `ripgrep`, `fd-find`, `bat`, `eza`, `zoxide`, `jq`, `yq`.
2. Installs Starship into `~/.local/bin` with its official installer (Fedora does not package it).
3. Symlinks the Zsh and Starship configs, backing up any existing files.
4. Clones `z-shell/zi`.
5. Sets Zsh as your default shell.

`mise`, `uv`, `podman` and Nix are optional: their hooks only run when the tool is present.

## Layout

```text
shellrc/
├── tools/
│   └── install.sh                # Idempotent Fedora installer (packages, symlinks, zi, shell)
├── starship/
│   └── starship.toml             # Minimal, fast prompt
└── zsh/
    ├── zshrc                     # Deterministic loader for conf.d/[0-9][0-9]-*.zsh
    ├── conf.d/
    │   ├── 00-env.zsh            # PATH, EDITOR/PAGER fallbacks
    │   ├── 10-options.zsh        # History, AUTOCD, keybindings
    │   ├── 20-completion.zsh     # zstyle, fzf-tab previews, single cached compinit
    │   ├── 30-zi.zsh             # z-shell/zi Turbo plugins & OMZ snippets
    │   ├── 40-tools.zsh          # mise, starship, zoxide, fzf hooks + cached completions
    │   ├── 50-aliases.zsh        # Conditional modern CLI aliases
    │   └── 90-local.zsh          # Machine-local overrides (~/.zshrc.local)
    └── snippets/
        ├── git-flow.zsh          # git flow aliases
        └── gnupg-as-ssh.zsh      # GPG SSH agent (disabled by default)
```

## Enabling `gnupg-as-ssh.zsh`

`zsh/snippets/gnupg-as-ssh.zsh` is **disabled by default**. To use `gpg-agent` as your SSH agent, uncomment its `zi snippet` line in `zsh/conf.d/30-zi.zsh`.

## License

shellrc is licensed under the [zlib/libpng License](LICENSE.md).
