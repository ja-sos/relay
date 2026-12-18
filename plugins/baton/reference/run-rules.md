# Run rules

`implement-handoff` and `review-handoff` load this file before Step 1. It sets what an
unattended run may do, and the rules both runs follow for run checks, the claim audit, check
failures and the calls they make once per issue.

## What a run may do unasked

### implement-handoff

The steps named here are `implement-handoff`'s.

These need no confirmation:

- `git add`, `git commit` and `git push -u origin <branch>` on the branch the handoff names,
  or on the name Step 2 substitutes where that branch already exists.
- `EnterWorktree` at Step 2, and `ExitWorktree` at Step 6 or at Step 2's no-change exit -
  `remove` with `discard_changes: true` once that step's checks pass, `keep` otherwise.
- `pr-create` on that branch; `started`, `published` and `stopped` on **each issue the header
  names**, one call per issue.
- The `## Launcher` entry `launcher=` names, run once at Step 6 to start
  `/baton:review-handoff <locator> <pr-url>` on the pull request Step 5 opened.
- Dispatching the subagents this run needs - Step 3's run-check subagent, Step 4's claim
  audit, and that same audit over Step 2's no-change evidence. They read and report; nothing
  they return reaches the tracker or the forge except through a step above.
- Starting and stopping the processes a run check needs - the application, a browser, a
  driver - under the backend's `## Run checks` rules, in Step 3 and in Step 4's audit.
- Driving the desktop - running a `(desktop)` command, and checking or re-reading a
  `(desktop)` item - where this run may drive it (`run-config.md`, `## Host`).
- Deviating from the handoff's approach where the code contradicts it, so long as Step 5's
  body names the deviation.

Everything else is a stop rather than a judgement call:

- Force-push, in any form.
- Pushing to the default branch, or to any branch the handoff does not name.
- Merging the pull request, marking a draft ready, or adding a reviewer.

Those are actions. A judgement this run can make on the evidence - which approach the code
supports - is one it must make rather than end the turn over.

This clears the policy, not the harness: a repo whose permission list omits a command still
prompts for it.

### review-handoff

The steps named here are `review-handoff`'s.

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
  `(desktop)` item - where this run may drive it (`run-config.md`, `## Host`).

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

## Run checks

### In implement-handoff

The steps named here are `implement-handoff`'s.

Where the handoff has a "Not verified here" list, run checks follow once both of Step 3's
checks pass - but only where `run-config.md`, `## Run checks`, lets this run execute them: its
`launcher=` value is in the backend's `## Run checks` `launchers` list **and** the header
carries a `run-checks` line. Otherwise no run check runs; every item stays for a person.

Dispatch a fresh subagent with the dispatch tool Step 2 found - one whose context did not write
this code, as Step 4's is - and give it:

- the worktree's absolute path, and the handoff's "Not verified here" items, each as written;
- the loaded `## Run checks` section, whole, and the `isolation` line of the `## Launcher`
  entry `launcher=` names;
- whether this run may drive the desktop, by `run-config.md`, `## Host`;
- the ports to use: the `run-checks` line's range where that line names this run's launcher,
  and free ports picked by the shared-host rules where it names another (`run-config.md`
  says why);
- the instruction to drive each item through Claude Code's `run` skill with the `driver` the
  section names, to read the state the item names rather than describe a screenshot, and to
  stop every process it started before it returns;
- the instruction to report each item as PASSED, FAILED or NOT RUN, with the reading it took -
  the command or script and its output - and the ports it used, or, for NOT RUN, why the item
  could not be driven.

A `(desktop)` item goes to the subagent only where this run may drive the desktop; otherwise
it stays for a person.

**A run check is not a check failure.** A FAILED or NOT RUN item never enters
"Check failures", spends no fix attempt, never stops the run and never holds back the
commit. Step 5 places each result. A dispatch that fails here is reported in the body and the
Run report and leaves every item for a person; it is no stop either.

### In review-handoff

The steps named here are `review-handoff`'s.

**Run checks.** Once Step 4's checks pass, and only where `run-config.md`, `## Run checks`, lets
this run execute them - its `launcher=` value in the `launchers` list **and** a `run-checks` line in
the header - run the handoff's whole "Not verified here" list over the tip those checks passed on:
every item the handoff wrote, not only those the pull request body still lists. Run them in this
session, through Claude Code's `run` skill with the section's `driver`, reading the state each item
names, on the ports "In implement-handoff" sets out, and stop every process they started. A
`(desktop)` item runs only where this run may drive the desktop (`run-config.md`, `## Host`), and
otherwise stays for a person. They are skipped wherever Step 4 skips its checks: where the loop
applied nothing.

