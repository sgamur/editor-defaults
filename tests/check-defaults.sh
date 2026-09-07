#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CHECKER="${ROOT_DIR}/bin/editor-defaults.sh"
CONFIG="${ROOT_DIR}/config/editor-defaults.toml"
EDITORCONFIG="${ROOT_DIR}/.editorconfig"

fail() {
  printf 'test failed: %s\n' "$*" >&2
  exit 1
}

assert_file() {
  [[ -f "$1" ]] || fail "missing $1"
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  [[ "$haystack" == *"$needle"* ]] || fail "expected output to contain: $needle"
}

test_files_exist() {
  assert_file "$CHECKER"
  assert_file "$CONFIG"
  assert_file "$EDITORCONFIG"
}

test_check_passes() {
  "$CHECKER" --check >/dev/null
}

test_summary_values() {
  local output
  output="$("$CHECKER" --summary)"
  assert_contains "$output" "indent_style=space"
  assert_contains "$output" "indent_size=2"
  assert_contains "$output" "nginx_indent_size=4"
}

test_help_text() {
  local output
  output="$("$CHECKER" --help)"
  assert_contains "$output" "--check"
  assert_contains "$output" "--summary"
}

test_files_exist
test_check_passes
test_summary_values
test_help_text
printf 'all editor default checks passed\n'
