#!/usr/bin/env zsh
# Configure gpg-agent as SSH agent (disabled by default in 30-zi.zsh).
# Container-safe: preserves forwarded SSH_AUTH_SOCK unless DOTFILES_FORCE_GPG_SSH=1.

(( $+commands[gpgconf] && $+commands[gpg-connect-agent] )) || return 0

if [[ -n "${SSH_AUTH_SOCK:-}" && ( -n "${REMOTE_CONTAINERS:-}" || -n "${CODESPACES:-}" || -f "/.dockerenv" || -f "/run/.containerenv" ) ]]; then
  [[ "${DOTFILES_FORCE_GPG_SSH:-0}" == "1" ]] || return 0
fi

unset SSH_AGENT_PID

if [[ "${gnupg_SSH_AUTH_SOCK_by:-0}" -ne $$ ]]; then
  export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
fi

if [[ -t 0 ]]; then
  export GPG_TTY="$(tty)"
  gpg-connect-agent --quiet updatestartuptty /bye >/dev/null 2>&1 || true
fi
