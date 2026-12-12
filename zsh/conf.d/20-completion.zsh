#!/usr/bin/env zsh
# Completion styling, fzf-tab preview config, and single cached compinit.

_zsh_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
_zsh_comp_dir="${_zsh_cache_dir}/completions"
[[ -d "${_zsh_comp_dir}" ]] || mkdir -p "${_zsh_comp_dir}"

fpath=(
  "${_zsh_comp_dir}"
  "${ZSH_CONFIG_DIR}/completers"
  /usr/local/share/zsh-completions
  $fpath
)

# Completion styling
zstyle ':completion:*' completer _complete _expand _ignored _approximate
zstyle ':completion:*' matcher-list '' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|[._-]=* r:|=*' '+l:|=* r:|=*'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${_zsh_cache_dir}/zcompcache"
zstyle ':completion:*' rehash true
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*:matches' group 'yes'
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'
zstyle ':completion:*:corrections' format ' %F{green}-- %d (errors: %e) --%f'
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:messages' format ' %F{purple}-- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'
zstyle ':completion:*:functions' ignored-patterns '(_*|pre(cmd|exec))'

# Use fzf-tab menu when fzf is installed; otherwise standard Zsh menu select
if (( $+commands[fzf] )); then
  zstyle ':completion:*' menu no
  zstyle ':fzf-tab:*' switch-group '<' '>'
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
    zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always $realpath'
  fi
  if (( $+commands[bat] )); then
    zstyle ':fzf-tab:complete:*:*' fzf-preview '[[ -f $realpath ]] && bat --color=always --style=numbers --line-range=:80 $realpath || true'
  fi
else
  zstyle ':completion:*' menu select
fi

# Single compinit with 24h cache check (-u accepts Nix store / system completion dirs cleanly)
autoload -Uz compinit bashcompinit
_zcompdump="${_zsh_cache_dir}/zcompdump"
if [[ -f "${_zcompdump}" && -z "${_zcompdump}"(#qN.mh+24) ]]; then
  compinit -u -C -d "${_zcompdump}"
else
  compinit -u -d "${_zcompdump}"
fi
bashcompinit

unset _zsh_cache_dir _zsh_comp_dir _zcompdump