**A run check is not a check failure here either**: a failing or undrivable item never enters
"Check failures" and never stops the run. Step 5 places each result. An item that
passed in `implement-handoff` and fails here returns under `## Not verified here` with what this
run observed.

### Placing run-check results

The pull request body places each item of the handoff's "Not verified here" list by what the
run checks found. An item whose reading passed and that the claim audit ACCEPTED leaves
`## Not verified here`, and the body states its reading - what was read and what it showed.
Every other item stays under `## Not verified here` as the handoff wrote it: one that failed
or could not be driven with what the run observed beside it, one whose passing reading the
audit did not accept with the audit's verdict and the auditor's own reading beside it, and
one no run check reached -
checks that did not run, a `(desktop)` item this run could not drive - as it stands. That
heading holds only the handoff's items and the `(desktop)` commands the run skipped.

## The claim audit

Dispatch a fresh subagent with the dispatch tool the skill found - one whose context did not
write this code - and give it:

- the instruction to run the `track:claim-audit` skill;
- every claim the skill's step names, quoted as it will appear in the body.

Each reading the run checks reported is a claim too, and gets no exemption. `claim-audit`
accepts only evidence from its own session, so tell the auditor to **take each reading again
itself**, under the same `## Run checks` rules and on the ports the run checks used, and
to stop every process it started. Tell it too whether this run may drive the desktop, so that
it retakes a `(desktop)` reading under the same rule. A reading the auditor cannot take again
is LABELLED unverified.
"Placing run-check results" places each run-check reading's verdict with its item, not by the
table below.

The audit's verdict on each claim decides what the body may say:

| Verdict | In the body |
|---|---|
| ACCEPTED | stated as it stands |
| CORRECTED | rewritten to the corrected form |
| RETRACTED | left out |
| LABELLED unverified | moved under the body's `## Unverified claims` heading |

A dispatch that fails here is a stop. Writing the body without the audit is not the fallback.

## Check failures

What a run does when one of its check sequences fails: fix the failure, re-run the sequence, and
stop only where this section says.

### The check sequences

Each sequence restarts from its own first step:

| Site | The sequence, in order | Restarts from |
|---|---|---|
| `review-handoff` loop item 2 | the handoff's commands | the handoff's first command |
| `review-handoff` Step 4 | `verify`, commit any file it rewrote, then the handoff's commands | `verify` |
| `implement-handoff` Step 3 | the handoff's commands, then `verify` | the handoff's first command, or `verify` where the handoff names no commands |

### The bound

A failing sequence gets **3 fix attempts each time it runs**. One attempt is one fix plus one
re-run of the whole sequence from its first step - never from the step that failed, so a
sequence that rewrites files sees every fix before its checks do. Where the third re-run fails,
the run stops.

The count starts again each time the site runs: each round of `review-handoff`'s loop reaches
item 2 with 3 attempts of its own.

### The stops

These hold whatever attempts remain. Each is a stop at the site, under the skill's own
Stopping section:

1. A failure that also occurs at `<merge base>` (below), such as a test already failing on the
   base. Where the failure itself does not settle that, run the failing check once in a
   detached worktree at `<merge base>` - `git worktree add --detach <path> <merge base>` - and
   remove it afterwards with `git worktree remove <path>`.
2. A fix that would edit a file outside the branch's diff.
3. A fix that would edit a failing test's assertions to match the code. That holds for a test
   this run wrote as much as for one already on the branch: a test `implement-handoff` wrote
   in Step 3 failing on its own assertion is a stop.
4. A failure for which the run finds no fix within those limits.

Where a failure is reported - in a file inside the branch's diff, in one outside it, or in no
file at all, as with a command printing the wrong output or exiting non-zero with no location -
does not decide whether it is fixed. A failure the branch's change caused in an unchanged test
file is fixed in the changed files, and stops 2 to 4 bound every fix alike.

### The branch's diff

The file list the last two of these commands print together, run in the worktree:

```
[ "$(git rev-parse --is-shallow-repository)" = false ] || git fetch --unshallow origin
git merge-base HEAD <branch point>
git diff --name-only <merge base>
git ls-files --others --exclude-standard
```

The first line deepens a shallow clone, whose history may stop short of `<branch point>`: there
`git merge-base` finds no such commit and exits non-zero.

