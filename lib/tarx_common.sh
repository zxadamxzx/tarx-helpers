#!/usr/bin/env bash
# Shared helpers for bin/tarx. Sourced by the entry point, never run alone.

TARX_DEFAULT_ARCHIVE="tarx-out.tar.gz"
TARX_DEFAULT_ROOT="."

tarx_die() {
  printf 'tarx: %s\n' "$1" >&2
  exit "${2:-1}"
}

tarx_require_cmd() {
  command -v "$1" >/dev/null 2>&1 || tarx_die "missing required command: $1" 127
}

# Reject empty names, absolute paths and any parent-traversal segment.
tarx_safe_member() {
  local member=$1
  [ -n "$member" ] || return 1
  case "$member" in
    /*) return 1 ;;
    ..|../*|*/..|*/../*) return 1 ;;
  esac
  return 0
}

tarx_load_config() {
  local file=$1
  [ -f "$file" ] || return 0
  tarx_require_cmd python3
  local parsed
  parsed=$(python3 - "$file" <<'PY'
import sys
try:
    import tomllib
except ModuleNotFoundError:
    sys.exit(0)
with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)
for key in ("archive", "root"):
    value = data.get(key)
    if isinstance(value, str):
        print(f"{key.upper()}={value}")
PY
) || tarx_die "cannot parse config: $file"
  local line key value
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    key=${line%%=*}
    value=${line#*=}
    case "$key" in
      ARCHIVE) TARX_DEFAULT_ARCHIVE=$value ;;
      ROOT) TARX_DEFAULT_ROOT=$value ;;
    esac
  done <<< "$parsed"
}
