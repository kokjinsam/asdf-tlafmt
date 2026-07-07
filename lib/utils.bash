#!/usr/bin/env bash

set -euo pipefail

# shellcheck disable=SC2034
TLAFMT_REPOSITORY_URL="https://github.com/domodwyer/tlafmt.git"
# shellcheck disable=SC2034
TLAFMT_RELEASE_BASE_URL="https://github.com/domodwyer/tlafmt/releases/download"

fail() {
  printf "error: %s\n" "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "missing required command: $1"
}

sort_semver() {
  awk -F. '
    /^[0-9]+[.][0-9]+[.][0-9]+$/ {
      printf "%08d.%08d.%08d %s\n", $1, $2, $3, $0
    }
  ' | sort | awk '{print $2}'
}

download_file() {
  local url="$1"
  local destination="$2"
  local tmp

  mkdir -p "$(dirname -- "$destination")"
  tmp="$(mktemp "$destination.tmp.XXXXXX")"

  if ! curl -fsSL --retry 3 --retry-delay 1 -o "$tmp" "$url"; then
    rm -f "$tmp"
    return 1
  fi

  [[ -s "$tmp" ]] || {
    rm -f "$tmp"
    return 1
  }

  mv "$tmp" "$destination"
}

tlafmt_target() {
  case "$(uname -s):$(uname -m)" in
  Darwin:arm64 | Darwin:aarch64)
    printf "aarch64-apple-darwin"
    ;;
  Linux:x86_64 | Linux:amd64)
    printf "x86_64-unknown-linux-musl"
    ;;
  MINGW*:x86_64 | MSYS*:x86_64 | CYGWIN*:x86_64 | MINGW*:amd64 | MSYS*:amd64 | CYGWIN*:amd64)
    printf "x86_64-pc-windows-gnu.exe"
    ;;
  *)
    fail "unsupported platform: $(uname -s) $(uname -m)"
    ;;
  esac
}

tlafmt_asset_name() {
  local version="$1"
  local target

  target="$(tlafmt_target)"

  case "$target" in
  aarch64-apple-darwin)
    printf "tlafmt_v%s_%s.zip" "$version" "$target"
    ;;
  *)
    printf "tlafmt_v%s_%s.tar.gz" "$version" "$target"
    ;;
  esac
}

sha256() {
  local file="$1"

  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print $1}'
  else
    fail "missing required command: sha256sum or shasum"
  fi
}

verify_checksum() {
  local checksums_file="$1"
  local asset_file="$2"
  local asset_name
  local expected
  local actual

  asset_name="$(basename -- "$asset_file")"
  expected="$(
    awk -v name="$asset_name" '{
      path = $2
      sub(/^.*\//, "", path)
      if (path == name) {
        print $1
      }
    }' "$checksums_file"
  )"
  [[ -n "$expected" ]] || fail "checksum for $asset_name not found"

  actual="$(sha256 "$asset_file")"
  [[ "$actual" == "$expected" ]] || fail "checksum mismatch for $asset_name"
}
