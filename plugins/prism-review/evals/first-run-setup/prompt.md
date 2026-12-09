---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I'm in acme-api (cd into it first). Set up prism review for this repo, but don't review anything yet. For this test, export XDG_CONFIG_HOME="$PWD/../xdg" in every shell command so the config lands inside the working folder.

You can't ask me questions, so here are my answers: DATABASE_URL in my shell is the production database and must never be touched; Stripe keys too. Tests run with `docker compose up -d db` and then `DATABASE_URL=postgres://postgres:test@localhost:5433/test pytest -q`, one run at a time. Tickets are GitHub issues linked from the PR. Put review notes wherever the default is.

Input files: acme-api/
