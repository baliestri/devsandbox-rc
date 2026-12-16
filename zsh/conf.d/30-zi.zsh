#!/usr/bin/env zsh
# z-shell/zi bootstrap and Turbo plugin configuration.

typeset -A ZI
ZI[HOME_DIR]="${HOME}/.zi"
ZI[BIN_DIR]="${ZI[HOME_DIR]}/bin"

if [[ ! -f "${ZI[BIN_DIR]}/zi.zsh" ]]; then
  print -P "%F{33}▓▒░ %F{160}Installing (%F{33}z-shell/zi%F{160})…%f"
  command mkdir -p "${ZI[HOME_DIR]}" && command chmod g-rwX "${ZI[HOME_DIR]}"
  command git clone -q --depth=1 --branch main https://github.com/z-shell/zi "${ZI[BIN_DIR]}" \
    && print -P "%F{33}▓▒░ %F{34}Installation successful.%f%b" \
    || print -P "%F{160}▓▒░ The clone has failed.%f%b"
fi

if [[ ! -f "${ZI[BIN_DIR]}/zi.zsh" ]]; then
  return 0
fi

source "${ZI[BIN_DIR]}/zi.zsh"

# Helper for concise Turbo ice declarations
__zi_turbo() {
  local wait_val="${1}"
  shift
  zi ice depth"1" lucid wait"${wait_val}" "$@"
}

# 1. fzf-tab must load after compinit and before syntax highlighting / autosuggestions
if (( $+commands[fzf] )); then
  __zi_turbo "0a"
  zi light Aloxaf/fzf-tab
fi

# 2. Core Zsh UX plugins (Fast Syntax Highlighting, autosuggestions, completions, history search)
__zi_turbo "0b" blockf atpull"zi creinstall -q ."
zi light zsh-users/zsh-completions

__zi_turbo "0b" atload"_zsh_autosuggest_start"
zi light zsh-users/zsh-autosuggestions

__zi_turbo "0b" atinit"ZI[COMPINIT_OPTS]=-C; zicompinit; zicdreplay"
zi light z-shell/F-Sy-H

__zi_turbo "0c" atload'bindkey "^[[A" history-substring-search-up; bindkey "^[[B" history-substring-search-down'
zi light zsh-users/zsh-history-substring-search

# 3. Productivity plugins
# autopair rebinds ^H (Ctrl+Backspace) to delete one character, so restore word deletion.
__zi_turbo "0c" pick"autopair.zsh" atload"bindkey '^H' backward-kill-word"
zi light hlissner/zsh-autopair

__zi_turbo "0c"
zi light MichaelAquilina/zsh-you-should-use

# 4. Stack integrations (Nix, eza, OMZ libs & focused plugins)
__zi_turbo "0c" has"nix"
zi light chisui/zsh-nix-shell

__zi_turbo "0c" has"eza" atinit"AUTOCD=1"
zi light z-shell/zsh-eza

zi depth"1" lucid wait"1a" for \
  OMZL::functions.zsh \
  OMZL::git.zsh \
  OMZL::directories.zsh \
  OMZL::clipboard.zsh \
  OMZL::termsupport.zsh

zi depth"1" lucid wait"1b" for \
  atload"unalias grv g 2>/dev/null || true" OMZP::git \
  OMZP::sudo \
  OMZP::extract

# Local snippets
__zi_turbo "1c" has"git-flow"
zi snippet "${ZSH_CONFIG_DIR}/snippets/git-flow.zsh"

# Optional: GPG agent as SSH agent (disabled by default).
# Uncomment if you want gpg-agent to serve SSH keys:
# zi snippet "${ZSH_CONFIG_DIR}/snippets/gnupg-as-ssh.zsh"
