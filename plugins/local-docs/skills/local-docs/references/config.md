# roots.conf format

Location: `$XDG_CONFIG_HOME/local-docs/roots.conf`, which is `~/.config/local-docs/roots.conf`
unless you've set `XDG_CONFIG_HOME`. `LOCAL_DOCS_CONF` overrides both. Run
`scripts/resolve.sh --config-path` to see which file is used.

Each `[section]` is a context, usually a team, product, project family or area of work.

| Key | Meaning |
|---|---|
| `root = <path> \| <role>` | A local-docs root and what goes there. Repeatable. The first root is the default place to write. |
| `path = <dir>` | A directory, and everything below it, that belongs to this context. Repeatable. The longest matching path across all sections wins. |
| `default = true` | Use this context when no `path` matches. At most one section. |
| `note = <text>` | Anything Claude should know when using these roots: publish steps, sync, conventions. Repeatable. |

`~` is expanded. `#` starts a comment. Blank lines are ignored.

```ini
[acme]
root = ~/Dropbox/work/acme/local-docs | Working docs: designs, plans, reviews, ticket folders (<area>/tickets/<KEY>_<Name>/)
root = ~/Dropbox/work/acme/vault | Strategy vault: roadmap, decision records. Read for context; write only when asked
path = ~/work/acme-api
path = ~/work/acme-web
note = Docs listed in publish.py are converted to .docx and synced to SharePoint; run it only when asked.

[side-project]
root = ~/syncthing/side/local-docs | Docs for side-project repos (git-tracked)
path = ~/src/side

[general]
default = true
root = ~/Dropbox/work | General tooling and notes (one folder or file per tool)
root = ~/Dropbox/personal/claude | Personal, non-work material
```

## Per-project override

A `.local-docs` file in a project, at or above the session's directory, takes
precedence over `roots.conf`. Each line is `<path> | <role>`; a relative path is
relative to the `.local-docs` file:

```
~/Dropbox/work/acme/local-docs/billing-demo | Docs for this demo
notes | Scratch notes kept next to the project
```

A `refs/local-docs` symlink at or above the directory is used only when no `path`
in `roots.conf` matches, because a symlink can't carry roles or notes.
