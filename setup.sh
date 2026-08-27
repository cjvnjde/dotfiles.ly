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

source "$ROOT_DIR/setup/lib.sh"

if [ "${1:-}" = "disable" ] &&
  ! is_link_to "$CONFIG_SOURCE" "$CONFIG_DEST" &&
  ! is_link_to "$STARTUP_SOURCE" "$STARTUP_DEST"; then
  exit 0
fi

ensure_privileges() {
  if [ "$EUID" -eq 0 ] ||
    { [ -n "${LY_CONFIG_DEST:-}" ] && [ -n "${LY_STARTUP_DEST:-}" ]; }; then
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

enable() {
  link_path "$CONFIG_SOURCE" "$CONFIG_DEST"
  link_path "$STARTUP_SOURCE" "$STARTUP_DEST"
}

disable() {
  unlink_path "$CONFIG_SOURCE" "$CONFIG_DEST"
  unlink_path "$STARTUP_SOURCE" "$STARTUP_DEST"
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
