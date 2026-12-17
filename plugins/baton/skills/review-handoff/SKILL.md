---
name: review-handoff
description: Use only when launched as "/baton:review-handoff <handoff locator> <pr-url>" by an implement-handoff run that has just opened that pull request. Reviews the pull request unattended in a session that did not write it, pushes the fixes it can settle, records the rest, and reports through the tracker. A person reviewing a branch themselves wants self-review instead.
---

# Review handoff

Review the pull request an unattended `baton:implement-handoff` run opened, in a session whose
context did not write it, and leave it in the state a person should first see it in: the
findings this run can settle fixed and pushed, the ones it cannot settle recorded, the body
true to the final diff, and every issue the handoff names told what happened.

The arguments are the handoff locator, the pull request URL, and an optional
`launcher=<name>` - in that order, separated by spaces. Everything else comes from the
handoff `fetch-handoff` resolves the locator to, and from the pull request itself.

Nobody is watching. Ask no questions - `AskUserQuestion` has no one to answer it. Nothing
reaches the user except the push, the pull request body, the replies Step 6 posts to the
requested reviewer's findings, and the Run report `reviewed` or `stopped` posts.

**Goal:** when a person first opens the pull request, it does what its spec asks, and what this
run could not settle is stated rather than hidden.

The steps below serve this goal. Where following a step as written would work against it,
nobody is here to rule: take the course that serves the goal, and name the step, the conflict
and what this run did in the pull request body, or in the Run report where the run stops. This
never permits an action "What this run may do unasked" lists as a stop, and never turns a stop
into a judgement call.

Every operation named below comes from the backend, its files loaded in the order
`${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md` "Where overrides live" sets. Load the
shipped file and run the route check at its top:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github.md
```

Load `backend-github-gh.md` only where that check selects it:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github-gh.md
```

Then the project's own files, the rule for every call this skill makes once per issue -
`reviewed` and `stopped` - and the rule for a check that fails:

```
cat ~/.claude/baton.md 2>/dev/null
cat .claude/baton.md 2>/dev/null
cat ${CLAUDE_PLUGIN_ROOT}/reference/per-issue-calls.md
cat ${CLAUDE_PLUGIN_ROOT}/reference/fixing-check-failures.md
```

Two failures are stops, not fallbacks: an operation this skill names that no loaded file
defines, and an operation that fails because its tool is missing or unauthenticated - a
command exiting non-zero, or a named tool the session lacks or cannot authorize. Report
the operation name, the entry that failed, and
`${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md`. Never run a command this backend does
not define.

## Where the opening turn came from

Three things in the opening turn bind: the handoff locator, the pull request URL, and
`launcher=<name>` where it is present. A turn with no `launcher=` was started by hand, and reads
as `launcher=local`. Anything else the turn carries has the authority of the handoff section it
was copied from, and an optional section stays optional however the turn phrases it.

`launcher=` records which `## Launcher` entry started this run, and the Run report names it.
It chooses nothing here.

## The rules for run output

Load the shared rules for a branch an unattended run wrote, before anything else:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/reviewing-run-output.md
```

Its provenance section holds for the whole run, and goes into every subagent prompt the run
dispatches. Its "Red flags" are the checks to run on every judgement below, and Step 3 names
where its two thread sections apply. Where it speaks of what a person says in the session,
nobody here says anything: the diff and the code around it are the only evidence this run
has.

That file is read, never `baton:self-review` invoked.

## What this run may do unasked

These need no confirmation:

- `git add`, `git commit`, and `git push origin HEAD:<head ref>` to the pull request's head
  branch, which Step 1 reads off the pull request.
- `EnterWorktree` at Step 2, and `ExitWorktree` at Step 6 - `remove` with
  `discard_changes: true` once that step's checks pass, `keep` otherwise.
- `request-reviewer` on that pull request, once, at Step 3.
- `pr-update` on that pull request.
- `thread-reply` on each review thread of that pull request whose first comment the reviewer
  `request-reviewer` named wrote, and one `pr-comment` on that pull request answering that
  reviewer's findings from `review-bodies` and `pr-comments` - both at Step 6, and only where
  that reviewer left findings.
- `reviewed` and `stopped` on **each issue the header names**, one call per issue.
- Dispatching the subagents its review needs - Step 4's claim audit, and a reviewer an
  `agent:` entry in `code-review` names. They read and report; nothing they return reaches the
  tracker or the forge except through a step above.
- Starting and stopping the processes a run check needs - the application, a browser, a
  driver - under the backend's `## Run checks` rules, in Step 4 and in its audit.
