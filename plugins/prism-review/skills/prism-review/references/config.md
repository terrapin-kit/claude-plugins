# Per-repository config

One Markdown file per repository, outside the repo, at the path
`scripts/config-path.sh` prints:

```
${XDG_CONFIG_HOME:-~/.config}/prism-review/repos/<host>__<owner>__<repo>.md
```

It is keyed by the `origin` remote, so every clone and worktree of a repository
shares one file. It lives outside the repo because it describes one person's
machine (which env vars point where, which containers they run) and should never
be committed or shown in a PR.

It is plain Markdown for Claude to read, not a format a parser checks. Keep the
headings below so a later session can find and update each part; write the
content as short, direct sentences. An empty or missing section means "use the
default", and the defaults are the safe ones.

## Template

```markdown
# prism-review: <host>/<owner>/<repo>

Confirmed: YYYY-MM-DD

## Base branch
main
<!-- Default: the remote's default branch. Always diffed as origin/<base>...HEAD. -->

## Tickets
Where acceptance criteria come from, e.g. "Jira project ABC via the jira MCP
server", "GitHub issue linked in the PR body", "pasted by the user".
<!-- Default: ask for them, or use the PR description. -->

## Never touch
Anything agents must not connect to, run or change. Be specific:
- `DATABASE_URL` and `REDIS_URL` in the shell point at PRODUCTION.
- Do not run `make deploy`, `terraform`, or anything under `ops/`.
<!-- Default when empty: agents connect to no service and run no tests. -->

## Local test recipe
How to run the tests safely, exactly as a shell would:
- Start: `docker compose up -d db cache` (or `docker unpause ...`).
- Env overrides: `DATABASE_URL=postgres://localhost:5433/test ...`
- Run: `pytest -q -p no:cacheprovider`
- Shared state: fixtures drop and recreate tables, so one test process at a time.
- A baseline run against stopped containers is invalid.
<!-- Default when empty: tests are not run; the review doc says so. -->

## Stack notes for lens 2
The technologies whose behaviour reviewers should check, e.g. "ClickHouse:
ORDER BY and engine changes on existing tables, ALIAS vs MATERIALIZED";
"Postgres migrations must be online"; "Celery tasks are retried".

## Data writers
How to find code that writes to a store, for the writer table: e.g. "grep for
`insert`, `update_one`, `$set`, `upsert`, ORM `.save()`; also cron jobs in
`jobs/` and the partner sync in the `sync-service` repo".

## Related repos
Other repos that read or write the same data, with local paths if cloned.

## Review docs
Where `ticket.md` and `review.md` go, e.g. "local-docs ticket folder" or
"~/reviews/<repo>/<PR>/".
<!-- Default: the local-docs skill's ticket folder if installed, else ask. -->

## Comment style
Overrides or additions to the default comment style in `github-review.md`, or a
path to a style file to read.

## Follow-ups
e.g. "offer a Slack reply draft for the author".
```

## Updating it

- When a review finds the config wrong or missing something (a new production
  variable, a container that must be started), say so, propose the change, and
  write it only once the user agrees. Bump `Confirmed:`.
- "reconfigure prism review" reruns `setup.md` with the current file as the
  starting point.
