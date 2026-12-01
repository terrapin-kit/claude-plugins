#!/bin/bash
# Print the local-docs roots for a directory.
#   resolve.sh [dir]
#   resolve.sh --config-path     print where the config file is (or would be)
# Output:
#   context: <name> (<how it was resolved>)
#   root: <path> | <role> [missing]
#   note: <text>
# Exits 1 when nothing resolves.
set -u

conf="${LOCAL_DOCS_CONF:-${XDG_CONFIG_HOME:-$HOME/.config}/local-docs/roots.conf}"

if [ "${1:-}" = "--config-path" ]; then
  echo "$conf"
  exit 0
fi

dir="${1:-$PWD}"
dir="${dir/#\~/$HOME}"
[ "$dir" = "/" ] || dir="${dir%/}"

expand() {
  local p="${1/#\~/$HOME}"
  printf '%s' "${p%/}"
}

# print_root "<path> | <role>" [base dir for relative paths]
print_root() {
  local path role base="${2:-}"
  path="$(printf '%s' "${1%%|*}" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  path="$(expand "$path")"
  case "$path" in
    /*) ;;
    *) [ -n "$base" ] && path="$base/$path" ;;
  esac
  [ -d "$path" ] && path="$(cd "$path" && pwd)"
  role=""
  case "$1" in *"|"*) role="$(printf '%s' "${1#*|}" | sed -E 's/^[[:space:]]+//')" ;; esac
  printf 'root: %s' "$path"
  [ -n "$role" ] && printf ' | %s' "$role"
  [ -e "$path" ] || printf ' [missing]'
  printf '\n'
}

# A .local-docs file wins outright; a refs/local-docs symlink is only used when
# the config has no matching path (it can't carry roles or notes).
refs=""
d="$dir"
while [ -n "$d" ]; do
  if [ -f "$d/.local-docs" ]; then
    echo "context: project ($d/.local-docs)"
    grep -vE '^[[:space:]]*(#|$)' "$d/.local-docs" | while IFS= read -r line; do
      print_root "$line" "$d"
    done
    exit 0
  fi
  if [ -z "$refs" ] && [ -L "$d/refs/local-docs" ]; then
    refs="$d/refs/local-docs"
  fi
  [ "$d" = "/" ] && break
  d="$(dirname "$d")"
done

use_refs() {
  local target
  target="$(readlink "$refs")"
  case "$target" in
    /*) ;;
    *) target="$(dirname "$refs")/$target" ;;
  esac
  echo "context: project ($refs)"
  print_root "$target | Linked from refs/local-docs"
  exit 0
}

if [ ! -r "$conf" ]; then
  [ -n "$refs" ] && use_refs
  echo "no local-docs config at $conf and no .local-docs file at or above $dir" >&2
  echo "(see references/setup.md to create one)" >&2
  exit 1
fi

settings="$(awk '
  { sub(/#.*/, ""); gsub(/^[ \t]+|[ \t]+$/, "") }
  $0 == "" { next }
  /^\[.+\]$/ { s = substr($0, 2, length($0) - 2); next }
  s != "" && (i = index($0, "=")) {
    k = substr($0, 1, i - 1); v = substr($0, i + 1)
    gsub(/[ \t]+$/, "", k); gsub(/^[ \t]+/, "", v)
    print s "\t" k "\t" v
  }' "$conf")"

best=""
best_len=0
while IFS=$'\t' read -r name key value; do
  [ "$key" = "path" ] || continue
  p="$(expand "$value")"
  case "$dir" in
    "$p"|"$p"/*)
      if [ "${#p}" -gt "$best_len" ]; then
        best="$name"
        best_len="${#p}"
      fi
      ;;
  esac
done <<< "$settings"

how="path match"
if [ -z "$best" ]; then
  [ -n "$refs" ] && use_refs
  best="$(printf '%s\n' "$settings" | awk -F'\t' '$2 == "default" && $3 == "true" { print $1; exit }')"
  how="default"
fi
if [ -z "$best" ]; then
  echo "no context in $conf matches $dir and none is default = true" >&2
  exit 1
fi

echo "context: $best ($how)"
while IFS=$'\t' read -r name key value; do
  [ "$name" = "$best" ] || continue
  case "$key" in
    root) print_root "$value" ;;
    note) echo "note: $value" ;;
  esac
done <<< "$settings"
