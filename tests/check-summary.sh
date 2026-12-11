#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="$("${ROOT_DIR}/bin/editor-defaults.sh" --summary)"

case "$OUTPUT" in
  *"indent_style=space"*) ;;
  *) printf 'missing default indent style\n' >&2; exit 1 ;;
esac

case "$OUTPUT" in
  *"nginx_indent_size=4"*) ;;
  *) printf 'missing nginx indent size\n' >&2; exit 1 ;;
esac

printf 'summary output checks passed\n'
