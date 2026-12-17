#!/usr/bin/env zsh
# Conditional aliases for modern CLI tools.

alias reload='exec zsh'
alias g='git'

if (( $+commands[bat] )); then
  alias cat='bat --paging=never'
fi

if (( $+commands[rg] )); then
  alias grep='rg'
fi
