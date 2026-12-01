---
name: local-docs
description: Find, read and write the user's local-docs, the folders outside code repos where long-form documentation and extra context live (design docs, plans, review drafts, write-ups, handoffs, research, ticket folders, decision records). Which folders apply depends on the directory the session is in, so resolve them with this skill rather than guessing a path. Use it whenever the user mentions local-docs, asks "do we have anything on X", "write this up", "document this", "save this for later" or "where did we put the doc on…", when starting work on a ticket or topic that may already have notes, before saying a document doesn't exist, and before writing any doc, plan or write-up that should outlive the session. Not for committed repo docs (README, docs/ in a repo) or for Claude's memory notes.
---

# local-docs

`local-docs` is where the user keeps documentation and context that should outlive a
session but doesn't belong in a code repo: design docs, plans, options write-ups,
review drafts, ticket notes, research, handoffs and reference material. The folders
are usually synced (Dropbox, OneDrive, iCloud, Syncthing, git), so they're the same
on every machine and are read by people as well as by Claude.

The user typically has **several roots**, chosen by which project, team or area
of work the current directory belongs to, and each root has a role, for example
"working docs" vs "strategy vault". Getting the root wrong is the main way this goes
wrong: a doc written to the wrong place won't be found later, and saying "there's no
doc on that" after checking the wrong folder is worse than not checking.

## 1. Resolve the roots

Run the resolver that ships with this skill, from the skill's base directory (shown
when the skill loads), for the session's directory:

```bash
bash "<skill base directory>/scripts/resolve.sh" "$PWD"
```

It prints the matching context and its roots, one per line, with each root's role,
any notes, and whether each root exists. How it decides (first match wins):

1. A `.local-docs` file at or above the directory: each non-comment line is
   `<path> | <role>`; relative paths are relative to that file. Use this for
   one-off projects or a repo that wants to point at its own docs folder.
2. The config file (`$XDG_CONFIG_HOME/local-docs/roots.conf`, default
   `~/.config/local-docs/roots.conf`): the context whose `path` is the longest
   prefix of the directory.
3. A `refs/local-docs` symlink at or above the directory (a common pattern for
   workspaces that pull in other folders).
4. The context in the config marked `default = true`.

**No config yet?** If the resolver reports there's no config, the user hasn't set
this up. Offer a short guided setup and follow `references/setup.md`. If they'd
rather not, ask where docs for this work should go and use that for the session.

Paths remembered from earlier sessions or old notes may be stale. Trust the
resolver, and if a remembered path doesn't exist, look under the resolved roots
before concluding anything is missing. The config format is in
`references/config.md`.

## 2. Read before you write

Check local-docs when:

- starting work on a ticket, feature or topic: look for an existing folder or file
  (ticket key, topic name, related area) and read it before planning;
- the user asks whether there's anything on a subject, or refers to a doc by name;
- you're about to say something hasn't been documented.

Search every resolved root, by name first and then by content:

```bash
find "<root>" -maxdepth 4 -iname "*<term>*" -not -path "*/.git/*" | head -50
grep -ril --include='*.md' "<term>" "<root>" | head -50
```

Keep searches inside the roots. Don't sweep `/` or the whole home directory; it's
slow and the answer isn't there.

## 3. Write to the right place

What belongs in local-docs: anything written for the user or their team to keep or
come back to, including design docs, implementation plans, options or decision
write-ups, review notes and reply drafts, research summaries, runbooks, handoffs and
meeting notes.

What doesn't: committed project docs (they go in the repo), throwaway intermediate
files (a scratch or temp folder), and short facts Claude should remember (memory,
which can point at a local-docs file instead of copying it).

When writing:

- **Pick the root by its role.** If a context has several roots, the roles say what
  goes where. If none fits, ask.
- **Reuse before creating.** Look for an existing area or ticket folder first and add
  to it. Follow the layout already in the root; don't invent a parallel one.
- **Ticket work** usually gets a folder such as `<area>/tickets/<KEY>_<ShortName>/`
  (match the root's existing convention). Its `ticket.md` is a short header: a link
  to the tracker, why the ticket exists, pointers to the local files, and local-only
  context (branch, worktree, test environment, open decisions). Don't copy the
  tracker's description or status into it. Copies drift, and the tracker can be
  read live. Working files (reviews, drafts, probes, `HANDOFF.md`) go in the same
  folder.
- **Names:** lowercase-hyphenated, descriptive (`billing-vendor-evaluation.md`). Put
  a date in the name for drafts and point-in-time documents
  (`...-DRAFT-2026-10-23.md`).
- **Tell the user the full path** of anything you wrote.

## 4. Keep it accurate

- When something a doc describes changes, update the doc. For a doc the user wrote,
  add a short dated note at the top (`> **Update YYYY-MM-DD:** …`) rather than
  rewriting their text, and say that you did.
- Prefer one doc per subject that stays current over a new file per session.

## 5. Don't leak local paths

local-docs paths only work on the user's machines. Don't cite them, or other local
paths (home directories, temp or scratch folders), in anything other people read:
issue tracker tickets and comments, pull requests, commit messages, chat posts,
shared docs. Paste the relevant content, cleaned of local paths, or attach the file
instead. Check outgoing text for these paths before sending.

## 6. Publishing and sync

Some roots have a publish step, such as converting to .docx and syncing to a shared
drive. The context's `note` lines in the config say so. Mention it when you write a
doc that looks like it's meant for that audience, but don't run it unless asked.
