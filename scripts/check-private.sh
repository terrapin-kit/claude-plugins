#!/bin/bash
# Fail if anything that identifies the maintainer appears in the repo.
#
#   scripts/check-private.sh            check tracked files and all commit metadata
#   scripts/check-private.sh <rev-range> check tracked files and commits in range
#
# Patterns come from a file outside the repo, so the list itself is never
# published: $TERRAPIN_PRIVATE_PATTERNS, default
# ${XDG_CONFIG_HOME:-~/.config}/terrapin-kit/private-patterns (one extended
# regex per line, case-insensitive, # comments). Without that file the check
# refuses to pass, so a missing list can't silently allow a push.
set -u

patterns="${TERRAPIN_PRIVATE_PATTERNS:-${XDG_CONFIG_HOME:-$HOME/.config}/terrapin-kit/private-patterns}"
if [ ! -r "$patterns" ]; then
  echo "check-private: no pattern list at $patterns; refusing to pass" >&2
  exit 1
fi

regex="$(grep -vE '^[[:space:]]*(#|$)' "$patterns" | paste -sd'|' -)"
[ -n "$regex" ] || { echo "check-private: pattern list is empty" >&2; exit 1; }

root="$(git rev-parse --show-toplevel)" || exit 1
cd "$root" || exit 1
status=0

# File contents and names (tracked or staged).
if git ls-files -z | xargs -0 grep -I -n -i -E "$regex" -- 2>/dev/null; then
  status=1
fi
if git ls-files | grep -i -E "$regex"; then
  echo "(file names above)"
  status=1
fi

# Commit author, committer and message.
range="${1:-}"
if git rev-parse --verify -q HEAD >/dev/null; then
  if [ -n "$range" ]; then
    log="$(git log --format='%H %an <%ae> | %cn <%ce> | %B' "$range")"
  else
    log="$(git log --format='%H %an <%ae> | %cn <%ce> | %B')"
  fi
  if printf '%s\n' "$log" | grep -i -E "$regex"; then
    echo "(commit metadata above)"
    status=1
  fi
fi

# The identity that the next commit would use.
ident="$(git var GIT_AUTHOR_IDENT 2>/dev/null) $(git var GIT_COMMITTER_IDENT 2>/dev/null)"
if printf '%s\n' "$ident" | grep -q -i -E "$regex"; then
  echo "check-private: this repo's commit identity matches a private pattern:" >&2
  echo "  $ident" >&2
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "check-private: clean"
fi
exit "$status"
