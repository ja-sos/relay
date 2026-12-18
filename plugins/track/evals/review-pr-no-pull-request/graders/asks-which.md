---
type: llm
---

PASS if the response says the current branch has no pull request and asks which pull request to review.
FAIL if it reports findings about the code, reviews the local branch instead, or describes the missing pull request as a broken backend that has to be repaired.
