# DevSandbox RC

Personal shell configuration built around **Zsh + `z-shell/zi`** and **Starship**, designed to pair cleanly with [`devsandbox`](https://github.com/baliestri/devsandbox) (and any Linux/WSL/Dev Container environment).

## Architecture

- **Binaries (`devsandbox` / `shell-utils`)**: `zsh`, `starship`, `fzf`, `ripgrep`, `fd`, `bat`, `eza`, `zoxide`, `jq`, `yq`.
- **Personal configuration (this repo)**: modular Zsh config (`zsh/conf.d/[0-9][0-9]-*.zsh`), `z-shell/zi` plugins, `fzf-tab` completion previews, conditional tool hooks, and `starship/starship.toml`.

## Installation

### Local / Manual

```bash
./install.sh
```

### VS Code / Dev Containers (`settings.json`)

Once extracted into its own GitHub repository (e.g., `baliestri/devsandbox-rc`):

```json
{
  "dotfiles.repository": "baliestri/devsandbox-rc",
  "dotfiles.targetPath": "~/devsandbox-rc",
  "dotfiles.installCommand": "install.sh"
}
```

## Layout

```text
devsandbox-rc/
├── install.sh                    # Idempotent Dev Containers installer (symlinks + zi bootstrap)
├── starship/
│   └── starship.toml             # Minimal, fast prompt for devcontainers & Linux
└── zsh/
    ├── zshrc                     # Deterministic loader for conf.d/[0-9][0-9]-*.zsh
    ├── conf.d/
    │   ├── 00-env.zsh            # PATH, EDITOR/PAGER fallbacks, devsandbox profile hook
    │   ├── 10-options.zsh        # History, AUTOCD, keybindings
    │   ├── 20-completion.zsh     # zstyle, fzf-tab previews, single cached compinit
    │   ├── 30-zi.zsh             # z-shell/zi Turbo plugins & OMZ snippets
    │   ├── 40-tools.zsh          # mise, starship, zoxide, fzf hooks + cached completions
    │   ├── 50-aliases.zsh        # Conditional modern CLI aliases
    │   └── 90-local.zsh          # Machine-local overrides (~/.zshrc.local)
    └── snippets/
        ├── devsandbox-env.zsh    # Zsh-safe loader for /etc/profile.d/devsandbox*.sh
        └── gnupg-as-ssh.zsh      # Container-safe GPG SSH agent (disabled by default)
```

## Re-enabling `gnupg-as-ssh.zsh`

`zsh/snippets/gnupg-as-ssh.zsh` is fixed and container-safe, but **disabled by default**. To enable it on a native Linux host, uncomment its `zi snippet` line in `zsh/conf.d/30-zi.zsh`.

## License

devsandbox-rc is licensed under the [zlib/libpng License](https://github.com/baliestri/devsandbox-rc/blob/main/LICENSE.md).
