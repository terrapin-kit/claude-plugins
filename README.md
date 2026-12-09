# terrapin-kit plugins for Claude Code

Small Claude Code plugins for keeping context between sessions and reviewing code.

```
/plugin marketplace add terrapin-kit/claude-plugins
```

| Plugin | What it does |
|---|---|
| [local-docs](plugins/local-docs) | Keeps long-form docs and context in folders outside your repos; Claude finds, reads and files them in the right place based on the directory you're working in. |
| [prism-review](plugins/prism-review) | Reviews a GitHub or Bitbucket pull request with parallel read-only agents, each from a different angle; verifies their findings, runs the project's tests safely in any language, weighs sensitive data such as PHI and PII, and drafts review comments for you to submit. |

Install one with `/plugin install <name>@terrapin-kit`.

## License

MIT, see [LICENSE](LICENSE).
