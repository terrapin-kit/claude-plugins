# prism-review

A Claude Code skill for reviewing a pull request with several read-only agents at
once, each reading it from a different angle, followed by the part that makes it
useful: Claude checks every claim itself before keeping it, runs the tests against
local services, writes one review doc, and drafts a **pending** GitHub review that
you edit and submit. It never submits, approves or requests changes for you.

Use it on a teammate's PR, or on your own before asking for review, where a cold
read catches what you read your own intent into.

## The angles

| # | Lens | Reads with |
|---|---|---|
| 1 | Acceptance criteria, artifact by artifact | the ticket |
| 2 | Domain semantics and migration for your stack | the ticket, stack notes |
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
| "prism deep" | 8 (1-8) | money, state, concurrency, big PRs |

It also handles re-reviews after the author pushes fixes ("prism re-review PR #123").

## First run in a repository

The first review in a repository starts with a short setup. Claude detects what it
can (default branch, test runner, compose services, which connection-string
variables are set in your shell, by name only) and asks about what it can't:

- **What agents must never touch**, e.g. "`DATABASE_URL` in my shell points at
  production".
- **How to run the tests against local services only**, with env overrides.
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
- `git`, and the GitHub CLI (`gh`), signed in, for the pending review.
- `bash`. Tested on macOS and Linux.
- Optional: the [local-docs](../local-docs) plugin, used for review notes when the
  config doesn't say otherwise.

## Cost

Each lens is a full agent reading the PR, so a default round costs roughly seven
reviews' worth of tokens. Use lite or delta for small changes and follow-up rounds.

## License

MIT
