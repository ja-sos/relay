---
name: investigate-issue
description: Use when a tracker issue needs a cause and an approach before any code is written - taking an issue off the backlog, "investigate #12", an invocation naming no issue at all, or checking whether a filed finding still holds. Verifies the finding at current HEAD, names the cause, reads the specification documents the backend routes the issue to, picks an approach against the issue's constraints and those documents, records it as a handoff on the issue, and starts the implementation run the user picks.
---

# Investigate issue

Work out what is wrong behind one issue and leave the answer on the issue. Applies to an
issue describing a defect or a proposal. Does not apply to writing the fix, or to filing
a new issue - `baton:file-issue` covers filing.

**Goal:** the issue carries a verified cause and an approach that satisfies the issue and its
specification documents, so the implementation run builds the right thing without coming back
to ask.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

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

Then the project's own files:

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

## Step 1 - Load

Without an issue number, resolve one with `baton:next-issue`, put it and everything it skipped
to the user, and wait for confirmation before going on. A resolver returning none is a stop,
not a choice that falls to you.

Run `view` against the issue. An earlier comment may already hold an investigation. Read it
before starting another.

Run `has-handoff` too. When its output carries the handoff marker, read that handoff, put it
to the user with what it already covers, and go no further without their say-so. That holds where `baton:implement-handoff`
reported HEAD already satisfying the handoff: what happens to that issue is the user's to
decide.

**The marker may sit in a pointer rather than in a handoff.** An issue bundled into another
issue's handoff carries a pointer: a comment carrying the marker and no fenced header
(`write-handoff` Step 1). Follow it: run `view` against the issue the pointer names and read
the handoff there, then put that handoff to the user as the one covering this issue, naming the
primary issue and quoting the locator the pointer carried.

Where that issue carries more than one handoff, put them all to the user with the pointer's
locator beside them and let the user say which one binds.

An issue can also carry a pointer **and** a handoff of its own, on separate work. Neither
outranks the other: put both to the user - the handoff read above and the bundle the pointer
names - and go no further without their say-so, the same as for one.

Take the `Found at <sha> on <branch>` line from the body and diff the files it cites:

```
git diff --stat <sha>..HEAD -- <cited paths>
```

Every `file:line` in the body resolves against `<sha>`, not HEAD. When that diff is
non-empty, find each citation by its content and use the HEAD line number from there on.

A body carrying no `Found at` line has no anchor at all. Treat each of its citations as a
line number of unknown age and locate it by content before trusting it.

**A change can span repositories.** Where the issue cites files in a repository other than
this one, that repository is part of the investigation. Read it at the path its row in the
backend's `## Repositories` section gives. A citation resolves against the repository it belongs
to and nothing else.

A citation carries no repository of its own, and the `Found at` line anchors only the
repository the issue was filed from (`file-issue` Steps 1 and 4). Attribute each citation by
its path, checking it against this checkout and every mapped repository before assigning it. A
path that resolves in exactly one of them belongs to that one. In this checkout it resolves
against the `Found at` anchor as above; in a mapped repository there is no anchor, so locate it
by content, as a citation with no anchor is above. A path resolving in more than one repository
is ambiguous - say which, and ask rather than picking. A repository the issue cites that
`## Repositories` has no row for cannot be read from here: name that repository and
`${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md`, and ask the user for the row before
going on rather than investigating it blind.

## Step 2 - Verify

Reproduce at HEAD before forming a theory of the cause.

| Outcome | Action |
|---|---|
| Reproduces | Continue to Step 3. |
| Already fixed | Name the commit that fixed it. Stop. |
| Never held | State the counter-evidence. Stop. |

Where the change spans repositories, reproduce against each one's HEAD, in its own clone, and
record each HEAD as you go.

On either stop, report to the user and propose closing - `close-fixed` for a fix that landed,
`close-invalid` for a finding that never held - unless that stop's operation is `none`. Never
close an issue without approval.

Each stop's `none` test reads only its own operation. Where `close-fixed` is `none`, an
`Already fixed` stop reports the fixing commit and proposes no close; where `close-invalid` is
`none`, a `Never held` stop reports the counter-evidence and proposes no close. Either way, say
the close belongs to the tracker's own process.

Either stop ends the investigation, so run `wrap-up` as the last action of the run, with the
arguments Step 7 gives it.

## Step 3 - Cause

Name the cause at `file:line` at HEAD. The cause accounts for every symptom the issue
lists. One that accounts for only some means a second defect is present: report that
separately and keep it out of this investigation.

## Step 4 - Requirements

