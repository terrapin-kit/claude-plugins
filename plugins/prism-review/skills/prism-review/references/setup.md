# First-run setup (once per repository)

Use this when `config-path.sh` says `exists: no`, or when the user asks to
reconfigure. The aim is a correct config in a few minutes: detect what the repo
already shows, ask only about what it can't, and never guess about safety.

## 1. Say what's happening

One or two sentences: this is the first prism review in this repository, so
you'll ask a few questions about running it safely here, and save the answers
outside the repo so later reviews (in any worktree) skip this step.

If the user wants to start reviewing now, run the review with the **safe
defaults** (end of this file) and offer setup again at the end. Don't block the
review on setup.

## 2. Detect, read-only

Start from `config-path.sh` output (host, default branch, test layer, services,
CI), then look a little further. Keep it bounded, and don't run anything that
connects anywhere or executes project code (no test runs, no installs).

- **Host:** confirm what the remote suggests. A self-hosted remote may be GitHub
  Enterprise or Bitbucket Data Center; Bitbucket Data Center URLs often contain
  `/scm/`. For GitHub, check `gh auth status`. For Bitbucket, look for a
  credential the user already has (env var names like `BITBUCKET_*` or
  `ATLASSIAN_*`, by **name only**); don't create or request one in setup.
- **Test layer, for whatever languages the repo uses.** The script lists the
  ecosystems at the top level; also check subprojects in a monorepo (workspaces,
  `apps/*`, `services/*`, Go modules, Gradle subprojects). For each, find:
  - the framework and the declared command: `package.json` `scripts.test` (Jest,
    Vitest, Mocha, Playwright, Cypress), `pyproject.toml` / `pytest.ini` /
    `tox.ini` (pytest, unittest), `go test`, `cargo test`, Maven/Gradle (JUnit,
    Kotest), RSpec / Minitest, PHPUnit / Pest, `mix test`, `dotnet test`
    (xUnit, NUnit), `swift test`, Makefile / justfile / Taskfile targets;
  - the layers: unit vs integration vs end-to-end, often separate commands,
    directories, tags or profiles (e.g. `-tags=integration`, a Playwright config,
    `@pytest.mark.integration`, a Maven `failsafe` profile);
  - what the integration layer needs: compose services, test containers, env
    vars, seed scripts;
  - how to run one file or test (for lens 8's reproductions);
  - **the CI test step** (`.github/workflows`, `bitbucket-pipelines.yml`, etc.),
    which is the most reliable statement of the real recipe and its env.
- **Risky env vars:** names in `.env.example`, settings and config modules and CI
  env blocks that look like connection strings or credentials (`*_URI`, `*_URL`,
  `*_DSN`, `*_HOST`, `*_TOKEN`, `*_KEY`, `*_SECRET`). Then check which are set in
  the current shell, by **name only**: `env | cut -d= -f1 | grep -E '...'`. Never
  print their values, and never write a value into the config.
- **Sensitive data:** look for signs of the domain, by name only, never reading
  data: schema, model and migration files with fields like `patient`, `diagnosis`,
  `mrn`, `npi`, `icd`, `dob`, `ssn`, `email`, `phone`, `address`, `card`, `pan`,
  `iban`, `account_number`; dependencies such as FHIR/HL7 libraries or payment
  SDKs; compliance docs in the repo (HIPAA, PCI, GDPR, SOC 2). Treat these as
  hints to ask about, not conclusions.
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
   only?" Show the recipe you assembled per layer, including env overrides that
   replace every risky variable from question 1. Ask whether runs share state.
3. **Sensitive data:** "Does this system handle PHI, PII, payment data or other
   regulated data? Which rules apply?" Pre-fill with what the hints suggested.
   "None" is a fine answer; record it.
4. **Host and credential** (Bitbucket only, when not obvious): which product, and
   which env var or command supplies the API credential.
5. **Tickets and review docs:** where acceptance criteria come from, and where
   review notes go.

Stack notes, data writers, related repos, comment style and follow-ups are
optional: fill in what you detected, mark it as detected, and mention the user can
add to it later. Don't turn setup into an interview.

## 4. Write and confirm

Write the file at the path `config-path.sh` printed, using the template in
`config.md`, with `Confirmed:` set to today. Create the directory if needed. Show
the user the file's path and the "Never touch", "Sensitive data" and "Local test
recipe" sections verbatim, since those are the ones that protect them. Then
continue with the review they asked for.

## Safe defaults (no config, or an empty section)

- Agents: read-only, connect to no service, run no tests.
- You: run no tests; the review doc says tests weren't run and why.
- Lens 8 (deep tier): reasons only, no reproduction tests, until there is a local
  test recipe.
- Sensitive data: none declared, but obvious exposure (secrets or personal data
  in logs, errors or fixtures) is still flagged.
- Posting: GitHub pending review if `gh` is signed in; otherwise the comments go
  in a local file for the user to post.
- Base branch: the detected remote default branch.
