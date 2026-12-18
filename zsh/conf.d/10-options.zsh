#!/usr/bin/env zsh
# Shell behavior, history management, and keybindings.

_zsh_state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/zsh"
[[ -d "${_zsh_state_dir}" ]] || mkdir -p "${_zsh_state_dir}"

export HISTFILE="${_zsh_state_dir}/history"
export HISTSIZE=20000
export SAVEHIST=20000
unset _zsh_state_dir

# History options (SHARE_HISTORY already handles incremental append; do not combine with INC_APPEND_HISTORY)
setopt BANG_HIST
setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt HIST_VERIFY

# Navigation and usability
setopt AUTOCD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt NO_NOMATCH

# Treat non-alphanumeric characters (@, /, ., -, _, etc.) as word boundaries
# for ^W, ^H (Ctrl+Backspace), Ctrl+Delete, and Ctrl+Left/Right.
WORDCHARS=''

# Standard Emacs keybindings + common terminal navigation keys
bindkey -e
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[3;5~' kill-word
bindkey '^H' backward-kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