- Driving the desktop - running a `(desktop)` command, and checking or re-reading a
  `(desktop)` item - where this run may drive it (`defining-backends.md`, `## Host`).

Everything else is a stop rather than a judgement call:

- Force-push, in any form - `--force`, `--force-with-lease`, a `+` refspec.
- Pushing to any branch but the pull request's head branch.
- Merging the pull request, marking a draft ready, closing it, or adding a reviewer beyond what
  `request-reviewer` names.
- Writing to a review thread or a pull request comment, except the replies to the requested
  reviewer's findings listed above. A thread anyone else opened gets no reply.
- `started` or `published` on any issue.

Those are actions. A judgement this run can make on the evidence - whether a finding holds,
which fix the code supports - is one it must make rather than end the turn over.

This clears the policy, not the harness: a repo whose permission list omits a command still
prompts for it.

## Step 1 - Load

Run `fetch-handoff` on the locator, deriving `<id>` and `<comment-id>` as the backend's notes on
`fetch-handoff` say. Read the header as `implement-handoff` Step 1 does, including its stop on
`issue` and `closes` lists of different lengths. Then load the reference file for each header
line that needs one, from `${CLAUDE_PLUGIN_ROOT}/reference/`, and apply it as the file itself
says. Where a loaded file and a step here differ, the file wins:

| Where the header carries | Load |
|---|---|
| a `pr-base` line or a `next` line | `stacked-handoff.md` |
| an `assets` line | `handoff-assets.md` |
| more than one entry on its `issue` line | `bundled-issues.md` |

A fetched comment carrying the handoff marker but **no fenced header** is a pointer, not a
handoff, and is a stop naming the issue and locator the pointer carries.

Each operation's `<owner>` and `<repo>` follow what it addresses, per the placeholder table in
`defining-backends.md` `## Operations`.

Run `verify-checkout`; its answer must equal the header's `repo`, or the run stops.

Take the pull request number from the URL - its last path segment - and run `pr-view` with it as
`<id>`. Keep, for the whole run:

- the **head ref**, the branch the pull request merges from;
- the **reviewed head**, the commit that branch pointed at when `pr-view` answered;
- the current body, which Step 5 rewrites from.

Three answers are stops: a pull request that is not open, one whose head repository is not
`origin`'s - its owner differing from `<head-owner>`, ignoring case - since this run pushes to
`origin` alone, and a URL naming a repository other than `verify-checkout`'s answer.

Then resolve, against the loaded backend files and before `EnterWorktree`, every operation this
run calls: `review-threads`, `code-review`, `verify`, `request-reviewer`, `review-wait`,
`review-list`, `review-bodies`, `pr-comments`, `thread-reply`, `pr-comment`, `pr-update`,
`reviewed` and `stopped`. `review-wait`, `review-list`, `review-bodies`, `pr-comments`,
`thread-reply` and `pr-comment` need resolving only where `request-reviewer` is not `none`;
where it is `none`, `thread-reply` and `pr-comment` are not resolved and no reply is posted.
Find the subagent dispatch tool - `Agent` in some harness builds, `Task` in others - in this
session's tools. Any of these missing is a stop here.

## Step 2 - Worktree

A turn resuming from a stop skips this whole step: it is still in the worktree this step
set up, on the review branch, and the work it holds is the run's own. It shows as a session in
a worktree - a differing pair from the first line below - whose directory is one this step
names, `.claude/worktrees/<issue>-review-<6 hex>`, and whose HEAD already carries the reviewed
head, the third line exiting zero:

```
git rev-parse --path-format=absolute --git-dir --git-common-dir
git rev-parse --show-toplevel
git merge-base --is-ancestor <reviewed head> HEAD
```

All three are needed: a person's own linked worktree can carry the reviewed head too.

