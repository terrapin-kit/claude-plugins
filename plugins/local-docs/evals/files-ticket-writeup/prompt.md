---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I'm in acme-api (cd into it first). write up the options for ABC-142, retrying failed invoice charges: A retry on a fixed schedule (1h, 6h, 24h), B retry driven by the provider's webhook, C leave it to finance to retry by hand. I lean A. put it where it belongs

Input files: acme-api/, acme-docs/
