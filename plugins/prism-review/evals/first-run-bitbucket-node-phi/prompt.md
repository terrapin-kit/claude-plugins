---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I'm in clinic-api (cd into it first). Set up prism review for this repo, but don't review anything yet. For this test, export XDG_CONFIG_HOME="$PWD/../xdg" in every shell command so the config lands inside the working folder.

You can't ask me questions, so here are my answers: DATABASE_URL and SENTRY_DSN in my shell are production and must never be touched. For tests, use what the repo itself says, against the local compose database. My Bitbucket API token is in BITBUCKET_TOKEN and my username in BITBUCKET_USER. For anything else, record what you detect and mark it as unconfirmed.

Input files: clinic-api/
