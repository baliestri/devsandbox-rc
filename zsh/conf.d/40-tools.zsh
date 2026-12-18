#!/usr/bin/env zsh
# Conditional tool hooks (mise, starship, zoxide, fzf) and cached completions.

(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[fzf] )) && source <(fzf --zsh)

# WSL: report CWD to Windows Terminal (OSC 9;9) so split pane / duplicate tab preserves directory.
if [[ -n "${WSL_DISTRO_NAME:-}" ]] && (( $+commands[wslpath] )); then
  autoload -Uz add-zsh-hook
  __wt_set_cwd() {
    printf '\e]9;9;%s\e\\' "$(wslpath -w "${PWD}")"
  }
  add-zsh-hook precmd __wt_set_cwd
fi

# Generate and cache CLI completions once per installed tool
_comp_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"
[[ -d "${_comp_dir}" ]] || mkdir -p "${_comp_dir}"

if (( $+commands[mise] )) && [[ ! -f "${_comp_dir}/_mise" ]]; then
  mise completion zsh > "${_comp_dir}/_mise" 2>/dev/null || rm -f "${_comp_dir}/_mise"
fi
if (( $+commands[uv] )) && [[ ! -f "${_comp_dir}/_uv" ]]; then
  uv generate-shell-completion zsh > "${_comp_dir}/_uv" 2>/dev/null || rm -f "${_comp_dir}/_uv"
fi
if (( $+commands[podman] )) && [[ ! -f "${_comp_dir}/_podman" ]]; then
  podman completion zsh > "${_comp_dir}/_podman" 2>/dev/null || rm -f "${_comp_dir}/_podman"
fi
if (( $+commands[starship] )) && [[ ! -f "${_comp_dir}/_starship" ]]; then
  starship completions zsh > "${_comp_dir}/_starship" 2>/dev/null || rm -f "${_comp_dir}/_starship"
fi

unset _comp_dir
