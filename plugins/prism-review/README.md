# prism-review

A Claude Code skill for reviewing a GitHub or Bitbucket pull request with several
read-only agents at once, each reading it from a different angle, followed by the
part that makes it useful: Claude checks every claim itself before keeping it, runs
the project's tests against local services (whatever the language), writes one
review doc, and drafts review comments that only you can see until you submit them.
It never publishes, approves or requests changes for you.

Use it on a teammate's PR, or on your own before asking for review, where a cold
read catches what you read your own intent into.

## The angles

| # | Lens | Reads with |
|---|---|---|
| 1 | Acceptance criteria, artifact by artifact | the ticket |
| 2 | Domain semantics, data handling and migration for your stack | the ticket, stack notes, sensitive data |
| 3 | Scope, unrelated changes, re-implemented siblings | the ticket |
| 4 | Identity, idempotency, correctness at call sites | the ticket |
| 5 | Tests, specs, docs, process | the ticket |
| 6 | Cold boundary read: concrete inputs that give wrong output | the diff only |
| 7 | Generalist senior review, no checklist | the code only |
| 8 | Second generalist that may prove concerns with failing tests | the code, a scratch worktree |

## Tiers

| Say | Agents | When |
|---|---|---|
| "prism delta" / "prism last dash" | 2 (6, 7) | after fixes, on only the new diff; the usual last pass |
| "prism lite" | 5 (1, 2, 4, 6, 7) | smaller PRs, saving credits |
| "prism review" | 7 (1-7) | default |
| "prism deep" | 8 (1-8) | money, sensitive data, state, concurrency, big PRs |

It also handles re-reviews after the author pushes fixes ("prism re-review PR #123").

## Sensitive data

What counts depends on the domain, so it's part of each repository's config: PHI
in a health system, PII almost anywhere, payment data, credentials. When the diff
touches a declared kind, every agent is told, lens 2 checks exposure (logs, errors,
analytics, caches, exports, third parties), access, storage and retention, lens 5
checks fixtures for real-looking data, and lens 4 checks identifiers built from
personal data. Exposure is ranked at least major. Real values are never quoted in
findings or comments. If nothing is declared but the diff plainly handles such data,
Claude treats it as relevant and offers to add it to the config.

## Hosts

| Host | Drafts | Notes |
|---|---|---|
| GitHub (and Enterprise) | a pending review, via `gh` | |
| Bitbucket Cloud | pending comments, via the REST API | checked on first use by reading one back; you submit in the web UI |
| Bitbucket Data Center, others | a `review-comments.md` to paste | unless you record a draft method that works on your version |

## Tests, in any language

Setup finds the test layer for each ecosystem in the repo (JavaScript/TypeScript,
Python, Go, Rust, JVM, Ruby, PHP, Elixir, .NET, Swift, and Makefile/justfile
targets), including monorepo subprojects and the separate unit, integration and
end-to-end layers, and reads the CI test step as the most reliable recipe. You
confirm the recipe once; reviews then run the layers the diff touches, for the
pull request and a baseline, and compare.

## First run in a repository

The first review in a repository starts with a short setup. Claude detects what it
can (host, default branch, test layers, compose services, CI, which
connection-string variables are set in your shell, by name only, and hints of
sensitive data in the schema) and asks about what it can't:

- **What agents must never touch**, e.g. "`DATABASE_URL` in my shell points at
  production".
- **How to run the tests against local services only**, per layer, with env
  overrides.
- **What sensitive data the system holds** (PHI, PII, payment data...), and the
  rules that apply. "None" is a fine answer.
- For Bitbucket, which env var or command supplies the API credential (the
  credential itself is never written down).
- Where tickets come from and where review notes go.

The answers are saved **outside the repo**, one file per repository, keyed by the
`origin` remote so every clone and worktree shares it:

```
~/.config/prism-review/repos/<host>__<owner>__<repo>.md
```

(`$XDG_CONFIG_HOME` is respected.) It's plain Markdown; edit it by hand or say
"reconfigure prism review". Format:
[`skills/prism-review/references/config.md`](skills/prism-review/references/config.md).

Until a repository is configured, or for any section left empty, the defaults are
the safe ones: agents connect to nothing and run nothing, and Claude doesn't run
tests either; the review doc says so.

## Install

```
/plugin marketplace add terrapin-kit/claude-plugins
/plugin install prism-review@terrapin-kit
```

## Requirements

- Claude Code with subagents (the Agent tool).
- `git`.
- To post drafts: the GitHub CLI (`gh`), signed in, for GitHub; a Bitbucket API
  token (from an env var or command you name) for Bitbucket Cloud. Without them you
  get the comments as a file.
- `bash`. Tested on macOS and Linux.
- Optional: the [local-docs](../local-docs) plugin, used for review notes when the
  config doesn't say otherwise.

## Cost

Each lens is a full agent reading the PR, so a default round costs roughly seven
reviews' worth of tokens. Use lite or delta for small changes and follow-up rounds.

## License

MIT
