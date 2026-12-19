---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a GitHub pull request description from these notes. Do not read any files.

- Fixed the retry logic in the upload client: it retried on 4xx errors, which never succeed
- Now retries only on 5xx and network errors, up to 3 times
- A customer reported duplicate error emails
- Please check the backoff calculation in upload/retry.ts