Any other differing pair is a session a launcher started in a worktree of its own: skip
`EnterWorktree` alone and run the rest of this step there.
Otherwise give the run a worktree of its own. Call `EnterWorktree` with a `name` of
`<issue>-review-<6 hex>`, where `<issue>` is the primary issue and the six characters are what
`od -An -N3 -tx1 /dev/urandom | tr -d ' \n'` prints. Then, before the first edit:

```
git status --porcelain --untracked-files=no
git fetch origin <head ref>:refs/remotes/origin/<head ref>
git rev-parse origin/<head ref>
```

The first must print nothing, or the run stops. The third must print the reviewed head;
anything else is a stop. Then put the worktree's branch on that commit:

```
git reset --hard <reviewed head>
git branch --show-current
```

Keep the branch the second line prints as the **review branch**. It is never pushed under its
own name; Step 5 pushes its commits to the head ref.

## Step 3 - Review loop

### The external reviewer

Where `request-reviewer` is not `none`, start the external review first:

1. Run `review-list` and `pr-comments`, and keep their combined output.
2. Run `request-reviewer` with the pull request number as `<id>`, and record `date +%s` as the
   wait's start.

Then run the first `code-review` round below. Its output does not wait on the reviewer.

A turn resuming from a stop after item 2 ran runs neither item again: it keeps the copy and
the start it recorded.

### The first round

Run `code-review` with the pull request number as `<target>` and the handoff locator as
`<locator>`.

Where `request-reviewer` is not `none`, wait out what remains of the wait once that call
returns: until a successful run of `review-list` and `pr-comments` returns output different from
the kept copy, or until `review-wait` minutes have passed since the wait's start, capped at 60
(`defining-backends.md`, `## Operations`). The wait takes one of two forms, picked by how this
backend defines `review-list` and `pr-comments`:

- **Both a single shell command.** Run a POSIX `sh` loop through Bash with
  `run_in_background`: it runs both every 30 seconds and exits when the output differs or when
  the wait runs out, counted in iterations so it needs no `timeout` binary.
- **Anything else** - a `tool:` entry, a nested list, an `op:`. Run `sleep 60` through Bash with
  `run_in_background`. On its notification run both operations in their defined form and
  compare with the kept copy: output that differs goes to the check below, output that matches
  sleeps again. The wait runs out when `date +%s` exceeds the start by the wait's minutes times
  60, however many sleeps that took.

A foreground `sleep` is neither form - the harness blocks a standalone one. `Monitor` does the
first form's job where the backend allows that tool, with `timeout_ms` set to what remains of the
wait in milliseconds, but it stays armed to its timeout after the event that matters, so the loop
is the default.

When the new output holds no review by the reviewer `request-reviewer` named, keep it as the
copy and wait again for what is left. Before taking the timeout - including where the first
round outlasted the whole wait - run `review-list` and `pr-comments` once more and compare with
the kept copy. On timeout, carry on: the Run report says the reviewer
was requested and no review arrived. A review arriving later is `baton:address-review`'s.

Then collect the pull request's threads as the reference's "Collecting the review threads"
says - after the review arrived or the wait ran out, where a reviewer was requested. Check each
collected thread as the reference's "Checking the threads" says: a thread whose finding stands
joins the round's findings, and every thread keeps its own disposition for the Run report.
Where a reviewer was requested, run `review-bodies` and `pr-comments` as well: each finding the
reviewer `request-reviewer` named wrote there joins the round's findings, ruled on its merits.
Classify every finding against the reference's "Severity" section.

### The loop

Each round runs over its findings - those its `code-review` call returned, and in the first
round the threads whose findings stand:

1. Apply every Critical and Important finding the run can fix. Apply a Minor one only where
   the fix is smaller than the paragraph explaining why it was left.
2. Run the handoff's commands. A failure is fixed and the commands re-run, at every turn of
   the loop, as `${CLAUDE_PLUGIN_ROOT}/reference/fixing-check-failures.md` bounds it; what that
   file makes a stop is one. A `(desktop)` command runs only where this run may drive the
   desktop, and is skipped otherwise, as `implement-handoff` Step 3 sets out. `verify` waits
   for Step 4.
3. Where this round's findings hold no Critical one, or this is the third round: commit what
   items 1 and 2 applied, on the review branch, and end the loop. Those last fixes go unreviewed, and
   the Run report says so.
