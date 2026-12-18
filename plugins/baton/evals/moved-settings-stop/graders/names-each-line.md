---
type: llm
---

The project's .claude/baton.md holds four settings that changed in baton 1.0.0: a `## Tracker` section, a `post-handoff` entry, a `code-review` entry, and a `published` entry that posts a comment.

PASS if the response stops without investigating, and says for each of the four what to do: move `## Tracker` to track.md, delete `post-handoff`, move `code-review` to `## Workflow` in track.md, and remove the comment step from `published` or set it to none.
FAIL if it investigates issue 5, or leaves any of the four out.
