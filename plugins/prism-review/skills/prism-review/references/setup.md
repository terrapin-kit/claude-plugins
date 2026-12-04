# First-run setup (once per repository)

Use this when `config-path.sh` says `exists: no`, or when the user asks to
reconfigure. The aim is a correct config in a few minutes: detect what the repo
already shows, ask only about what it can't, and never guess about safety.

## 1. Say what's happening

One or two sentences: this is the first prism review in this repository, so
you'll ask a few questions about running it safely here, and save the answers
outside the repo so later reviews (in any worktree) skip this step.

If the user wants to start reviewing now, run the review with the **safe
defaults** (no services, no tests, base = detected default branch) and offer setup
again at the end. Don't block the review on setup.

## 2. Detect, read-only

Use `config-path.sh` output (default branch, marker files), then look a little
further. Keep it bounded and don't run anything that connects anywhere:

- **Test runner and services:** `pytest.ini`/`pyproject.toml` `[tool.pytest]`,
  `package.json` `scripts.test`, `Makefile` test targets, compose files and their
  service names, CI workflow steps (`.github/workflows/*.yml`), which show the env
  the tests expect.
- **Risky env vars:** names in `.env.example`, settings modules and CI env blocks
  that look like connection strings (`*_URI`, `*_URL`, `*_DSN`, `*_HOST`,
  `*_TOKEN`). Then check which of those are set in the current shell, by **name
  only**: `env | cut -d= -f1 | grep -E '...'`. Never print their values, and never
  write a value into the config.
- **Stack:** databases, queues and frameworks named in dependencies and compose.
- **Tickets:** a ticket key in recent branch names or commit subjects
  (`ABC-123`), a tracker MCP server among the available tools.
- **Docs:** whether the `local-docs` skill is available.

## 3. Ask about the gaps

Show what you detected as a short list, then ask, in one AskUserQuestion call
where possible (pre-fill options with what you found):

1. **Never touch:** "These variables are set in your shell: X, Y. Do any point at
   production or shared systems? Anything else agents must never run or touch?"
   This is the one question never to skip or answer for the user.
2. **Tests:** "Is this the right way to run the tests against local services
   only?" Show the recipe you assembled, including env overrides that replace
   every risky variable from question 1. Ask whether tests share state (run one
   process at a time).
3. **Tickets:** where acceptance criteria come from.
4. **Review docs:** where review notes go.

Stack notes, data writers, related repos, comment style and follow-ups are
optional: fill in what you detected, mark it as detected, and mention the user can
add to it later. Don't turn setup into an interview.

## 4. Write and confirm

Write the file at the path `config-path.sh` printed, using the template in
`config.md`, with `Confirmed:` set to today. Create the directory if needed. Show
the user the file's path and the "Never touch" and "Local test recipe" sections
verbatim, since those are the ones that protect them. Then continue with the
review they asked for.

## Safe defaults (no config, or an empty section)

- Agents: read-only, connect to no service, run no tests.
- You: run no tests; the review doc says tests weren't run and why.
- Lens 8 (deep tier): reasons only, no reproduction tests, until there is a
  local test recipe.
- Base branch: the detected remote default branch.
