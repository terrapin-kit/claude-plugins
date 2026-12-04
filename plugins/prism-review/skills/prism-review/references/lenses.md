# Tiers, agent prompts and lenses

## Tiers (pick from the user's words; default when none)

Only phrases that say "prism" select this skill, so it can sit beside other review
skills without competing for the same requests.

| Keyword | Agents | Lenses |
|---|---|---|
| `prism delta` (also "prism last dash") | 2 | 6 and 7, on the new diff only |
| `prism lite` | 5 | 1, 2, 4, 6, 7 |
| `prism review` (default) | 7 | 1 to 7 |
| `prism deep` | 8 | 1 to 8 |

**Delta** is the small, cheap pass and the recommended last dash. After the fixes
from a lite, default or deep round are in, run lens 6 (cold boundary read) and lens
7 (generalist) on only `git diff <last-reviewed-head>..HEAD`, with the rest of the
PR available for context but not under review. It exists because fixes create new,
unreviewed code, and most late findings are in that code. Run the tests and lint
yourself first and hand the agents a clean tree; give them no earlier findings. If
the delta is under about 150 changed lines, the cold read alone is enough. A delta
round with no major is the signal to stop (see `rounds.md`).

**Lite** exists to save credits. It drops lens 3 (scope) and lens 5 (tests, specs,
docs) because their mechanical parts are cheap to do yourself in the main thread:
`git diff --numstat` and a caller grep for dead code, `git log --format=%B` for
commit hygiene, a grep for local-only paths, the project's lint and formatting
checks, and running the tests. Fold the judgement parts into the agents you keep:
tell lens 7 to also judge the tests (do they prove what their names say, could they
pass with the code broken, are they flaky) and docs drift, and tell lens 1 to
check that every claim in the contracts is true of the code. In the review doc say
which lenses were skipped. When the PR is large or touches money, state or
concurrency, prefer the default tier.

## Sending the agents

Use general-purpose agents, all the lenses of the tier in **one message** so they
run in parallel. Lenses 6, 7 and 8 get no ticket, no spec and no earlier review
notes.

Every prompt includes:

- PR number and author, the worktree path, the detached head sha.
- The diff command: `git diff origin/<base>...HEAD` (three-dot, against the remote
  base, never a local branch: a stale local base makes untouched files look like
  part of the PR).
- The ticket's acceptance criteria and deferred items (not for lenses 6, 7, 8).
- "READ-ONLY: do not edit, commit or push."
- The config's **Never touch** section, verbatim, plus: "Do not connect to any
  service and do not run tests; tests are run separately." (Lens 8 is the one
  exception, below.) With no config, the safe default: no services, no tests.
- What to return: file:line, severity (blocker / major / minor / nit), a concrete
  failure scenario for each finding, under 900 words.

Two rules go in every prompt:

- **False red is as serious as false green when the code is a check or a gate.** A
  verifier, alarm or cut-over gate that fails on a correct system under normal
  production activity is unusable, so that is a blocker, not "errs on the safe
  side". Say this in the prompt, or reviewers rank only the false greens.
- **Judge against the named caller.** If a docstring, the ticket or the spec names
  a future caller (for example "called before every saga step"), judge cost and
  behaviour as that caller will use it, not only as the PR's own CLI or test does.

## The lenses

1. **Acceptance-criteria compliance.** Enumerate every artifact the ticket covers
   (every table, endpoint, field...) and tabulate each against each criterion.
   Flag deviations and anything the ticket says is deferred that snuck in.

2. **Domain semantics and migration.** How the technology behaves for this change,
   using the config's **Stack notes** (for example, for ClickHouse: ORDER BY or
   primary key changes on existing tables, engine and dedup semantics, ALIAS vs
   MATERIALIZED, readers broken by a schema change). Without notes, name the
   stack from the diff and dependencies and check its known traps. Gets the writer
   table if there is one.

3. **Scope and unrelated changes.** Classify every changed source file as (a)
   necessary consequence, (b) incidental refactor, (c) unrelated behaviour change.
   Look for leftover WIP, debug code and TODOs, dead code, and whether the commits
   should be squashed. Sibling check: for every new helper, find the existing
   function it copies or sits beside, and flag a re-implemented rule (it drifts when
   the original changes) or behaviour that differs from its neighbour (e.g.
   `Path.with_suffix` where the sibling writer appends `.txt`). In the lite tier,
   give this to lens 7.

