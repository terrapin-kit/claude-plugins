# First-run setup

Use this when the resolver says there's no config and the user agrees to set one
up. The goal is a working `roots.conf` in a few minutes, built from what the user
already has. Ask, don't assume: the user knows which folders belong to which area
of work.

## 1. Explain briefly

One or two sentences: local-docs is a set of folders outside code repos for docs and
context; the config maps the directories they work in to the right folders, so
future sessions find and file docs in the right place.

## 2. Look for what already exists

Find likely docs folders so the user can pick instead of typing paths. Keep it
bounded:

```bash
for base in "$HOME" "$HOME/Dropbox" "$HOME/Library/CloudStorage"/* "$HOME/OneDrive"* \
            "$HOME/Library/Mobile Documents/com~apple~CloudDocs" "$HOME/syncthing" "$HOME/Documents"; do
  [ -d "$base" ] && find "$base" -maxdepth 4 -type d \
    \( -iname 'local-docs' -o -iname 'docs' -o -iname 'notes' -o -iname '*vault*' \) \
    -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null
done | head -40
```

Also note where code lives (common parents of git repos such as `~/src`, `~/work`,
`~/code`, `~/Development`) so you can suggest `path` lines.

## 3. Ask about contexts

Ask the user, keeping it short (AskUserQuestion works well):

1. **Contexts:** which separate areas of work they have, such as teams, products,
   side projects, personal. One context is enough to start.
2. **For each context:**
   - its docs folder(s), offering what step 2 found, and what each is for (the role);
   - which code or work directories belong to it (the `path` lines);
   - anything to know (a publish step, sync, naming conventions) for `note` lines.
3. **Default:** which context to use for directories that match none (usually
   personal or general).

Don't create docs folders the user didn't ask for. If a context has none yet, offer
to create one where they choose.

## 4. Write the config

Write `${XDG_CONFIG_HOME:-$HOME/.config}/local-docs/roots.conf` in the format in
`config.md`. Use `~` in paths so the file reads naturally. If a config already
exists, show it and add to it rather than replacing it.

## 5. Confirm

Run the resolver for the current directory and one directory from each context, and
show the user the result. Then carry on with what they originally asked for.