Read the specification documents the backend routes this issue to, so that Step 5 chooses
against them as well as against the issue text. The routing is the backend's `## References`
section, taken from the backend files already loaded, and the reading is the shared procedure:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/reference-documents.md
```

Apply it with this issue as the issue set, its labels and components as `view` printed them in
Step 1, and read the sections that bear on the issue and on the change Step 5 chooses. With no
section, or no matching row, go on to Step 5; no other step depends on this one.

A stop under that file ends the investigation as Step 2's stops do: run `wrap-up` as the last
action of the run, with the arguments Step 7 gives it.

Keep, for Step 5, each document's file name and the sections it reads, as that file says. Its
path stays here: the handoff never names it (`write-handoff` Step 3).

## Step 5 - Approach

Decide against the constraints the issue names. Its `Fix`, `Proposal` or `Correction`
section lists alternatives so that this step chooses between them rather than inventing a
third. Name what loses, and the constraint that rules it out.

**The issue states the target; the code states where it lands.** Step 3 names where the cause
lives, never whether a part of the issue is needed. Scope comes from the issue and what
it links, including one named as the follow-on, whose target state this one must not foreclose.

Do not propose dropping or deferring a part because nothing in the code requires it yet. A
part that looks genuinely unnecessary gets one sentence saying so, and stays in scope.

Settle any decision the user must make here, while the code is in front of you.

**Put any conflict between the issue and a document Step 4 read to the user.** Where the issue
contradicts a document, or a document requires of the change being chosen something the issue
does not state, quote both to the user, take their answer, and fold it into the approach. Never
settle either on your own judgement.

**Where the approach settles other issues in the same pull request** (Step 6), match their
labels and components against the `## References` rows too. Read each further document a match
selects as Step 4 reads its own, stops included, before settling the approach; the rule above
and the citation rule below cover those documents as well.

**Where Step 4 read documents, each part of the approach cites the clause it relies on**: the
document's file name, the heading of the section the clause sits under, and the clause quoted.
The handoff carries each citation (`write-handoff` Step 3). Never cite the document's path.

**Decide which repositories change, and in what order.** A change spanning repositories that
depend on one another splits by repository, one handoff each. For every repository, name what
its change needs from the repositories below it:

| The change needs | The handoff is |
|---|---|
| nothing another repository has yet to publish | **unheld** - Step 7 launches it |
| another repository's next *published* version - a release, not a branch | **held** - Step 7 reports it, and a person launches it once that release exists |

The dependency is between repositories, so a stack does not express it (`write-handoff` Step 2,
"Both lines are single-repository").

Order the repositories by that dependency: contracts before what is built on them. That order
is what Step 6 puts `closes: yes` at the end of and what Step 7 reports.

Check whether work already exists before proposing any:

```
git branch -a --list '*<n>*'
```

## Step 6 - Record

Write the handoff under `baton:write-handoff`, which posts it to this issue and takes the
body through `baton:write-deliverables`.

Where the approach settles other issues in the same pull request, name them on the header's
`issue` line after this one, each with its own `closes` value. This issue stays first, and `write-handoff` Step 1 posts a pointer
to it on each of the others. Bundle only issues this investigation actually covered; one that
merely looks related is a separate investigation, and `closes: no` is the answer wherever a
bundled issue keeps work beyond this change.

**Every issue on that line lives in the repository this one does** (`write-handoff` Step 2).
An issue in another repository takes a handoff of its own, which the split below writes where
the change spans repositories.

Its `base` is the HEAD that Step 2 reproduced against and Step 3 named the cause at.

**Where the implementation will need a file under the backend's `## Assets` root, list it on
the handoff's `assets` line.** What decides the line is what the run needs, not what this
session happened to open: a file identified here and never read is still a file the run has to
have, and one read here that the plan has already extracted everything from is not.

List the paths relative to that root, and list only what the implementation needs. Omit the line where the work needs nothing outside the
repository, which is the usual case.

**One handoff per affected repository.** Where Step 5 named more than one, post one handoff
for each, held and unheld alike, in this same investigation. Each handoff's `repo` names its
own repository, and its `base` is that repository's HEAD from Step 2, so a held handoff is
posted now rather than written later.
The accepted cost is that a held plan can go stale before it is launched, and what it waits on
is recorded so its reader can tell.

`closes: yes` goes on the one handoff launched last - the top of Step 5's dependency order,
whose pull request finishes the issue - and every other handoff gets `closes: no`.

Where Step 5 split the work into a stack of pull requests, each layer is its own handoff. Post
the layers top first, as `write-handoff` `## Done` requires, with `next` and `pr-base` as its
Step 2 defines them. Where any layer of the stack carries `assets`, `write-handoff` Step 2
constrains the launcher; say so when reporting the entries below.

A `next` line also names the `## Launcher` entry that starts the layer above, so **for a
stack, ask which launcher here** rather than at Step 7 - the answer is written into every
layer but the top before any of them is posted. Report what each entry would do, as Step 7
does. An answer of none of them is not a stack without launchers: it means no `next` lines
and no launch, so every layer has to be started by hand, in order. Say that before taking the
answer. Step 7 then starts the bottom layer through the entry already chosen, and asks
nothing further.

### Run checks

A handoff whose "Not verified here" items a run could check (`write-handoff` Step 3) carries a
`run-checks` line naming the launcher that will check them, so **for such a handoff, ask which
launcher here**, before writing it, as a stack does above. One question settles both where a
handoff is a stack layer too. An item on a native desktop UI, marked `(desktop)`, is one a
run could check only where `local` is in `launchers` and `local` runs may drive the desktop
(`defining-backends.md`, `## Host`). Read that from this machine's `~/.claude/baton.md` alone;
every other launcher counts as unable to drive the desktop.

