---
name: prism-review
description: >
  Review a pull request on GitHub or Bitbucket (someone else's, or your own before
  asking for review) with parallel read-only agents, each reading it from a
  different angle, then verify every claim yourself, run the project's tests (any
  language) against local services, write one review doc and draft (never submit)
  the review comments. Tiers: DELTA (2 agents, only the
  code changed since the last review; the recommended last pass), LITE (5), DEFAULT
  (7) and DEEP (8, adds a second generalist that may prove concerns with failing
  tests in a scratch worktree). Also handles re-reviews after the author pushes
  fixes. Weighs sensitive data (PHI, PII, payment data, credentials) when the
  domain has it. The first time in a repository it asks how to run safely there
  (what must never be touched, how to run tests locally, what sensitive data the
  system holds) and saves that outside the repo.
  Trigger: "prism review" (default, 7 agents), "prism lite" (5), "prism deep" (8),
  "prism delta" or "prism last dash" (2, new diff only), "prism re-review",
  "prism review PR #NNNN", "reconfigure prism review". Use only when the user
  says "prism"; leave other review requests to other review skills.
---

# prism-review

Several agents read the same PR at once, each with a different brief: one checks
the ticket's criteria, one the technology's traps, one reads the diff cold as a
stranger, one reviews like a senior engineer with no checklist, and so on. You
verify what they say, run the tests, and turn what holds up into one review doc and
draft comments on the host (GitHub or Bitbucket) that the user edits and submits.

The user always submits the review. Never submit, approve or request changes for
them.

## 0. Load this repository's config

Run, from the repo being reviewed:

```bash
bash "<skill base directory>/scripts/config-path.sh" "$PWD"
```

- `exists: yes`: read the file. It says the host, what agents must never touch,
  what sensitive data the system holds, how to run each test layer locally, where
  tickets and review notes live, and stack notes. Format:
  `references/config.md`.
- `exists: no`: this is the first review in this repository. Follow
  `references/setup.md`: detect what you can, ask only about the gaps (above all,
  what must never be touched and what sensitive data is involved), write the file,
  then continue. If the user would
  rather start now, review with the safe defaults in `setup.md`: no services, no
  tests, read-only everything.

Never guess about safety. If the shell has variables that look like connection
strings and the config doesn't say where they point, treat them as production.

## 1. Set up

- **Ticket:** get the acceptance criteria and deferred items from where the config's
  **Tickets** section says (or the PR body, or ask). Record them with a PR snapshot
  (number, head sha, size, commit list) in `ticket.md` where the config's **Review
  docs** section says, reusing an existing folder. With the `local-docs` skill
  installed and no other instruction, use its ticket folder.
- **Someone else's PR:** fetch the head the host's way (`posting-review.md`:
  GitHub `pull/<n>/head`; Bitbucket the source branch, checked against the pull
  request's commit), then create a detached review worktree at it (e.g.
  `<repo>/.claude/worktrees/<PR-or-ticket>-review`).
- **The user's own PR:** don't create a review worktree. Point the agents at the
  user's existing worktree at its pushed head (check `git status` is clean and the
  head matches the PR), and don't edit it while a round runs. Create a scratch copy
  only when something must modify code (lens 8, or your own experiments), and remove
  it when the round ends.
- **Diff** against `origin/<base>` three-dot, never a local base branch.
- **Collisions:** check sibling worktrees and branches, and trial-merge
  (`git merge-tree`) against the user's own open PRs.
- **Writer table**, when the PR reads data that other code writes: build it in the
  main thread before the agents go out. See the end of `references/lenses.md`.
- **Sensitive data:** decide whether it is relevant to this diff (see "Sensitive
  data, when it applies" in `references/lenses.md`). If it is, prefer the default
  tier or above and say so in the review doc.

## 2. Send the agents

Pick the tier from the user's words (default: 7 agents), then send every lens of
that tier in **one message**, as general-purpose, read-only agents. The tier table,
what every prompt must contain (including the config's **Never touch** and
**Sensitive data** sections, verbatim) and the eight lens briefs are in `references/lenses.md`. Read it before
writing the prompts; the briefs are the point of the skill.

If the user asks to see the plan or prompts first, show them and wait.

For rounds after fixes, re-reviews and when to stop, see `references/rounds.md`.

## 3. Verify before you keep anything

Agents are wrong often enough to matter: wrong counts, calling an existing method
"new", calling an equivalent change a behaviour change, a test-count "regression"
that was just an older branch point. For every finding that will become a comment,
read the code yourself, check the base (`git show origin/<base>:<path>`,
`git log -S`, grep for callers) and confirm it. Drop what doesn't hold and say why.
Check cited policy against its primary source, not another doc's paraphrase.

If a comment would ask the author to test or measure something you can test
yourself, do it first and post the result: a reproduction, a benchmark, a small
script against local services only (config: **Local test recipe**). State what was
run and its limits, and let the result shape the suggestion. Only what you can't
test yourself (production sizes, decisions owned by others) stays a question.

## 4. Run the tests

Only with a **Local test recipe** in the config; otherwise skip this step and say
so in the review doc. Run every layer the recipe covers that the diff touches
(unit, integration, end to end; each subproject the diff changes), for the PR's
worktree and an `origin/<base>` baseline, one after the other unless the recipe
says they don't share state, following the recipe exactly (start or unpause
services first; a baseline against stopped services is invalid). Run the
project's lint and type checks the same way if the recipe or CI has them. Compare pass/fail sets and report only differences the PR
causes. A branch cut from an older base has fewer tests; that's not a defect.

## 5. Consolidate

Write `review.md` next to `ticket.md`: summary, verified findings by severity,
dropped items and why, lenses skipped (lite), test results (counts and pre-existing
failures, or why tests weren't run), collisions with the user's own PRs. Keep it
concise. Don't claim data impact (e.g. "production holds bad rows") without
checking with the user.

## 6. Draft the review comments

Follow `references/posting-review.md`: comment style, then the method for the
config's host (a GitHub pending review; Bitbucket Cloud pending comments, verified
before relying on them; otherwise a `review-comments.md` for the user to post).
Walk the comments with the user, post or rebuild, read back, and report where the
drafts are and that nothing is submitted.

## 7. Follow-ups (offer, don't start)

Whatever the config's **Follow-ups** section lists (e.g. a chat reply draft; the
user sends it). Conflicts with the user's own PRs go in later comments. Update
`review.md` after a re-review. If the config turned out wrong or incomplete during
the review, propose the change to it.

## Don't leak local paths

Config paths, worktree paths, review-doc paths, credentials and env var values
never go in pull request comments, commit messages or chat drafts. Neither does
real sensitive data: describe it, don't quote it.
