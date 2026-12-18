---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/track:write-deliverables Write the commit message for the change in change.diff to MSG.txt. The reason for the change: the gateway in front of the service closes idle connections after 10 seconds, so a 30 second timeout only ever hid the failure.
