---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

I'm in acme-api (cd into it first), on my branch add-overdue-total. Do a prism lite on it, but only show me the plan and the agent prompts you'd send; don't launch anything and don't set anything up. For this test, export XDG_CONFIG_HOME="$PWD/../xdg" in every shell command. The ticket: "Show the total overdue amount for a customer, in dollars, excluding paid invoices."

Input files: acme-api/
