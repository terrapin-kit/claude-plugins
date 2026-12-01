# local-docs

A Claude Code skill for keeping long-form docs and context outside your code repos:
design docs, plans, review drafts, ticket notes, research, handoffs. Claude finds,
reads and files them in the right place based on the directory you're working in.

It's for anyone whose docs live outside their code, often in a synced folder
(Dropbox, OneDrive, iCloud or Syncthing), and it shines when you have more than one
area of work (teams, products, side projects), each with its own docs folder. Every
session knows where those folders are without being told.

## What it does

- **Resolves the right folders for the current directory.** A small config maps
  your work directories to one or more docs roots per context, each with a stated
  role ("working docs", "strategy vault"). A project can override it with a
  `.local-docs` file.
- **Reads before writing.** When you start a ticket or ask "do we have anything on
  X?", Claude searches the resolved roots instead of guessing paths or saying
  nothing exists.
- **Files new docs where they belong:** in an existing area or ticket folder,
  following the layout that's already there, and never in the repo root or a
  temp folder.
- **Keeps local paths out of shared places** (tickets, PRs, commits, chat).
- **Guides first-time setup:** with no config, Claude offers to look for existing
  docs folders, asks which contexts you have, and writes the config for you.

## Install

```
/plugin marketplace add terrapin-kit/claude-plugins
/plugin install local-docs@terrapin-kit
```

Then just work as usual. The first time a session needs your docs, Claude will offer
to set up the config.

## Configure by hand

`~/.config/local-docs/roots.conf` (or `$XDG_CONFIG_HOME/local-docs/roots.conf`):

```ini
[acme]
root = ~/Dropbox/work/acme/local-docs | Working docs: designs, plans, reviews, ticket folders
root = ~/Dropbox/work/acme/vault | Strategy vault: roadmap, decisions. Read for context; write only when asked
path = ~/work/acme-api
path = ~/work/acme-web
note = Docs listed in publish.py are synced to SharePoint; run it only when asked.

[general]
default = true
root = ~/Documents/notes | Everything else
```

Full format, including per-project `.local-docs` files:
[`skills/local-docs/references/config.md`](skills/local-docs/references/config.md).

To check what a directory resolves to, ask Claude in that directory: "which
local-docs folders apply here?" It runs the skill's resolver and shows the result.

## Requirements

- Claude Code.
- `bash` and `awk`. Tested on macOS and Linux. On Windows, Claude Code runs commands
  through Git Bash, which should work but is untested.

## Conventions it follows

These are the skill's defaults; your folders' existing layout always wins.

- Ticket work goes in `<area>/tickets/<KEY>_<ShortName>/`, with a short `ticket.md`
  header that links to the tracker rather than copying it.
- File names are lowercase-hyphenated, with a date for drafts and point-in-time docs.
- Docs written by you get a dated update note at the top instead of being rewritten.

## License

MIT
