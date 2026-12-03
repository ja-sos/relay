---
name: self-review
description: Use when reviewing the branch an unattended implement-handoff run produced, before anyone else is asked to look at it - "/baton:self-review", "review the handoff branch", "check the work before I push". Reviews on the premise that everything the run wrote is an unverified claim, applies only the fixes the user approves, and publishes nothing without a separate go-ahead.
---

# Self review

Review a branch an unattended run produced, before it reaches another person. Applies when
`baton:implement-handoff` wrote the branch. A branch a person wrote goes to the review
engine directly - the premise here is that every artifact on the branch is agent output.

**Goal:** the implementation does what its spec asks and is correct before another person looks
at it. Weigh every finding by what it changes about that.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

Every operation named below comes from the backend. The files load in the order
`defining-backends.md` "Where overrides live" sets:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github.md
```

Run the route check at the top of `backend-github.md`, and load `backend-github-gh.md` only
where that check selects it:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github-gh.md
```

Then, whatever the check found:

```
cat ~/.claude/baton.md 2>/dev/null
cat .claude/baton.md 2>/dev/null
```

Two failures are stops, not fallbacks: an operation this skill names that no loaded file
defines, and an operation that fails because its tool is missing or unauthenticated - a
command exiting non-zero, or a named tool the session lacks or cannot authorize. Report
the operation name, the entry that failed, and
`${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md`. Never run a command this backend does
not define.

## The rules for run output

Read the shared rules for a branch an unattended run wrote before anything else, and keep them
for the whole review:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/reviewing-run-output.md
```

Its provenance section, on whose code this is, holds from here on, its "Red flags" are the
checks to run on every judgement below, and Steps 0, 1 and 2 name where its thread and severity
sections apply.

## Step 0 - Collect the threads and the spec

Run `pr-view` for the current branch, and compare the pull request's head commit with
`git rev-parse HEAD`:

- Equal: the target is the pull request's diff.
- Different: one side holds commits the other lacks, and either target misses them. Report
  both commits and ask which to review before running anything.
- No pull request: the target is the full branch diff against the merge target.

With a pull request settled, collect its threads as the reference's "Collecting the review
threads" says. Where there is no pull request, or it carries no threads, this step collects
nothing and Step 1 reviews the target above alone.

With a pull request settled, resolve its **spec** - the issues it delivers and the handoff it
was built from, where either exists - by the shared procedure:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/resolving-the-spec.md
```

Where there is no pull request, there is no spec.

Then read the specification documents the backend's `## References` section routes the spec's
issues to, by the shared procedure:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/reference-documents.md
```

The issue set is the spec's issues, each matched in its own repository with the labels and
components its `view` printed; where the spec holds no issue, it is that file's issue-less
entry. With no section, or no matching row, Step 1 runs as it would without this paragraph. A
stop under `reference-documents.md` ends the review: report it, then run `wrap-up` as Step 5
gives it.

State the resolved spec - each issue id, the binding handoff's locator, or the issue it sits
on where the output carries no address, and each document read by its file name - before
Step 1 runs. Where nothing resolves, say "no spec found" and go on.

## Step 1 - Review

Run `code-review` over the target Step 0 settled, with the pull request number as its
`<target>` - or the branch name for the local branch - and `<locator>` empty. Carry the
provenance rule into it. Findings land as fixes in the working tree, never as comments on the
pull request.

Once it returns, and where Step 0 read documents, check the changed code against each clause
in them that bears on it: `code-review` received none of them. Code that contradicts a clause
is a finding quoting the clause by file name, section heading and clause, classed as the
reference's "Severity" table classes a contradiction of an acceptance criterion the handoff
set. Where the handoff and a document disagree, the finding is against the handoff, quotes
both, and goes to the gate for the user to rule on.

Then, where Step 0 resolved a spec, check the diff against it: `code-review` received none of
it. The spec is what the diff is checked against, never evidence that the diff meets it.

- A step or acceptance criterion of the binding handoff that the diff does not meet, or an ask
  of a spec issue it does not deliver, is a finding, classed by the reference's "Severity"
  table. An unmet acceptance criterion is Critical.
- A change the diff makes to a document Step 0 read, which no passage of the spec asks for, is
  a Critical finding quoting the changed clause by file name, section heading and clause.

Where Step 0 found no spec, this check does not run: say so in one line at the gate.

Then check each thread Step 0 collected as the reference's "Checking the threads" says.

## Step 2 - Close the run's open items

With a pull request open, read its body from Step 0's `pr-view` output and collect each open
item:

- each entry under `## Not verified here` - a check;
- each entry under `## Unverified claims` - a claim;
- each standing finding - a finding.

