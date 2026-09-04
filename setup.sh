#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

resolve_script_path() {
  local path="$1"

  if command -v realpath >/dev/null 2>&1; then
    realpath "$path" 2>/dev/null && return
  fi

  if command -v readlink >/dev/null 2>&1; then
    readlink -f "$path" 2>/dev/null && return
  fi

  local dir
  dir="$(cd -P "$(dirname "$path")" && pwd)"
  printf '%s/%s\n' "$dir" "$(basename "$path")"
}

SCRIPT_PATH="$(resolve_script_path "${BASH_SOURCE[0]}")"
MODULE_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd -P)"
ROOT_DIR="$(cd "$MODULE_DIR/.." && pwd -P)"
CONFIG_SOURCE="$MODULE_DIR/config.ini"
CONFIG_DEST="${LY_CONFIG_DEST:-/etc/ly/config.ini}"
STARTUP_SOURCE="$MODULE_DIR/startup.sh"
STARTUP_DEST="${LY_STARTUP_DEST:-/etc/ly/startup.sh}"
PAM_SOURCE="$MODULE_DIR/pam.conf"
PAM_DEST="${LY_PAM_DEST:-/etc/pam.d/ly}"
PAM_BACKUP="${PAM_DEST}.dotfiles-original"

source "$ROOT_DIR/setup/lib.sh"

if [ "${1:-}" = "disable" ] &&
  ! is_link_to "$CONFIG_SOURCE" "$CONFIG_DEST" &&
  ! is_link_to "$STARTUP_SOURCE" "$STARTUP_DEST" &&
  ! is_link_to "$PAM_SOURCE" "$PAM_DEST" &&
  [ ! -e "$PAM_BACKUP" ] &&
  [ ! -L "$PAM_BACKUP" ]; then
  exit 0
fi

ensure_privileges() {
  if [ "$EUID" -eq 0 ] ||
    { [ -n "${LY_CONFIG_DEST:-}" ] &&
      [ -n "${LY_STARTUP_DEST:-}" ] &&
      [ -n "${LY_PAM_DEST:-}" ]; }; then
    return 0
  fi

  if ! command -v sudo >/dev/null 2>&1; then
    error "Root access is required to manage the Ly configuration, but sudo is unavailable."
    exit 1
  fi

  info "Root access is required to manage the Ly configuration."
  sudo -v
  exec sudo -n bash "$SCRIPT_PATH" "$@"
}

ensure_privileges "$@"

install_pam_config() {
  if is_link_to "$PAM_SOURCE" "$PAM_DEST"; then
    return 0
  fi

  if [ -e "$PAM_BACKUP" ] || [ -L "$PAM_BACKUP" ]; then
    if [ -e "$PAM_DEST" ] || [ -L "$PAM_DEST" ]; then
      error "Cannot install $PAM_DEST: $PAM_BACKUP already exists"
      return 1
    fi
  elif [ -e "$PAM_DEST" ] || [ -L "$PAM_DEST" ]; then
    mv "$PAM_DEST" "$PAM_BACKUP"
    info "Backup → $PAM_BACKUP"
  fi

  link_path "$PAM_SOURCE" "$PAM_DEST"
}

uninstall_pam_config() {
  if is_link_to "$PAM_SOURCE" "$PAM_DEST"; then
    unlink_path "$PAM_SOURCE" "$PAM_DEST"
  elif [ -e "$PAM_DEST" ] || [ -L "$PAM_DEST" ]; then
    return 0
  fi

  if [ -e "$PAM_BACKUP" ] || [ -L "$PAM_BACKUP" ]; then
    mv "$PAM_BACKUP" "$PAM_DEST"
    success "Restored → $PAM_DEST"
  fi
}

enable() {
  install_pam_config
  link_path "$CONFIG_SOURCE" "$CONFIG_DEST"
  link_path "$STARTUP_SOURCE" "$STARTUP_DEST"
}

disable() {
  unlink_path "$CONFIG_SOURCE" "$CONFIG_DEST"
  unlink_path "$STARTUP_SOURCE" "$STARTUP_DEST"
  uninstall_pam_config
}

case "${1:-}" in
  enable)
    enable
    ;;
  disable)
    disable
    ;;
  *)
    error "Usage: bash $MODULE_DIR/setup.sh <enable|disable>"
    exit 1
    ;;
esac
