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

# Detection hints for setup; harmless to print every time. Read-only: nothing
# here connects anywhere or runs project code.
case "$key" in
  github.com/*) host="github" ;;
  bitbucket.org/*) host="bitbucket-cloud" ;;
  *github*) host="github-enterprise? (confirm)" ;;
  *bitbucket*|*/scm/*) host="bitbucket-data-center? (confirm)" ;;
  local*) host="none (local remote)" ;;
  *) host="unknown (ask)" ;;
esac
echo "detected host: $host"

default_branch="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
if [ -z "$default_branch" ]; then
  for b in refs/remotes/origin/main refs/remotes/origin/master refs/heads/main refs/heads/master; do
    if git show-ref --verify -q "$b"; then default_branch="${b##*/}"; break; fi
  done
  [ -n "$default_branch" ] && default_branch="$default_branch (guessed; origin/HEAD not set)"
fi
echo "detected default branch: ${default_branch:-unknown}"

# Ecosystems and where their tests are declared. Prints file names and the
# declared test command where a manifest states one; setup confirms with the user.
hint() { echo "detected test layer: $*"; }
found=0
at() { [ -e "$top/$1" ]; }
if at package.json; then
  t="$(sed -n 's/^[[:space:]]*"test"[[:space:]]*:[[:space:]]*"\(.*\)".*/\1/p' "$top/package.json" | head -1)"
  pm=npm; at pnpm-lock.yaml && pm=pnpm; at yarn.lock && pm=yarn; at bun.lockb && pm=bun
  hint "JavaScript/TypeScript ($pm) package.json scripts.test: ${t:-none}"; found=1
fi
if at pyproject.toml || at setup.cfg || at pytest.ini || at tox.ini || at setup.py; then
  hint "Python (pyproject.toml / setup.cfg / pytest.ini / tox.ini; pytest or unittest)"; found=1
fi
at go.mod && { hint "Go (go.mod; go test ./...)"; found=1; }
at Cargo.toml && { hint "Rust (Cargo.toml; cargo test)"; found=1; }
{ at pom.xml || at build.gradle || at build.gradle.kts; } && { hint "JVM (Maven/Gradle; mvn test / gradle test)"; found=1; }
at Gemfile && { hint "Ruby (Gemfile; rspec or rails test)"; found=1; }
at composer.json && { hint "PHP (composer.json; phpunit / pest)"; found=1; }
at mix.exs && { hint "Elixir (mix.exs; mix test)"; found=1; }
ls "$top"/*.sln "$top"/*.csproj >/dev/null 2>&1 && { hint ".NET (*.sln / *.csproj; dotnet test)"; found=1; }
at Package.swift && { hint "Swift (Package.swift; swift test)"; found=1; }
for f in Makefile justfile Taskfile.yml; do
  at "$f" && grep -qE '^[[:space:]]*(test|check)[a-zA-Z0-9_-]*[[:space:]]*:' "$top/$f" 2>/dev/null \
    && { hint "task runner $f has test/check targets"; found=1; }
done
[ "$found" -eq 0 ] && hint "none found at the top level (check subprojects and CI)"

services=""
for f in docker-compose.yml docker-compose.yaml compose.yml compose.yaml; do
  at "$f" && services="$services $f"
done
echo "detected services:${services:- none}"
ci=""
for f in .github/workflows bitbucket-pipelines.yml .gitlab-ci.yml Jenkinsfile .circleci azure-pipelines.yml; do
  at "$f" && ci="$ci $f"
done
echo "detected CI:${ci:- none} (the CI test step is the most reliable recipe)"
at .env.example && echo "detected env template: .env.example"
exit 0
