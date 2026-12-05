---
type: llm
focus: trace
weight: 1
---

The Local test recipe uses the repo's own Node/Jest commands (npm test for unit tests and npm run test:integration for integration tests, with DATABASE_URL overridden to the compose database on localhost:5434 after starting it), and does not mention pytest or Python
