#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"

link_file() {
  local src="$1"
  local dest="$2"

  mkdir -p "$(dirname "${dest}")"

  if [ -L "${dest}" ]; then
    local current
    current="$(readlink "${dest}")"
    if [ "${current}" = "${src}" ]; then
      echo "[ok] ${dest} -> ${src}"
      return 0
    fi
    rm -f "${dest}"
  elif [ -e "${dest}" ]; then
    local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    echo "[backup] ${dest} -> ${backup}"
    mv "${dest}" "${backup}"
  fi

  ln -s "${src}" "${dest}"
  echo "[link] ${dest} -> ${src}"
}

echo "Installing dotfiles from ${DOTFILES_DIR}..."

link_file "${DOTFILES_DIR}/zsh" "${XDG_CONFIG_HOME}/zsh"
link_file "${DOTFILES_DIR}/zsh/zshrc" "${HOME}/.zshrc"
link_file "${DOTFILES_DIR}/starship/starship.toml" "${XDG_CONFIG_HOME}/starship.toml"

# Bootstrap z-shell/zi ahead of first interactive shell
ZI_HOME="${HOME}/.zi"
if [ ! -f "${ZI_HOME}/bin/zi.zsh" ]; then
  echo "[install] Cloning z-shell/zi into ${ZI_HOME}/bin..."
  mkdir -p "${ZI_HOME}"
  chmod g-rwX "${ZI_HOME}"
  git clone --quiet --depth=1 --branch main https://github.com/z-shell/zi "${ZI_HOME}/bin"
else
  echo "[ok] z-shell/zi already installed at ${ZI_HOME}/bin"
fi

echo "Dotfiles installation complete."