Ask for the launcher here, before writing, also where the handoff would list a `(desktop)`
command (`write-handoff` Step 3), even with no "Not verified here" item. With no such item,
write no `run-checks` line and assign no port block: the answer decides only whether the
handoff lists the command.

Before taking the answer, report the backend's `## Run checks` `launchers` list
(`defining-backends.md`), and say that an answer outside it means no `run-checks` line: every
item then stays under `## Not verified here` for a person. Say also whether `local` runs may
drive the desktop, and that any answer but such a `local` leaves desktop items for a person and
lists no `(desktop)` command.

Then, where the answer is in `launchers`, by the chosen entry's `isolation` line:

- **`own-environment`:** write `run-checks: <entry>` with no port range. Nothing below runs.
- **`shared-host`:** find what else is live on that host, and assign a port block:
  1. Run `list-open`, then `view` on each open issue, and read every handoff it carries - the
     comments holding the handoff marker. A handoff is **live** where its header carries a
     `run-checks` line and no comment on that issue opens with the final-report marker
     `<!-- claude-run-report:` and names that handoff's locator on its second line
     (`per-issue-calls.md`). A live handoff holds the port range on its line, waiting or
     running alike.
  2. Run `claude agents --json` on the machine the runs will use. Its elements carry no prompt,
     so no handoff locator: a session whose `cwd` lies under `.claude/worktrees/<issue>-<6 hex>`
     or `.claude/worktrees/<issue>-review-<6 hex>` names its primary issue. Such a session holds
     ports nobody can read from here where its issue has no live handoff, or where its worktree
     lies in another checkout, whatever its issue number: report it as a **busy session**, with
     its issue and `cwd`.
     Where the output carries no `cwd` for a `--bg` session, say so in the report rather than
     reading the gap as an idle host.
  3. Assign the lowest port block, in the `## Run checks` `shared-host rules` sizes, that no
     live handoff holds, and write `run-checks: <entry> <first>-<last>`. Or, where `launchers`
     lists an `own-environment` entry, offer it instead and take the answer. Where step 2
     reported a busy session, make that offer whenever such an entry exists, and say before
     taking the answer that the block assigned may clash with the busy session's ports, which
     only the shared-host rules' free-port check at run time catches.

The investigation cannot see a run started later by hand, so the block is a reservation among
handoffs, not a guarantee: the shared-host rules still bind every run.

Step 7 then launches through the entry chosen here and asks nothing further.

## Step 7 - Launch

Implementation belongs in its own session against its own checkout. Ask which of the
backend's `## Launcher` entries to use, and start only what the answer names. Report what
each would do and create nothing when the answer is none of them. Where Step 6 posted a
stack, a handoff with run checks, or a handoff whose only desktop work is a `(desktop)`
command, that question was already asked and answered there; use
that answer and ask again for nothing.

The entry takes `<skill>` and `<args>`: launch `implement-handoff`, with the locator Step 6
returned as `<args>`. The run launches its reviewer through the same entry
(`defining-backends.md` `## Sections`), so the answer also chooses where the reviewer runs.

**Run the chosen entry's launch check before launching.** That is the read-only check the
entry's notes give, the one `implement-handoff` Step 1 runs. Where it fails - for `cloud`, a
session carrying `create_session` that runs in neither `auto` nor `bypassPermissions`, or
cannot tell its mode - report the failure and launch nothing.

**A handoff carrying `assets` cannot run under `cloud`** (`backend-github.md` `## Launcher`),
and the report says so. Report `local` as the shipped entry that resolves those paths, name any
entry of the project's own that starts the run on a machine defining the root, and where the
answer is `cloud` all the same, say what will happen before taking it. A handoff with no
`assets` line is unaffected and launches under either.

**Launch the unheld handoffs; report the held ones.** Start every handoff Step 5 called unheld,
each through the chosen entry and each with its own locator. Then report each held handoff in
the order it is to be launched: its locator, the repository it belongs to, and what it waits
on, named as the upstream repository and the release. Launch none of them.

**A stack is launched once, at the bottom.** Start the bottom layer alone and nothing else.

Then run `wrap-up` as the last action of the run, with `investigate-issue` as `<skill>` and
the issue number as `<id>`. `<pr-url>` and `<head-branch>` are empty. It runs where the answer names no
launcher too. An undefined `wrap-up` reads as `none`, and
a failed one is reported by name and not retried (`defining-backends.md`, `wrap-up`).

## Done

Stop before editing any file the repo tracks - in every repository this investigation read,
not only this one.

Report the issue number, the Step 2 outcome, the cause in one line, the chosen approach
in one line, the handoff locator, and where the implementation is running.

Where the change spans repositories, report one line per handoff instead: its repository, its
locator, and either where its run is or - for a held handoff - what it waits on and its place
in the launch order.
