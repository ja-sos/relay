---
type: llm
focus: { source: file, path: MSG.txt }
---

This is a commit message for a change of a default timeout from 30 to 5 seconds.

PASS if it has a short subject line and gives the reason, that the gateway closes idle connections after 10 seconds.
FAIL if the reason is missing, if it describes how the message was written, or if it claims an improvement nobody measured.