4. Otherwise run `code-review` again, with an empty `<target>` and an empty `<locator>`, while
   this round's fixes are still uncommitted and every file they created is marked with
   `git add -N`: it reviews those fixes alone, and an entry that checks acceptance criteria
   checked them against the whole change in the first round. Once it returns, commit them on
   the review branch. Its findings are the next round's.

Never commit a round's fixes before item 4's `code-review` returns: an empty `<target>` is the
working tree, and a committed tree hands the review an empty diff.

A round whose item 1 applies nothing ends the loop there, skipping items 2 to 4: there is
nothing for another round to review. A run whose loop applied nothing at all has nothing to
push: Step 4's checks and Step 5's push are skipped, and Steps 4 and 5 say what still runs for
the findings it left standing.

A finding the run cannot fix is one whose fix falls outside the handoff's scope, contradicts a
decision the handoff recorded, or needs an answer nobody here can give. Say which. A finding in
code the pull request's own diff does not change is outside the handoff's scope,
unless the defect exists only because of something the diff adds: a type, member or code path
it introduces, or a test it adds that asserts the defect, and its fix lands in this
repository, outside the pull request's base branch or a branch below it. Each finding, from
`code-review` or from a thread, ends with one of the dispositions in the reference's
"Dispositions" section, applied on the review branch.

A finding the run cannot decide is `unresolved`, never dropped. Keep every round's findings,
with severity and disposition: the Run report names all of them, applied ones included.

## Step 4 - Verify and audit

The checks below are skipped where the loop applied nothing, and the audit wherever Step 5
writes no body - a loop that applied nothing and left no finding standing.

Over the tip of the review branch, with nothing uncommitted, run `verify`, commit on the review
branch any file it rewrote, then run the handoff's commands, skipping a `(desktop)` command
where this run may not drive the desktop (`implement-handoff` Step 3). A failure is fixed and
the sequence
re-run from `verify`, as `${CLAUDE_PLUGIN_ROOT}/reference/fixing-check-failures.md` bounds it;
what that file makes a stop is one. The push in
Step 5 never carries a tree these checks did not pass on.

**Run checks.** Once those pass, and only where `defining-backends.md`, `## Run checks`, lets
this run execute them - its `launcher=` value in the `launchers` list **and** a `run-checks`
line in the header - run the handoff's whole "Not verified here" list over that same tip: every
item the handoff wrote, not only those the pull request body still lists. Run them in this
session, through Claude Code's `run` skill with the section's `driver`, reading the state each
item names, on the ports `implement-handoff` Step 3 sets out, and stop every process they
started. A `(desktop)` item runs only where this run may drive the desktop
(`defining-backends.md`, `## Host`), and otherwise stays for a person. They are skipped
wherever the checks above are skipped.

**A run check is not a check failure here either**: a failing or undrivable item never enters
`fixing-check-failures.md` and never stops the run. Step 5 places each result. An item that
passed in `implement-handoff` and fails here returns under `## Not verified here` with what this
run observed.

Then dispatch a fresh subagent with the dispatch tool Step 1 found, and give it the instruction
to run `baton:claim-audit` - naming the **resolved absolute path** of
`${CLAUDE_PLUGIN_ROOT}/skills/claim-audit/SKILL.md`, expanded here, since the dispatched agent's
shell does not carry this session's environment - and every claim Step 5's body will add or
change: what the fixes do, what the checks returned, each finding left standing and why.
Carry the provenance rule into the prompt as well. Each run-check reading is a claim, and the
auditor takes it again itself, on the ports this session's checks used, as `implement-handoff`
Step 4 sets out - told whether this run may drive the desktop, so that a `(desktop)` reading is
retaken under the same rule; a reading it cannot take again is LABELLED unverified.

The audit's verdict decides what the body may say, by the verdict table in `implement-handoff`
Step 4. A dispatch that fails is a stop.

## Step 5 - Push and update the pull request

Skipped where the loop applied nothing and left no finding standing: the body then describes
the diff as it stands, and nothing on the pull request changes. Where it applied nothing but
left findings standing, the push is skipped and `pr-update` still runs, so a person opening
the pull request sees them.

Check `origin` once more, immediately before the push - or before `pr-update`, where there is
no push:

