# Drafting the review on the host

The user always submits the review themselves. Never publish a comment others can
see, approve, or request changes on their behalf. Everything posted is a draft
only its author can see, or it isn't posted at all.

## Default comment style

The config's **Comment style** section adds to or overrides these.

- Write like a person: plain words, no em-dashes, no vague abstractions.
- Each paragraph is one unwrapped line (hosts render hard wraps oddly).
- State a finding directly; don't narrate the investigation ("traced this
  further...").
- Ask rather than dictate: "Could this ... ?"
- Mention AI assistance only when a trace was genuinely deep and the author should
  know how it was found.
- Keep the summary short; the detail goes in inline comments.
- Never quote real sensitive data (a patient's record, a customer's email, a
  token) in a comment, even from a test fixture or log. Describe it instead.

## Common flow, any host

1. Write every comment first to `review-comments.md` next to `review.md`: for each,
   the file, the line in the new version, and the text. This is also the fallback
   when the host can't take drafts.
2. Check every anchor is a line inside the diff against the base, on the new side.
3. Walk the comments with the user one at a time (keep / drop / reword).
4. Post them as drafts by the host's method below, read back, and compare count,
   anchors and text.
5. Report where the drafts are and that nothing is submitted.

## GitHub (github.com and GitHub Enterprise), with `gh`

- Fetch the head: `git fetch origin pull/<n>/head`.
- A pending review is one created without an `event`. Inline comments use
  `path`, `line` and `side: RIGHT`, and `line` must be inside the diff hunks.
- Pending review comments can't be edited or read back through REST. To change
  anything: DELETE the pending review, then POST a new one with `body` and
  `comments[]` using `gh api --input payload.json` (not `-f key=@file`, which posts
  the literal string). Read it back and compare lengths and content.
- Report the pending review's id.

## Bitbucket Cloud (bitbucket.org), REST API 2.0

- Fetch the head: Bitbucket Cloud has no PR refs, so fetch the source branch (for
  a fork, from the fork's URL) and check the commit matches the pull request's
  `source.commit.hash`.
- Credential: from the config's **Host** section (an env var or command). Use it
  in the request without echoing it; never print it, log it or put it in a file.
- Comments: `POST /2.0/repositories/{workspace}/{repo_slug}/pullrequests/{id}/comments`
  with `content.raw`, `"pending": true`, and for inline comments
  `inline: {path, to}` (`to` is the line in the new version; `from` the old).
- Comments can be read, edited (`PUT .../comments/{comment_id}`) and deleted, so
  rewording doesn't need a rebuild.
- **Verify drafts before relying on them.** Until the config says "Draft comments
  verified: yes", post one comment first, read it back, and check `pending` is
  `true`. If it isn't, delete it at once, tell the user it may have been visible
  briefly, and fall back to `review-comments.md`. Once verified, record it in the
  config.
- The API has no publish endpoint; the user submits the drafts in the web UI.
  Report the pull request link and the number of draft comments.

## Bitbucket Data Center / Server, and other hosts

Don't post through the API unless the config's **Host** section records a method
the user has confirmed works as drafts on their version. Otherwise hand over
`review-comments.md`, ordered by file and line, for the user to paste. To fetch the
head on Bitbucket Data Center, `refs/pull-requests/<id>/from` is commonly
available; confirm it exists (`git ls-remote origin 'refs/pull-requests/<id>/*'`)
or fetch the source branch.
