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
SOURCE="$MODULE_DIR/config.ini"
DEST="${LY_CONFIG_DEST:-/etc/ly/config.ini}"

source "$ROOT_DIR/setup/lib.sh"

if [ "${1:-}" = "disable" ] && ! is_link_to "$SOURCE" "$DEST"; then
  exit 0
fi

ensure_privileges() {
  if [ "$EUID" -eq 0 ] || [ -n "${LY_CONFIG_DEST:-}" ]; then
    return 0
  fi

  if ! command -v sudo >/dev/null 2>&1; then
    error "Root access is required to manage $DEST, but sudo is unavailable."
    exit 1
  fi

  info "Root access is required to manage $DEST."
  exec sudo bash "$SCRIPT_PATH" "$@"
}

ensure_privileges "$@"

case "${1:-}" in
  enable)
    link_path "$SOURCE" "$DEST"
    ;;
  disable)
    unlink_path "$SOURCE" "$DEST"
    ;;
  *)
    error "Usage: bash $MODULE_DIR/setup.sh <enable|disable>"
    exit 1
    ;;
esac