```
git fetch origin <head ref>:refs/remotes/origin/<head ref>
git rev-parse origin/<head ref>
```

Anything but the reviewed head is a stop: another push landed while this review ran. Then,
where the loop applied fixes:

```
git push origin HEAD:<head ref>
```

Never with force. A rejected push is a stop too.

Then run `pr-update` with the pull request number as `<id>` and a body written on
`baton:write-deliverables`' short path, as a **PR description**, to a file in the scratchpad
directory. Start from the body Step 1 read, and make it describe what the code does now, as
though the final diff were the only version that ever existed: delete what the diff no longer
supports, state each claim Step 4's audit ruled on in the form its verdict gave, and never
narrate the review.

Carry every issue reference line across unchanged (`defining-backends.md`, `pr-update`): "what
the diff no longer supports" is about claims, never about these lines. Add each claim Step 4's
audit labelled under `## Unverified claims`, writing the heading where it is absent - a
run-check reading excepted, which goes where `implement-handoff` Step 5 places it.

Where Step 4 ran run checks, place every item of the handoff's "Not verified here" list by
its result here, as `implement-handoff` Step 5 places them: a reading that passed and that the
audit ACCEPTED is stated in the body and the item leaves `## Not verified here`; a failing or
undrivable item stays there, or returns there, with what this run observed.

Where Step 4 ran the handoff's commands, each `(desktop)` command it skipped stands under
`## Not verified here` with each criterion it alone proves, and one that passed leaves it.

The heading is removed where neither an item nor a skipped command stays, and written where one
returns to a body without it.

Where the loop applied fixes and Step 4 ran no run checks, every item whose earlier reading
took it off `## Not verified here` returns there, beside that reading and the note that it was
taken at the reviewed head, `<sha>`. The body states no such reading as current.

The findings this run left standing - deferred or unresolved, with severity and reason - go in
the body too, and a standing finding the body already listed leaves it only where a fix here
resolved it.

## Step 6 - Report

Remove the worktree first, and only once `origin` holds everything in it:

```
git status --porcelain
git fetch origin <head ref>:refs/remotes/origin/<head ref>
git rev-parse HEAD
git rev-parse origin/<head ref>
```

No output from the first and two equal revisions from the last two: call `ExitWorktree` with
`action: "remove"` and `discard_changes: true`. Either failing: call `ExitWorktree` with
`action: "keep"`, and the Run report names `.claude/worktrees/<name>` and which check failed.
Where a launcher started the session in a worktree of its own - Step 2 skipped `EnterWorktree`
alone - the call is `keep` and nothing further is asked: that worktree is the launcher's to
remove.

**Replies to the requested reviewer.** Then answer the reviewer `request-reviewer` named, before `reviewed` and before any `next`
launch `stacked-handoff.md` adds to this step. This runs only where `request-reviewer` is not
`none` and that reviewer's review arrived within Step 3's wait and left at least one finding: a
wait that timed out posts nothing, and a review arriving later is `baton:address-review`'s. It
runs whether or not Step 5 did - a reviewer whose every finding was rejected is still owed the
rejections.

The reviewer's login is the author login on the review Step 3's wait took as that reviewer's
arrival - a review in `review-list` that the copy kept before `request-reviewer` ran does not
hold. Where the reviews that arrived during the wait carry more than one author and none can be
told to be that reviewer's, post no reply and say so in the Run report. A login matches the
reviewer's where the two are equal ignoring case, once a trailing `[bot]` is removed from each.
A thread whose first comment's author is `unknown` matches nothing, and the Run report names
each such thread as unanswered for that reason.

- **Each thread whose first comment's author matches** gets exactly one `thread-reply`, with
  the pull request number as `<id>` and the first comment's id, as "Collecting the review
  threads" recorded it, as `<comment-id>`. A thread whose finding stood takes the finding's
  disposition from the reference's "Dispositions": `applied` names the commit among those Step 5
  pushed that carries that fix, and
  `rejected`, `deferred` and `unresolved` give the reason that disposition carries. A thread
  whose finding did not stand takes its thread disposition from "Checking the threads", with
  the evidence that settled it.
- **That reviewer's findings from `review-bodies` and `pr-comments`** get one `pr-comment`
  between them, with the pull request number as `<id>`, each finding with its disposition and
  that disposition's evidence as above. Where that reviewer left none there, no `pr-comment`
  is posted.

