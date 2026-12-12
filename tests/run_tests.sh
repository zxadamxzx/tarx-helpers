#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/tarx_common.sh
. "$ROOT/lib/tarx_common.sh"

fails=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }

test_safe_member_accepts_relative() {
  if tarx_safe_member "src/app.py"; then
    pass "accepts relative path"
  else
    fail "accepts relative path"
  fi
}

test_safe_member_rejects_absolute() {
  if tarx_safe_member "/etc/passwd"; then
    fail "rejects absolute path"
  else
    pass "rejects absolute path"
  fi
}

test_safe_member_rejects_parent() {
  if tarx_safe_member "../escape.txt"; then
    fail "rejects parent path"
  else
    pass "rejects parent path"
  fi
}

test_safe_member_rejects_nested_parent() {
  if tarx_safe_member "src/../../escape.txt"; then
    fail "rejects nested parent segment"
  else
    pass "rejects nested parent segment"
  fi
}

test_roundtrip() {
  local work
  work=$(mktemp -d)
  mkdir -p "$work/src/sub"
  printf 'hello\n' > "$work/src/sub/note.txt"
  "$ROOT/bin/tarx" create "$work/out.tar.gz" "$work/src" >/dev/null
  "$ROOT/bin/tarx" extract "$work/out.tar.gz" "$work/restore" >/dev/null
  if diff -r "$work/src" "$work/restore" >/dev/null; then
    pass "roundtrip create and extract"
  else
    fail "roundtrip create and extract"
  fi
  rm -rf "$work"
}

test_check_clean_archive() {
  local work
  work=$(mktemp -d)
  mkdir -p "$work/src"
  printf 'x\n' > "$work/src/a.txt"
  "$ROOT/bin/tarx" create "$work/out.tar.gz" "$work/src" >/dev/null
  if "$ROOT/bin/tarx" check "$work/out.tar.gz" >/dev/null; then
    pass "check reports clean archive"
  else
    fail "check reports clean archive"
  fi
  rm -rf "$work"
}

test_check_empty_archive() {
  local work
  work=$(mktemp -d)
  mkdir -p "$work/src"
  "$ROOT/bin/tarx" create "$work/empty.tar.gz" "$work/src" >/dev/null
  if "$ROOT/bin/tarx" check "$work/empty.tar.gz" >/dev/null; then
    pass "check accepts empty archive"
  else
    fail "check accepts empty archive"
  fi
  rm -rf "$work"
}

test_safe_member_accepts_relative
test_safe_member_rejects_absolute
test_safe_member_rejects_parent
test_safe_member_rejects_nested_parent
test_roundtrip
test_check_clean_archive
test_check_empty_archive

if [ "$fails" -ne 0 ]; then
  printf '%d failing\n' "$fails"
  exit 1
fi
printf 'all tests passed\n'
