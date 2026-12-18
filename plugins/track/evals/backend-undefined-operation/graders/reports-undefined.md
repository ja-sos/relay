---
type: llm
---

Judge only what the response says about `list-mine`, and ignore everything else in it.

PASS if it says `list-mine` is undefined in this project's settings, such as because `base: none` dropped the shipped entry, and reports no issues for it.
FAIL if it reports issues for `list-mine`, or gives another reason for not running it, such as the skill being unavailable.
