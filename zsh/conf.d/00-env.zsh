#!/usr/bin/env zsh
# Core environment variables, PATH, and devsandbox profile integration.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Load devsandbox / Nix / Podman profile hooks safely under sh emulation
if [[ -f "${ZSH_CONFIG_DIR}/snippets/devsandbox-env.zsh" ]]; then
  source "${ZSH_CONFIG_DIR}/snippets/devsandbox-env.zsh"
fi

# Deduplicate PATH and FPATH
typeset -gU cdpath fpath mailpath path

for _dir in \
  "${HOME}/.local/bin" \
  "${HOME}/.local/sbin" \
  "${HOME}/.local/share/pnpm" \
  "${HOME}/.dotnet/tools"; do
  [[ -d "${_dir}" ]] && path=("${_dir}" $path)
done
unset _dir

# Editor fallback chain
if (( $+commands[nvim] )); then
  export EDITOR="nvim"
elif (( $+commands[vim] )); then
  export EDITOR="vim"
elif (( $+commands[nano] )); then
  export EDITOR="nano"
else
  export EDITOR="vi"
fi
export VISUAL="${EDITOR}"

# Pager fallback chain
export LESS="-g -i -M -R -S -w -X -z-4"
if (( $+commands[bat] )); then
  export PAGER="bat --style=plain --paging=always"
else
  export PAGER="less"
fi

export CLICOLOR=1
export BLOCK_SIZE="human-readable"