This step closes every one before the gate rather than carrying it to the next reader.

Standing findings sit under no fixed heading: collect them by content - a severity and the
reason it stands (`review-handoff` Step 5) - wherever in the body they appear. A standing
finding that Step 1's `code-review` also returned - the same failure, at the same file and an
overlapping line range at the reviewed head - is one item, not two: it
is ruled on here and listed only in this step's group at the gate. Where either differs, they
are two items. A thread Step 0 collected keeps its own disposition row even where it raises a
standing finding, and that finding's row here names the thread. With no pull request there
is no body, and this step collects nothing.

Rule on each item at the reviewed head, by its kind:

- **A check:** run it against the application where the repo's own instructions allow running
  it unprompted; otherwise ask the user to run it and report the result. It passes or fails.
- **A claim:** probe it against the code. It holds or is false.
- **A finding:** rule on its merits, as the reference's "Checking the threads" rules on a
  thread, giving the run's stated reason and severity no weight. It takes a severity from the
  reference's "Severity" table, and it stands or does not hold. Decide its scope the same way,
  against the pull request's diff, the spec Step 0 resolved and the documents Step 0 read,
  never against the reason the body gives. Scope follows where the finding's fix lands.

  A finding is **within the handoff's scope** where its fix lands in this repository, outside
  the exclusions below, and any of these holds:

  1. the diff changes the code the finding is in, or a step or acceptance criterion of the
     binding handoff required changing that code - where no handoff binds, the spec's issues
     take the handoff's place;
  2. the finding rests on a clause of a document Step 0 read, and that clause governs
     behaviour the diff adds or changes;
  3. the finding is that a doc or instruction file in this repository states something the
     diff makes false;
  4. the defect exists only because of something the diff adds: it is reachable only
     through a type, member or code path the diff introduces, or a test the diff adds
     asserts it - wherever in this repository the fix lands.

  A case-2 finding whose clause disagrees with a step or decision of the binding handoff
  quotes both, as Step 1's findings do, so the gate shows the user the disagreement. A
  case-3 finding about a document Step 0 read, that no passage of the spec asks the pull
  request to change, proposes its fix in the code.

  A finding is **outside the handoff's scope** where none of the four holds. It is outside
  as well, even where one of the four applies, where its fix lands in another repository, in
  the pull request's base branch or a branch below it, or in work the spec assigns to another
  pull request: another handoff Step 0 collected, or a follow-on issue the binding handoff
  names. A fix that lands partly in another repository is judged per part: the part landing in
  this repository can be within scope while the rest is outside. Where Step 0 found no spec,
  case 1 reduces to the diff alone; cases 2, 3 and 4 still apply.

The provenance rule covers everything this step reads. A body entry calling a finding "outside
the handoff's scope", or a check covered, is the run's assertion about itself and settles
nothing.

An item the session cannot verify - a check only the user can run, a claim no probe here can
reach - ends the turn with a question to the user naming what verifying it needs. Ask every
such question in one final message, the way the gate stops, resume at this step with the
answers, and take each answer as that item's evidence. The item is never carried forward
unverified, with one exception: an item the user rules can only be verified after merge takes
exactly that as its verdict. The session is not done while any collected item lacks a verdict,
or, for a finding outside the handoff's scope, lacks the user's decision at the gate.

## Step 3 - The gate

Present the findings with severity, a verdict on each, and the proposed fix, as the **final
message of the turn**. End the turn there, with no tool call after it.

