#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="${ROOT_DIR}/config/editor-defaults.toml"
EDITORCONFIG_FILE="${ROOT_DIR}/.editorconfig"

usage() {
  cat <<'USAGE'
Usage: editor-defaults.sh [--check|--summary|--help]

  --check    validate TOML and .editorconfig defaults
  --summary  print the resolved defaults
  --help     show this message
USAGE
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

require_file() {
  [[ -f "$1" ]] || die "missing file: $1"
}

section_value() {
  local file="$1"
  local section="$2"
  local key="$3"

  awk -v target="$section" -v key="$key" '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*\[/ {
      name = $0
      sub(/^[[:space:]]*\[/, "", name)
      sub(/[[:space:]]*\][[:space:]]*$/, "", name)
      in_section = (name == target)
      next
    }
    in_section && $0 ~ "^[[:space:]]*" key "[[:space:]]*=" {
      value = $0
      sub(/^[^=]*=/, "", value)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$file"
}

check_editorconfig() {
  require_file "$EDITORCONFIG_FILE"
  if ! grep -Eq '^root[[:space:]]*=[[:space:]]*true$' "$EDITORCONFIG_FILE"; then
    die "editorconfig root is not true"
  fi
  if ! grep -Eq '^indent_style[[:space:]]*=[[:space:]]*space$' "$EDITORCONFIG_FILE"; then
    die "editorconfig default indent_style is not space"
  fi
  if ! grep -Eq '^indent_size[[:space:]]*=[[:space:]]*2$' "$EDITORCONFIG_FILE"; then
    die "editorconfig default indent_size is not 2"
  fi
}

check_config() {
  require_file "$CONFIG_FILE"
  if [[ "$(section_value "$CONFIG_FILE" defaults indent_style)" != "space" ]]; then
    die "default indent_style must be space"
  fi
  if [[ "$(section_value "$CONFIG_FILE" defaults indent_size)" != "2" ]]; then
    die "default indent_size must be 2"
  fi
  if [[ "$(section_value "$CONFIG_FILE" defaults end_of_line)" != "lf" ]]; then
    die "default end_of_line must be lf"
  fi
  if [[ "$(section_value "$CONFIG_FILE" languages.nginx indent_size)" != "4" ]]; then
    die "nginx indent_size must be 4"
  fi
}

check_defaults() {
  check_editorconfig
  check_config
}

print_summary() {
  require_file "$CONFIG_FILE"
  printf 'indent_style=%s\n' "$(section_value "$CONFIG_FILE" defaults indent_style)"
  printf 'indent_size=%s\n' "$(section_value "$CONFIG_FILE" defaults indent_size)"
  printf 'end_of_line=%s\n' "$(section_value "$CONFIG_FILE" defaults end_of_line)"
  printf 'nginx_indent_size=%s\n' "$(section_value "$CONFIG_FILE" languages.nginx indent_size)"
}

main() {
  case "${1:-}" in
    --check)
      check_defaults
      ;;
    --summary)
      print_summary
      ;;
    --help|-h)
      usage
      ;;
    "")
      usage
      exit 1
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
}

main "$@"
