# Drafting the pending GitHub review

The user always submits the review themselves. Never submit, approve or request
changes on their behalf.

## Default comment style

The config's **Comment style** section adds to or overrides these.

- Write like a person: plain words, no em-dashes, no vague abstractions.
- Each paragraph is one unwrapped line (GitHub renders hard wraps oddly in
  suggestions and quotes).
- State a finding directly; don't narrate the investigation ("traced this
  further...").
- Ask rather than dictate: "Could this ... ?"
- Mention AI assistance only when a trace was genuinely deep and the author should
  know how it was found.
- Keep the review body short; the detail goes in inline comments.

## Mechanics (`gh api`)

- An inline comment's `line` must be inside the diff hunks against the base
  (`side: RIGHT`). Check before posting.
- Pending review comments can't be edited or read back through REST. To change
  anything: DELETE the pending review, then POST a new one with `body` and
  `comments[]` using `gh api --input payload.json` (not `-f key=@file`, which posts
  the literal string). Read it back and compare lengths and content.
- Walk the inline comments with the user one at a time (keep / drop / reword)
  before the final rebuild.
- Finish by reporting the pending review's id and that it is unsubmitted.