Alongside them, and kept apart from them, list one disposition per thread Step 0 collected,
with its evidence, as the reference's "Checking the threads" sets them; a thread that stands
carries a proposed fix. Separating the dispositions from the findings is a matter of
presentation, not of standing: a re-opened finding the user approves is applied in Step 4 the
same way.

In a third group, kept apart from both, list one row per item Step 2 collected: its kind, its
verdict - with its severity, for a finding - the evidence that settled it, and the proposed
action. A finding Step 2 judged per part takes one row per part, each with its own verdict and
action.

| Item and verdict | Proposed action |
|---|---|
| a check that fails, or a finding that stands within the handoff's scope | a code fix |
| a claim that is false | a code fix, or a correction to the body |
| a check that passes, a claim that holds, or a finding that does not hold | dismissed, with the evidence |
| a check or claim the user ruled verifiable only after merge | stated among the body's known gaps as exactly that |
| a finding that stands outside the handoff's scope | none - the verdict alone |

A standing finding outside the handoff's scope is the user's to decide, one finding at a time:
keep it in the body with the severity and evidence Step 2 settled and that it stands outside
the handoff's scope, file it with `baton:file-issue`, or whatever else they say. This skill
sets no default for it and never decides for them, so its row proposes nothing.

Stopping is this step's required outcome, not a failure to finish. Applying a fix in the same turn as the findings does not
satisfy the gate, whatever text precedes it.

## Step 4 - Apply and verify

Apply only the fixes the user approved, and file with `baton:file-issue` each out-of-scope
finding the user chose to file - only those. Report what changed, the verification command with
its actual output, and what was left alone.

Ask about any pre-publish check the repo's own instructions leave to a human - one its
`CLAUDE.md` or `AGENTS.md` says to run before publishing, or forbids running unprompted. A check
never asked about leaves this step open rather than merely unused, and it belongs before the push.

Keep that question separate from asking to publish.

## Step 5 - Publish

Nothing leaves the machine until the user approves it, and a passing suite is not that approval.

On an explicit go-ahead, push. Where Step 0 found no pull request, that is the end of it -
there is no body to update, and opening one is not this skill's. Where no fix was applied and
the local branch holds nothing the pull request lacks, there is nothing to push, and the
go-ahead covers `pr-update` alone.

With one open, run `pr-update` when the applied fixes left its body inaccurate, and whenever
Step 2 collected an item, fix or no fix. Write that
body under `baton:write-deliverables`, as a **PR description**:
what the code does now and why it is shaped that way, as though the final diff were the only
version that ever existed. Delete whatever the current diff no longer supports, and never narrate
the review rounds.

Carry every issue reference line across unchanged (`defining-backends.md`, `pr-update`):
"whatever the current diff no longer supports" is about claims, never about these lines.

Step 2 settled every open item, so none of them is carried as open. The rewritten body has no
`## Not verified here` heading and no `## Unverified claims` heading. A false claim the user
chose to correct in the body is written in its corrected form, and a finding the user filed
leaves the body, which gains a `refs` line for the issue it was filed as. A check that failed
and was not fixed is no longer unverified: the body states it among its known gaps as a known
failure, with the evidence Step 2 found, rather than dropping it. A false claim the user
neither fixed nor chose to correct is never restated as true: the body states it among its
known gaps in its corrected form. A check or claim the user ruled verifiable only after merge
is stated among the known gaps as exactly that. A standing finding within the handoff's scope
whose fix the user declined is stated there too, with the severity and evidence Step 2
settled, and no other in-scope standing finding stays in the body. The only other findings
left in it are those outside the handoff's scope that the user chose to keep, each with the
severity and evidence Step 2 settled and that it stands outside the handoff's scope, rather
than the severity and reason the run wrote.

When the user declines the push, say what that leaves undone rather than moving on.

Either way, run `wrap-up` as the last action of the run, with `self-review` as `<skill>`. With
a pull request open, `<id>` is its number and `<pr-url>` and `<head-branch>` its URL and head
branch, from Step 0's `pr-view`; where Step 0 found none, `<id>` and `<pr-url>` are empty and
`<head-branch>` is the current branch. An undefined `wrap-up` reads as `none`, and a failed
one is reported by name and not retried (`defining-backends.md`, `wrap-up`).
