# Per-repository config

One Markdown file per repository, outside the repo, at the path
`scripts/config-path.sh` prints:

```
${XDG_CONFIG_HOME:-~/.config}/prism-review/repos/<host>__<owner>__<repo>.md
```

It is keyed by the `origin` remote, so every clone and worktree of a repository
shares one file. It lives outside the repo because it describes one person's
machine (which env vars point where, which containers they run, which credential
to use) and should never be committed or shown in a pull request.

It is plain Markdown for Claude to read, not a format a parser checks. Keep the
headings below so a later session can find and update each part; write the
content as short, direct sentences. An empty or missing section means "use the
default", and the defaults are the safe ones.

Never write a secret into this file: no tokens, passwords or connection-string
values. Name the env var or the command that supplies them instead.

## Template

```markdown
# prism-review: <host>/<owner>/<repo>

Confirmed: YYYY-MM-DD

## Host
github | bitbucket-cloud | bitbucket-data-center | other
How to reach the API, without the secret itself, e.g. "gh CLI, signed in" or
"Bitbucket API token in $BITBUCKET_TOKEN, user in $BITBUCKET_USER" or "token from
`security find-generic-password -s bitbucket -w`".
Draft comments verified: yes/no (see posting-review.md).
<!-- Default: detected from the remote; with no verified draft support, comments
     are written to a local file for the user to post. -->

## Base branch
main
<!-- Default: the remote's default branch. Always diffed as origin/<base>...HEAD. -->

## Tickets
Where acceptance criteria come from, e.g. "Jira project ABC via the jira MCP
server", "GitHub issue linked in the PR body", "pasted by the user".
<!-- Default: ask for them, or use the pull request description. -->

## Sensitive data
Which kinds of sensitive data this system handles, and the rules that apply:
- PHI (patient records, diagnoses); HIPAA applies; minimum necessary access.
- PII: customer names, emails, phone numbers, addresses, dates of birth.
- Payment data: card handling goes through the processor; no PANs stored.
- Credentials and secrets: API keys in the vault, never in config files.
Where it lives (tables, fields, services) if known, and anything that must never
appear in logs, errors, analytics, caches, exports or test fixtures.
<!-- Default when empty: none declared. Reviewers still flag obvious exposure,
     but don't apply domain rules. -->

## Never touch
Anything agents must not connect to, run or change. Be specific:
- `DATABASE_URL` and `REDIS_URL` in the shell point at PRODUCTION.
- Do not run `make deploy`, `terraform`, or anything under `ops/`.
<!-- Default when empty: agents connect to no service and run no tests. -->

## Local test recipe
How to run the tests safely, exactly as a shell would. Can have one block per
layer (unit, integration, end to end) or per subproject:
- Start: `docker compose up -d db cache` (or `docker unpause ...`).
- Env overrides: `DATABASE_URL=postgres://localhost:5433/test ...`
- Run: `npm test` / `go test ./...` / `pytest -q` / `mvn -q test` / `bundle exec rspec`
- One test: how to run a single file or test, for reproductions.
- Shared state: e.g. "fixtures drop and recreate tables, so one run at a time".
- A baseline run against stopped services is invalid.
<!-- Default when empty: tests are not run; the review doc says so. -->

## Stack notes for lens 2
The technologies whose behaviour reviewers should check, e.g. "ClickHouse:
ORDER BY and engine changes on existing tables"; "Postgres migrations must be
online"; "Sidekiq jobs are retried"; "React Server Components: no secrets in
client bundles".

## Data writers
How to find code that writes to a store, for the writer table: e.g. "grep for
`insert`, `update`, `upsert`, ORM `.save()`; also cron jobs in `jobs/` and the
partner sync in the `sync-service` repo".

## Related repos
Other repos that read or write the same data, with local paths if cloned.

## Review docs
Where `ticket.md` and `review.md` go, e.g. "local-docs ticket folder" or
"~/reviews/<repo>/<PR>/".
<!-- Default: the local-docs skill's ticket folder if installed, else ask. -->

## Comment style
Overrides or additions to the default comment style in `posting-review.md`, or a
path to a style file to read.

## Follow-ups
e.g. "offer a Slack reply draft for the author".
```

## Updating it

- When a review finds the config wrong or missing something (a new production
  variable, a container that must be started, a new kind of sensitive data), say
  so, propose the change, and write it only once the user agrees. Bump
  `Confirmed:`.
- "reconfigure prism review" reruns `setup.md` with the current file as the
  starting point.