`<merge base>` is the commit the `git merge-base` command prints. Run it on its own line,
never inside `$(...)`: a substitution drops its exit status, and `git diff --name-only` with no
revision exits zero.

`<branch point>` is the header's `base`, or `origin/<pr-base>` where the header carries
`pr-base`. Where it is `origin/<pr-base>`, fetch it first, naming both sides of the refspec:

```
git fetch origin <pr-base>:refs/remotes/origin/<pr-base>
```

Any of these commands exiting non-zero is a stop. In `review-handoff` this set covers the pull
request's own changes and the review's fixes alike.

### Where each site's fixes go

- **`review-handoff` loop item 2:** uncommitted, with the round's other fixes. Item 3 or item 4
  commits them with the rest.
- **`review-handoff` Step 4:** committed on the review branch before each re-run, since the
  sequence runs with nothing uncommitted.
- **`implement-handoff` Step 3:** uncommitted until both checks pass.

### What the run records

For each attempt, keep three things for the Run report, or for the Stopping file where the run
stops:

- the check that failed;
- the failure's first error line;
- the files the fix edited.

### Review status of a fix

- **`review-handoff`:** a fix made at loop item 2 of a round that goes on to item 4 counts as
  reviewed, since item 4 reviews the uncommitted tree that holds it. The Run report marks as
  unreviewed the check fixes no later round covered: every fix Step 4 made, and every fix item
  2 made in the round that ended the loop.
- **`implement-handoff`:** marks none of its check fixes unreviewed. Its Run report still names
  each failure and the fix applied for it.

## Per-issue calls

Every tracker call the runs make once per issue: `started`, `published`, `reviewed` and
`stopped`.

### Reports

`published`, `reviewed` and `stopped` each carry a Run report. Running one on an issue is two
calls, in this order:

1. `comment`, with that issue as `<id>` and the report as `<path>`.
2. The backend's entry of that name, with the same `<id>` and `<path>`, and `<pr-url>` for
   `published` and `reviewed`. An entry set to `none` skips this call alone.

A failure of either call is that operation's failure in the walk below. Where the `comment` of a
`stopped` fails, report the stop in the session only.

### The walk

Run the operation **once per issue the header's `issue` line names, in header order**. Each
call takes one issue as its `<id>`, never the list.

Where a call fails, the run stops on it. The report names the operation, the issue it failed
on, and every issue after that one in the list as **not reached**.

`started` runs again from the first issue when a run resumes after a part-way failure, so an
entry for it must be harmless to repeat, or `none`.

### The final-report marker

Every Run report sent through `reviewed` or `stopped` opens with a marker naming that
operation, as its first line:

```
<!-- claude-run-report: reviewed -->
<!-- claude-run-report: stopped -->
```

Its second line is the handoff locator the run opened with, as written in its opening turn:

```
<!-- claude-run-report: reviewed -->
<handoff locator>
```

That covers every `stopped` call: a stop, and `implement-handoff`'s no-change exit, which
finishes its handoff as surely as a review does. `published` carries no marker. The handoff
stays live after it until a `reviewed` or a `stopped` names its locator - from the reviewer the
run launched, or, where `implement-handoff` Step 6 held that launch back or the launch failed,
from a `review-handoff` a person starts on the pull request.

The marker is how `investigate-issue` tells a finished handoff from a live one: a handoff is
finished where a comment opening with the marker names its locator on the second line. A
comment naming another locator says nothing about it, so a report from one stack layer, or
from a run on an earlier handoff for the same issue, never finishes another. The marker is not
the handoff marker, which a Run report still never carries, not even quoted.

### `stopped`

A stop runs `stopped` over the walk above, every call with the same one file: every issue the
run took on hears that it stopped, not just the primary.

A `stopped` that itself fails part-way through the list ends the run there, with the report the
walk gives. Nothing retries it.

A stop inside a `published` or `reviewed` sequence skips the issues that sequence already
reached. Run `stopped` on the issue that sequence failed on and on every one after it, and let
the file name the ones that did get their `published` or `reviewed`.

Two early stops walk a shorter list, or none:

- The stop on an `issue` and `closes` pair of different lengths has a list - `issue` parsed,
  and only the pairing did not. Run `stopped` on every entry of `issue`.
- A stop earlier than that runs `stopped` on the primary alone where only that parsed, and on
  nothing where `view-comment` itself failed on the handoff. The report says which issues went
  unnamed.
