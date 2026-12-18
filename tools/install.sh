#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"

# Everything the Zsh config expects that Fedora ships in its own repositories.
PACKAGES=(zsh git curl fzf ripgrep fd-find bat eza zoxide jq yq)

if ! command -v dnf >/dev/null 2>&1; then
  echo "[error] dnf not found: these dotfiles target Fedora on WSL." >&2
  exit 1
fi

install_packages() {
  local missing=()
  local pkg

  for pkg in "${PACKAGES[@]}"; do
    rpm -q "${pkg}" >/dev/null 2>&1 || missing+=("${pkg}")
  done

  if [ "${#missing[@]}" -eq 0 ]; then
    echo "[ok] dnf packages already installed"
    return 0
  fi

  echo "[install] dnf install ${missing[*]}"
  sudo dnf install -y "${missing[@]}"
}

# Starship is not packaged by Fedora, so use the official installer.
install_starship() {
  if command -v starship >/dev/null 2>&1 || [ -x "${HOME}/.local/bin/starship" ]; then
    echo "[ok] starship already installed"
    return 0
  fi

  echo "[install] starship into ${HOME}/.local/bin..."
  mkdir -p "${HOME}/.local/bin"
  curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir "${HOME}/.local/bin"
}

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

set_default_shell() {
  local user zsh_path current
  user="$(id -un)"
  zsh_path="$(command -v zsh)"
  current="$(getent passwd "${user}" | cut -d: -f7)"

  if [ "${current##*/}" = "zsh" ]; then
    echo "[ok] default shell is already zsh"
    return 0
  fi

  echo "[shell] setting ${zsh_path} as the default shell for ${user}"
  sudo usermod --shell "${zsh_path}" "${user}"
}

echo "Installing dotfiles from ${DOTFILES_DIR}..."

install_packages
install_starship

link_file "${DOTFILES_DIR}/zsh" "${XDG_CONFIG_HOME}/zsh"
link_file "${DOTFILES_DIR}/zsh/zshrc" "${HOME}/.zshrc"
link_file "${DOTFILES_DIR}/starship/starship.toml" "${XDG_CONFIG_HOME}/starship.toml"
link_file "${DOTFILES_DIR}/helix/config.toml" "${XDG_CONFIG_HOME}/helix/config.toml"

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

set_default_shell

echo "Dotfiles installation complete. Open a new terminal to start using zsh."
