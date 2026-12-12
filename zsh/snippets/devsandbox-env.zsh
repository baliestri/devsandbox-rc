#!/usr/bin/env zsh
# Safely load POSIX /etc/profile.d hooks from devsandbox under sh emulation.

() {
  emulate -L sh
  local hook
  for hook in /etc/profile.d/devsandbox.sh /etc/profile.d/devsandbox-podman.sh; do
    [[ -r "${hook}" ]] && . "${hook}"
  done
}
