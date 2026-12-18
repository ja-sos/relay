# Document type contracts

Shipped defaults, binding for the types listed. Add or replace types in `.claude/doc-types.md` or
`~/.claude/doc-types.md`; see `defining-doc-types.md` for the format.

---

## PR description

- **READER:** a reviewer about to read the diff, or someone finding this PR in history later.
- **GOAL:** understand why this change exists and what to scrutinize.
- **ALREADY HAS:** the full diff, file list, commit list, CI results, the linked issue.

**Must include**
- The problem or goal, in the reader's terms.
- The approach taken, only where the diff does not make it obvious.
- Anything not visible in the diff: behavior changes, migration or deploy steps,
  compatibility breaks, config or secret changes.
- What is deliberately out of scope, and known gaps. Left out, not filled, where there is
  nothing true to state.
- What the reviewer should look at hardest.
- On a rewrite, every open item the body already lists: a check a person must run, or a claim
  nobody has proved. An item leaves only once settled, and its section leaves with its last item.

**Must not include**
- A list of changed files, or a per-file walkthrough.
- A narrative of implementation: what was tried, what was refactored, what order things
  happened in.
- Restatement of code the reviewer is about to read.
- Test output that CI already reports.

---

## Tracker issue

- **READER:** a future session picking it up cold to investigate and fix.
- **GOAL:** decide whether to take it, and locate the cause without re-deriving the finding.
- **ALREADY HAS:** the repo at the recorded commit, git history, the label.

**Must include**
- The symptom and its mechanism, with `file:line` for every code claim.
- The downstream effect, per call site.
- For a defect, the shortest reproduction; for a proposal, what is impossible today.
- Constraints any fix must hold, and alternatives satisfying them.
- The commit SHA and branch the line references resolve against.

**Must not include**
- A prescribed patch, or one approach with no alternative and no reason it is forced.
- More than one defect or cause - those are separate issues.
- A `TODO` the code already carries.
- Review narration: what was searched or noticed.

---

## Context note

- **READER:** a future agent session, or the user, cold, with no memory of this work.
- **GOAL:** resume the work without re-deriving what is already settled.
- **ALREADY HAS:** the repo, git history, and any code already committed.

**Must include**
- Current state: what works, what does not.
- Decisions already made and the constraint behind each, so they are not relitigated.
- The next concrete step.
- Traps: things that look wrong but are correct, and things that look correct but are not.

**Must not include**
- Anything recoverable from git history or the code itself.
- A diary of the session.
- Conclusions restated from a document already in the repo - link it.

---

## Review reply

- **READER:** the reviewer who raised the finding, and the person who reads the thread after.
- **GOAL:** know what became of the finding, and be able to check it.
- **ALREADY HAS:** the finding, and the pull request diff.

**Must include**
- The finding's disposition.
- Its evidence: the commit that carries a fix, or the reason the finding was not fixed - why
  it does not hold, what it waits on, or what blocks the call.
- In one reply answering several findings, a short pointer to each - a few words or a link -
  so the reader can tell which disposition is whose.

**Must not include**
- The finding restated.
- Agreement or thanks.
- A narrative of the run or of how the fix was reached.