4. **Identity, idempotency and correctness at call sites.** Every generated id or
   key, retry / re-run / backfill behaviour, type conversions across language, DB
   and JSON, natural keys that readers relied on. Reference related recent work on
   the base branch. Gets the writer table if there is one.

5. **Tests, specs, docs, process.** Do tests assert the criteria for all artifacts,
   or are they tautological? Tests deleted or weakened against the base? Spec,
   plan and task docs against the actual code; references to local-only paths in
   committed docs; consistency with the project's stated policies.

6. **Cold diff-only boundary read.** Give this agent the diff and the repo and
   nothing else: no ticket, no spec, no plan, no prior review notes. It reads the
   code as a stranger, line by line, and hunts for inputs that give a wrong result:
   boundaries (a page ending exactly on a group's last item, an empty set, off by
   one, inclusive vs exclusive ends), ordering and precedence (which status or row
   wins, tie-breaks), time zones and day boundaries between layers, units and
   formats that differ across a call (UTC vs local, cents vs dollars, string vs
   number), what a stored row looks like after a partial or repeated run, resources
   that can expire mid-run (leases, tokens), and cost that grows with data (calls in
   a loop, a sort that can't use an index). Every finding needs a concrete input and
   the wrong output, and must say whether it checked the code path is reachable
   today. Docs and specs are out of scope; it must not be told what other lenses
   found.
   *Why:* lenses 1 to 5 are organised around what the change is supposed to do, and
   miss bugs that only show when the code is read cold. On one PR this read found
   six real bugs that five lens-based passes had cleared. It is the most valuable
   lens on your own PR, where the author reads their intent into the code.

7. **Unspecialized generalist review.** A senior engineer reviewing as they would
   before approving, with no checklist, no focus and no knowledge of earlier
   findings: read all the production code in full (not only the hunks), then the
   risky tests, then skim the design docs for whether the design is sound. When the
   PR reads data that other code writes, tell it to read those writers too (outside
   the diff and its package) and ask what the PR does with each kind of change
   they make. Ask for severity plus "question" items, grouped by theme,
   reachable-today yes/no, and "what would you be uneasy merging without more
   evidence".
   *Why:* on one PR it found that a wrong or empty source could mass-delete
   production data, plus memory, alerting and rollout questions none of the
   focused lenses raised.

8. **Independent second generalist that may prove its concerns (deep only).** Same
   brief as lens 7, run separately and told not to look at any review notes, plus
   permission to edit a **scratch worktree** (a detached copy at the head, created
   for this lens and removed after the round, on the user's own PR as well) and to
   write tests in new files (named so they sort last and are obviously temporary,
   e.g. `test_zz_review_*`) that it runs against local services only, using the
   config's **Local test recipe** verbatim, including every env override, one test
   process at a time, with bounded waits and a per-test timeout. Every finding is
   labelled "reproduced: <test and failing assertion>" or "reasoned only". With no
   local test recipe in the config, it reasons only. Don't run your own tests while
   it runs.
   *Why:* a stability check on lens 7 (do two independent generalists agree?) and
   evidence in place of opinion.

## Writer table (main thread, before the agents go out)

When the PR reads data that other code writes (a checker, a reconcile, a report, a
sync, anything judging a snapshot): list every collection or table the PR reads,
then grep for every writer of each across all the repos that touch it (config:
**Data writers** and **Related repos**), not only the diff and its package. For
each writer note which fields it changes, whether it stamps a change time, and
when it runs. Then fill in what the PR reports for a row changed that way after its
read: `writer | change | PR reports | right?`. Every "wrong" row is a finding; every
"unsure" row is a test to write. Save it with the review notes and hand it to
lenses 2 and 4 (not to 6, 7 or 8, which stay unanchored).

*Why:* on one PR, eight lenses and five delta rounds modelled "changes after the
backfill" from the one writer a reviewer happened to find; the human reviewer
started from the other writers (two more code paths and a partner sync) and found
four blockers in an afternoon.
