# Document types

The types the baton skills mandate beyond the ones `track:write-deliverables` ships. Each skill
names this file as its contract file, and a type in `.claude/doc-types.md` or
`~/.claude/doc-types.md` still overrides one here.

---

## Handoff / context note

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

## Run report

- **READER:** a participant on the tracker issue the run was launched from, who did not watch it.
- **GOAL:** know what the run left on the pull request, where and why it stopped, or that HEAD already satisfies the handoff and nothing was built - and what still needs a person, where anything does.
- **ALREADY HAS:** the issue thread and everything already posted to it; where the run opened a pull request, that pull request and its diff, for a reader with repository access.

**Must include**
- The outcome first: the pull request; or the step the run stopped at and what stopped it; or
  the no-change exit, with the evidence that HEAD already satisfied the handoff and nothing was
  built.
- From a `review-handoff` run, every review finding it collected, each with its severity and
  its disposition as `${CLAUDE_PLUGIN_ROOT}/reference/reviewing-run-output.md` "Dispositions"
  sets them. An `implement-handoff` run reviews nothing and reports no findings.
- A review that timed out waiting for an external reviewer, or stopped part-way, said as that
  rather than left silent.
- From a `review-handoff` run, each reply it posted to the requested reviewer's findings and
  each that failed, with its error - or that it posted none.
- What is left for a person to do, and where. Left out, not filled, where there is nothing
  true to state.

**Must not include**
- What the pull request body is for: the approach, what a reviewer should scrutinize, the
  change described again at the level the diff shows.
- A narrative of the run: what was tried, what order things happened in, or which round
  raised a finding where its disposition already says what became of it.
- Commands and their raw output where a one-line result answers the reader.
