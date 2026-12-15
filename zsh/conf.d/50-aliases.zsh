#!/usr/bin/env zsh
# Conditional aliases for modern CLI tools.

alias reload='exec zsh'
alias g='git'

if (( $+commands[bat] )); then
  alias cat='bat --paging=never'
fi

if (( $+commands[podman] )); then
  alias d='podman'
elif (( $+commands[docker] )); then
  alias d='docker'
fi

# WSL: talk to the remote Podman service, except for `podman machine`.
if [[ -n "${WSL_DISTRO_NAME:-}" ]] && (( $+commands[podman] )); then
  podman() {
    if [[ "$1" == "machine" ]]; then
      command podman "$@"
    else
      command podman --remote "$@"
    fi
  }
fi

if (( $+commands[rg] )); then
  alias grep='rg'
fi
