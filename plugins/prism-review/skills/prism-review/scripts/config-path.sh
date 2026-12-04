#!/usr/bin/env bash
# Print where this repository's prism-review config lives, and whether it
# exists, plus what can be detected about the repo for first-run setup.
#
#   config-path.sh [dir]     default: $PWD
#
# The config is keyed by the origin remote (host/owner/repo), so every clone and
# worktree of one repository shares it. Without a remote it falls back to the
# main worktree's path. Config files live outside the repo, under
# ${XDG_CONFIG_HOME:-~/.config}/prism-review/repos/.
set -u

dir="${1:-$PWD}"
cd "$dir" 2>/dev/null || { echo "error: no such directory: $dir" >&2; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "error: not a git repository: $dir" >&2; exit 2; }

base="${XDG_CONFIG_HOME:-$HOME/.config}/prism-review/repos"

top="$(git rev-parse --show-toplevel)"
remote="$(git remote get-url origin 2>/dev/null || true)"
# A remote that is a local path (no scheme, no host:path) is keyed by its
# absolute path, so a relative URL gives the same key from every worktree.
case "$remote" in
  ""|*://*) ;;
  /*|.*) remote="$(cd "$top" && cd "$remote" 2>/dev/null && pwd || printf '%s' "$remote")" ;;
esac
if [ -n "$remote" ] && [ "${remote#/}" != "$remote" ]; then
  key="local${remote%.git}"
  source="path"
elif [ -n "$remote" ]; then
  # git@host:owner/repo.git, ssh://git@host/owner/repo, https://host/owner/repo.git
  key="$(printf '%s' "$remote" \
    | sed -E 's#^[a-z+]+://##; s#^[^@/]+@##; s#:([^/0-9])#/\1#; s#\.git/?$##; s#/+$##')"
  source="remote"
else
  common="$(cd "$(git rev-parse --git-common-dir)" && pwd)"
  key="local${common%/.git}"
  source="path"
fi
slug="$(printf '%s' "$key" | tr '[:upper:]' '[:lower:]' | sed -E 's#[^a-z0-9._-]+#__#g; s#^_+##')"
file="$base/$slug.md"

echo "key: $key ($source)"
echo "config: $file"
if [ -f "$file" ]; then echo "exists: yes"; else echo "exists: no"; fi

# Detection hints for setup; harmless to print every time.
default_branch="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
if [ -z "$default_branch" ]; then
  for b in refs/remotes/origin/main refs/remotes/origin/master refs/heads/main refs/heads/master; do
    if git show-ref --verify -q "$b"; then default_branch="${b##*/}"; break; fi
  done
  [ -n "$default_branch" ] && default_branch="$default_branch (guessed; origin/HEAD not set)"
fi
echo "detected default branch: ${default_branch:-unknown}"
markers=""
for f in pyproject.toml setup.cfg pytest.ini tox.ini package.json go.mod Cargo.toml \
         Gemfile pom.xml build.gradle Makefile docker-compose.yml docker-compose.yaml \
         compose.yml compose.yaml .env.example .github/workflows; do
  [ -e "$top/$f" ] && markers="$markers $f"
done
echo "detected markers:${markers:- none}"