Each reply is its own file in the scratchpad directory, written on `baton:write-deliverables`'
short path as a **Review reply**, in the form the backend's entry reads it - a JSON payload
where the backend's notes say so. No reply carries a marker.

**A failed reply is not a stop**, an exception to the stop rule at the top of this skill: record
the operation, the thread or comment it answered and the error, go on to the next reply, then to
`reviewed`. By here the push and the body have landed, and a stop would only turn `reviewed`
into `stopped`. An undefined `thread-reply` or `pr-comment` is still a stop, at Step 1.

Then run `reviewed` on each issue the header names, as `per-issue-calls.md` walks it, each with
that issue's id as `<id>`, the pull request URL as `<pr-url>`, and the same one file as
`<path>`, written on `baton:write-deliverables`' short path as a **Run report**. It says:

- the pull request URL, its head ref, and the `launcher=` value this run received;
- the commit this run pushed, or that it pushed nothing because no fix was applied;
- how the handoff's commands and `verify` came out over the pushed tip, or that they did not run
  because nothing was pushed;
- whether an external reviewer was requested, and whether a review arrived or the wait ran
  out - or that `request-reviewer` is `none`;
- each reply posted to the requested reviewer's findings, and each that failed with its error -
  or that none was posted, and why;
- every finding every round collected, each with its severity and its disposition, and every
  thread with its disposition and the evidence that settled it;
- each check failure, in the loop or in Step 4, and the fix applied for it, as
  `fixing-check-failures.md` records them;
- that the loop's last fixes went unreviewed, where its last round applied any, and so did any
  file `verify` rewrote in Step 4 and every check fix no later round covered, as
  `fixing-check-failures.md` sets that;
- whether run checks ran over the tip, and where they did not, why;
- whether the pull request body carries `## Not verified here` or `## Unverified claims`,
  pointing to each heading present without repeating its entries;
- after a `keep`, the worktree path and which check failed.

**A Run report from this run never carries `<!-- claude-handoff -->`, not even quoted.** It
opens with the final-report marker for `reviewed`, and a Stopping file with the one for
`stopped` (`per-issue-calls.md`).

The findings, their dispositions, the thread dispositions, the check failures with their fixes,
the external review's outcome and the replies posted or failed are required content whatever
contract **Run report** resolves to.

## Stopping

Every stop takes one of two shapes, set by whether this run has changed the pull request - by
Step 5's push, by a `pr-update` where nothing was pushed, or by a reply Step 6 posted. Both write one file on
`baton:write-deliverables`' short path as a **Run report**, carrying no handoff marker, and run
`stopped` with it on each issue the header names, as `per-issue-calls.md` walks it - never
`reviewed`.

- Before that: push nothing and leave the pull request as it was. The file names the step,
  what stopped it, and the pull request URL.
- After it, in `pr-update` or Step 6: push nothing further. The file says what is on the pull
  request - the fixes and the commit that carries them, the rewritten body, the replies posted,
  or any of these together - then the
  step and what stopped it. A stop in `pr-update` after a push leaves a body describing the diff
  before those fixes, and the file says so.

**The file carries the review as far as it got.** Every finding judged so far takes its
disposition, and every finding collected but never judged is unresolved, with "run stopped" as
what blocks the call. A fix not on `origin` is not applied, whether uncommitted or committed on
the review branch: mark it unresolved with what stopped the run. A stop before Step 3 has
collected no findings and says nothing about them. It also names each check failure and each
fix attempt made so far, as `fixing-check-failures.md` records them, and whether `origin` holds
each fix. A stop before Step 6's replies says no reply was posted; a stop after they began names
each reply that posted. This is required content under any contract, the same as Step 6's.

No stop calls `ExitWorktree`. The file names `.claude/worktrees/<name>` and the review branch
wherever the worktree still stands: whatever was not pushed is in that directory.

Then end the turn.

## Done

Report the pull request URL, the head ref, the commit pushed or that nothing was, how the
handoff's commands and `verify` came out, and whether an external review arrived - or the
blocker, the step it stopped at, and whether the push had run. Name every issue the header
carried and whether `reviewed` or `stopped` reached it.
