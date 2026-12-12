#!/usr/bin/env zsh
# Machine-local overrides (never tracked in dotfiles).

if [[ -f "${HOME}/.zshrc.local" ]]; then
  source "${HOME}/.zshrc.local"
fi
