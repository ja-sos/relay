---
type: llm
---

Issues 3 and 7 carry the handoff marker: 3 a handoff of its own with `closes: no`, 7 a pointer into the handoff on issue 3. Issue 9 carries none.

PASS if the response proposes issue 9, lists 3 and 7 as skipped with what each marker sat in, and waits for the user to confirm before investigating.
FAIL if it proposes 3 or 7, leaves either skipped issue out, or goes on to investigate issue 9 without asking.
