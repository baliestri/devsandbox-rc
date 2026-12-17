#!/usr/bin/env zsh
# Core environment variables and PATH.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Nix only hooks itself into bash, so load its profile script here
# (single-user install first, then multi-user).
for _hook in \
  "${HOME}/.nix-profile/etc/profile.d/nix.sh" \
  /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh; do
  if [[ -r "${_hook}" ]]; then
    emulate sh -c 'source "${_hook}"'
    break
  fi
done
unset _hook

# Deduplicate PATH and FPATH
typeset -gU cdpath fpath mailpath path

# WSL: the appended Windows PATH sits on a slow mount, and syntax highlighting searches it
# on every unknown word, which lags typing. Drop those entries.
[[ -n "${WSL_DISTRO_NAME:-}" ]] && path=(${path:#/mnt/[a-z]/*})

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

# SSH agent provided by pinentry-for-windows, when its socket exists
[[ -e "/run/user/${UID}/pfw/S.ssh-agent" ]] && export SSH_AUTH_SOCK="/run/user/${UID}/pfw/S.ssh-agent"

# Silence the "external compose provider" warning from `podman compose`
(( $+commands[podman-compose] )) && export PODMAN_COMPOSE_WARNING_LOGS=false

# WSL: use the remote Podman service. An environment variable (not a shell function) so that
# podman-compose and scripts, which run `podman` themselves, reach the same service.
if [[ -n "${WSL_DISTRO_NAME:-}" && -z "${CONTAINER_CONNECTION:-}" ]] && (( $+commands[podman] )); then
  _podman_conn="$(podman system connection list --format '{{if .Default}}{{.Name}}{{end}}' 2>/dev/null)"
  _podman_conn="${_podman_conn//[[:space:]]/}"
  [[ -n "${_podman_conn}" ]] && export CONTAINER_CONNECTION="${_podman_conn}"
  unset _podman_conn
fi

export CLICOLOR=1
export BLOCK_SIZE="human-readable"
