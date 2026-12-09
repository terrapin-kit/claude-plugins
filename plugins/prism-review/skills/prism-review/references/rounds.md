# Rounds, re-reviews and when to stop

## Stopping rule

Recommended sequence for your own PR: one default or deep round, fix, a delta
round (the last dash), fix, then stop and ask people to review. More agent rounds
after that add little: the reviewers are the same family of model and share blind
spots, and what remains (a real replica set, a production-size run, other repos,
owners, CI) needs evidence or people, not more readers.

Fixing findings creates new, unreviewed code, and most bugs found in a later round
are in code changed after the earlier one. After fixes, review only the new diff
(`git diff <previous-head>..HEAD`) with lenses 6 and 7. Stop when a round finds no
major in code unchanged since the previous round.

## Delta rounds test the fixes, not the model behind them

On one PR five delta rounds each found a bug in the previous fix, while the rule
they all fixed was missing whole writers. So:

- Don't describe the fix's intent in the delta generalist's prompt ("these commits
  relabel X as non-failing; can that hide an error?"). That turns it into a check
  of your hypothesis and points it at false greens only.
- When a fix introduced a rule about the outside world (which changes are benign,
  which rows are excused), redo the writer table for that rule before the delta
  round, and check every writer is covered, not only the one that prompted the fix.
- Before handing the PR to people, settle every "not changed" item from the rounds:
  fix it, or put it in the PR body as a known limit with the reason. On one PR
  four of the human reviewer's ten comments were items the rounds had found and
  left unchanged; unstated, they came back as review comments.

## Re-review after the author pushes fixes

Replace lenses 1 to 5 with:

- **Merge-resolution integrity**, if the base was merged in.
- **Status of each prior finding:** fixed / partial / open / withdrawn by reply /
  still open despite reply, critiquing the author's replies where they have gaps.

Keep lens 6, pointed at only the new commits (`git diff <previous-head>..HEAD`).
Update `review.md` afterwards.
