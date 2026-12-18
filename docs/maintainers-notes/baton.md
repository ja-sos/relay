# Maintainers' notes: baton

Why the baton skills and reference files say what they say. A run never reads this file: each
note below explains a rule its source states, and removing the note from the source changed no
action a run takes. Before changing a rule, read its note here.

Headings name the source file, by its path under `plugins/baton/`, and the step or section the
note came from, by the name it has in that file now. This file sits outside `plugins/baton/`,
so it does not ship with the plugin.

Each skill's **Goal:** paragraph stays in the source rather than here. A run that meets a case
its steps did not foresee, or a step whose literal reading works against what the skill is for,
has nothing else in the skill to weigh the steps against.

## The plugin

baton reaches `track` by invoking its skills, never by reading its files: a skill's
`${CLAUDE_PLUGIN_ROOT}` resolves to its own plugin, and installed plugins sit in separate cache
directories. That is also why the claim-audit instruction a run gives its auditor names the
`track:claim-audit` skill rather than a file path.

## skills/implement-handoff/SKILL.md

### Opening

A session waiting on input makes no progress, which is why the run asks no questions.

An improvised equivalent of an undefined operation writes to a tracker the project did not
choose, which is why the run never runs a command the backend does not define.

### Where the opening turn came from

A launcher usually starts this session, so the opening turn is often machine-generated even
though the harness presents it exactly like a developer's own words. That is why only the
locator and `launcher=` bind.

The handoff is a plan written against `base`, so on a question of code fact the working tree
outranks it.

### What this run may do unasked

Invoking this skill is the request to commit and publish, so the standing rule against pushing
unasked does not cover the run.

The `EnterWorktree` and `ExitWorktree` tool descriptions otherwise hold `EnterWorktree` to an
explicit instruction and `ExitWorktree` to the user asking; for this run, the steps that call
them are that instruction.

Every pull request this skill opens gets a `review-handoff` review, so the skill's invocation is
the authorization to launch it.

A run check starts an application and a browser with nobody present to approve them, so the run
starts and stops those processes, and dispatches the subagent that drives them, unasked (#78).

The may-not list holds actions an unattended run cannot obtain the ask that would authorize.

### Step 1 - Load

Pairing `issue` and `closes` entries where the lists differ in length guesses at the rest, and
a guess landing on `yes` shuts an issue the handoff said to leave open - on merge, with nothing
left to undo it.

A launcher name that cannot launch is cheapest caught at Step 1, before anything is built.

`verify-checkout` has to equal the header's `repo` whatever repository the issue lives in: that
check is about the checkout.

A credential error is the session, not the plan, and the backend records what each one means;
`reachable` separates it from an undefined operation.

### Step 2 - Branch and build

`started` and `verify` are resolved before `EnterWorktree` because an operation no loaded file
defines is a stop, and a stop reached after `EnterWorktree` leaves the run's worktree standing,
once per relaunch. The same holds for every operation, launcher entry and asset resolved at
Step 1.

The dispatch tool is checked at Step 2 because that stop costs a run that has not built
anything; the same stop at Step 4 would discard a finished, tested branch that was never pushed.

`EnterWorktree` and `git switch -c` are skipped on conditions of their own because neither
survives a second run. The worktree pair is tested rather than the branch name because a fresh
run in a clone that happens to sit on `<branch>` would otherwise skip isolation and build in the
working tree it was meant to leave alone.

The run gets a worktree of its own so two runs started in one checkout do not edit one working
tree. The worktree's name comes from one issue rather than the branch because a branch-named
directory is long enough to push a test binary's path past the 259 characters Windows
`CreateProcess` accepts, and the run then reports a failing suite in which no test failed. The
random suffix keeps two handoffs on one issue in separate directories.

The worktree's opening state is read immediately because it tells the no-change exit whether the
directory held anything before this run, and it is worthless taken later: the handoff's commands
run in there, and a suite's own `dist` or cache answers it exactly as a source file the run
wrote and never added would.

Seeding is `EnterWorktree`'s: a worktree checks out tracked files only, and copies in whatever
the project lists in `.worktreeinclude`. That list is the project's to write, and it is a
prerequisite - a gitignored `.claude/settings.local.json` that is not on it does not follow the
session into the worktree, and the run stalls on a permission prompt with nobody there to
answer.

#### The no-change exit

Step 3 requires tests that fail at the branch point and pass against the change, and against a
HEAD that already does what the handoff asks there is no such test to write - so a satisfied
handoff exits instead of building. The exit runs in the worktree, which keeps the handoff's
commands out of the directory the session started in.

The exit is gated by the branch cut and not by `EnterWorktree`: HEAD already on `<branch>` is a
turn resuming from a stop, and what satisfies the handoff there is the run's own unpushed work.
Taking the exit on that evidence would report a branch this run built as code that was already
in the tree, then delete it.

HEAD is moved to the tip of `<default-branch>` because the worktree's HEAD is wherever
`EnterWorktree` or a launcher left it, which need not be that tip.

Commands alone cannot carry the exit: a handoff may name commands and no criteria, and a project
suite that passes at HEAD says nothing about work nobody did.

The evidence is audited because it is the claim a person closes an issue on; an unaudited one
closes an issue whose work nobody did. A failed dispatch is a stop rather than either
alternative: taking the exit unaudited posts the one claim the run must not get wrong, and
continuing to the build sends the run to Step 3 for a change the tree already carries, where it
can write no test that fails at the branch point. The stop costs a run that had nothing built.

The worktree is settled before the report because the report names its path wherever it still
stands. A dirty entry state means the run inherited something rather than left it. The
directory's current contents decide nothing because they were written by a check rather than by
a change; and Step 6's `origin` comparison has nothing to ask, since the exit pushes no branch.

A skipped `(desktop)` command does not hold back the exit because every criterion still needs its
`file:line` at HEAD, and building would not give the run a desktop to run the command on.

The exit is neither the pull request nor a stop: nothing went wrong, and nothing shipped.

#### The branch cut

`started` runs once per issue at the branch cut because the tracker moves every bundled ticket's
status, and the cut is the moment implementation starts on all of them. The cut's gate, not
`EnterWorktree`'s, holds the call to one per branch the run cuts: a resuming turn skips all
three calls, while a launcher that started the session in a worktree skips only
`EnterWorktree` and still cuts the branch. It runs above the cut rather than inside the retry,
which would fire it once per attempt.

The gate holds the sequence to one pass per cut, not one call per issue for all time: a stop
part-way through the list leaves the branch uncut, so the resuming turn cuts it and runs the
whole list again. Asking `started` to be harmless to repeat buys a partial failure its freedom
from bookkeeping carried across the stop; an entry that cannot be repeated safely is one the
project writes as `none`.

A pull request naming its deviation from the handoff is worth more than a stop naming the
problem: the deviation gets reviewed, the stop waits for someone to look.

### Step 3 - Test and verify, Run checks

Run checks exist because the issue's probe (#78) showed `run` driving a web app unattended
under both shipped launchers: a run can read most "Not verified here" items itself instead of
leaving them all for a person.

A failing run check is not a check failure under `fixing-check-failures.md` because the repo
owner rejected that: it spends fix attempts and stops the run over an item the handoff only
asked someone to look at (#78, Constraints).

The checks run in a fresh subagent because the session that wrote the code is the one most
likely to read the result it expects. The checks run after the handoff's commands and `verify`
so a tree those already reject is never driven.

A `(desktop)` item goes to the subagent only where the run may drive the desktop because
driving one elsewhere means computer use on a person's own desktop, which an unattended run
must not take over; the condition lives in `defining-backends.md`, `## Host`, so the skills
cannot drift apart on it (#82).

The subagent reports the ports it used because, where it picked free ports, no other context
knows them, and Step 4's auditor takes each reading again on those ports (#78, handoff
Decision 3).

### Step 4 - Claim audit

The run wrote the code, so it is the worst-placed context to judge its own claims; a fresh
subagent audits them.

The audit is given the skill's path rather than its name because an agent type carrying no
`Skill` tool can still `Read`. The path is expanded first because the dispatched agent's shell
does not carry the session's environment, so the unexpanded form reads as a literal and the
audit runs without its checklist.

Step 2 has already established the dispatch tool exists, so a failure at Step 4 is the dispatch
and not the launcher. An unaudited claim is what the step exists to keep out of the pull request.

Run-check readings get no exemption because `claim-audit` accepts only evidence from its own
session, so the auditor takes each reading again itself. Letting the session that ran the
checks audit its own readings was ruled out (#78).

### Step 5 - Pull request

Claims the audit labelled unverified are statements the run made and could not probe, kept
apart from the handoff's checks on a running application.

Reference lines are written into the body before `pr-create` because the operation sends a
file, so a line added after the call reaches nothing.

`pr-create` opens a draft because an unattended run's branch has been reviewed by nobody but
itself, and a draft says so to everyone looking at the pull request list.

Reference lines come from the header because a merged `closes` shuts an issue whatever else is
outstanding. They name the issue's repository, which is not the pull request's wherever the
handoff was recorded for a repository other than the issue's.

An issue whose reference line goes missing from the body is unlinked on merge. Nothing errors -
the pull request is valid without it, and the ticket never moves.

A failed later call in `pr-create` is a stop after Step 5 because, taken for a stop before Step
5, it leaves an open pull request the issue never hears of.

A passing item leaves `## Not verified here` because that heading is what a person still has
to do; a passing reading stated in the body is evidence they can read instead.

An item whose passing reading the audit did not accept stays beside the audit's verdict and
reading, never Step 3's, because Step 3's is the reading the audit rejected. The reading sits
only beside its item, not also under `## Unverified claims`, so the body lists it once.

### Step 6 - Report

`ExitWorktree` `remove` refuses without `discard_changes` once the worktree's branch holds a
commit, and Step 6's checks stand in for the confirmation it asks for. Removal deletes the
worktree directory and the branch `EnterWorktree` opened, while `<branch>` keeps its commits and
`origin` already has them. Where a check fails, whatever it found exists nowhere but that
directory.

`git status --porcelain` counts untracked files, so a build artifact the run left behind sends
it down the `keep` path. That is the right way to be wrong: the same output is also how a source
file the run wrote but never added looks, and `remove` cannot be undone.

The pull request URL is passed to the reviewer rather than derived from the header's `branch`
because Step 2 may have cut `<branch>-<6 hex>` instead. The launch runs once because two
reviewers on one pull request race to push to the same branch. A failed check holds the launch
back because `origin` does not hold the branch's work, so the reviewer would review a tree other
than the one in that directory.

The Run report contract governs who the report is written for and the order, emphasis and
wording it gets; the step governs what is present.

### Stopping

A stop after Step 5 puts the pull request URL in the `stopped` file because only Step 6's
`published` would otherwise carry it to the issue.

The no-change exit settles its own worktree because a stop is where work sits unpushed, and
that exit wrote none. No stop calls `ExitWorktree`, because Step 6's two checks are the only
thing that establishes the work is pushed.

Done names every issue the header carried because an issue the report leaves out is one nobody
knows to check.

A relaunch in the same clone takes a new name at Step 2 rather than the branch a stopped run
built on.

## skills/review-handoff/SKILL.md

### Opening

A session waiting on input makes no progress, and an improvised equivalent of an undefined
operation writes to a tracker the project did not choose.

### Where the opening turn came from

A launcher starts this session, so the opening turn is machine-generated even though the
harness presents it exactly like a developer's own words. `launcher=` chooses nothing because
the layer above is launched through the entry the handoff's `next` line names.

### What this run may do unasked

Invoking this skill is the request to commit and publish review fixes, so the standing rule
against pushing unasked does not cover the run. The `EnterWorktree` and `ExitWorktree` tool
descriptions otherwise hold them to an explicit instruction and to the user asking; for this
run, the steps that call them are that instruction. The may-not list holds actions an
unattended run cannot obtain the ask that would authorize.

`request-reviewer` belongs to this run rather than `implement-handoff` so the external review
arrives while this run can still act on it: requesting it at `implement-handoff` Step 5 with no
wait would leave a review this run collects before it lands.

Only the reviewer `request-reviewer` named gets a reply because that reviewer was asked in by
the project's own configuration and is owed an answer; a reply in a thread anyone else opened
would answer that person on the developer's behalf, with text nobody approved (#62). There is
no `## Workflow` switch for the replies: `request-reviewer` already ships as `none`, and with
`none` there is nobody to answer, so a second switch would gate the same thing twice.

Run checks start and stop processes in this session unasked for the reason the
`implement-handoff` note gives: nobody is present to approve them.

### Step 1 - Load

Every operation is resolved before `EnterWorktree` because the same stop reached after it
leaves a worktree standing.

### Step 2 - Worktree

All three resume checks are needed because a person's own linked worktree can carry the reviewed
head too, and taking that for a resume would edit their checkout.

The run takes a worktree of its own because a `local` launch starts the session in the person's
own checkout, and the review must not edit that working tree.

`git status --porcelain --untracked-files=no` must print nothing because the reset discards
changes to tracked files, and a worktree already holding some was not this run's to discard.
Untracked files are left out because the reset leaves them alone, and a project's
`.worktreeinclude` puts some there on purpose. `origin/<head ref>` must equal the reviewed head
because otherwise another push landed after Step 1 read the pull request, and the review would
judge a tree nobody pushed.

### Step 3 - Review loop

The external review is requested before the first `code-review` round so the reviewer's wait
overlaps that round rather than following it.

The `sh` loop wait form polls inside the shell, so the loop notifies once, at the moment that
matters. A foreground `sleep` is blocked by the harness, which names `run_in_background` as the
way to wait. `Monitor` is built for a stream of events.

On the shipped route `review-list` and `pr-comments` are `tool:` entries, so the wait takes the
`sleep 60` form: one model turn over the full context for every minute of `review-wait`.

Rounds after the first review only the previous round's fixes, through an empty `<target>`,
because the shipped `/code-review` is built to keep finding things - its prompt targets at least
five findings - and a whole-change re-review hands it code the previous rounds already passed. A commit-range `<target>` was rejected: whether `/code-review` takes
a range is untested. The loop ends on the first round with no Critical finding because the early
exit on "no Critical or Important finding" never fired in the runs reported on #41, #47 and #50.
The ending round's fixes are still applied because the cap ends the reviewing, not the fixing.

The handoff's commands run after each fixing round and `verify` once before the push, because
`verify` checks the whole repository rather than the change.

A check fix made at item 2 stays uncommitted with the round's other fixes because item 4 reviews
only the working tree: committing it early hands that review an empty diff.

The test that rules a finding outside the handoff's scope stays bound to the diff alone, unlike
`self-review` Step 2's, because the unattended runs never read the `## References` section and
read the handoff's citations instead (`defining-backends.md`). A finding this run defers still
reaches the pull request body as a standing finding, and `self-review` Step 2 re-rules it by
where its fix lands (#73).

The `unless` clause - a defect that exists only because of something the diff adds - is still
checked against the diff, which is why `review-handoff` can carry it while it has no counterpart
to `self-review`'s test 2 (#76).

### Step 4 - Verify and audit

`review-handoff` runs the handoff's whole "Not verified here" list rather than what the body
still lists, because the loop's fixes can break an item `implement-handoff` passed. It runs
them itself rather than in a subagent: the issue asked for a fresh subagent only in
`implement-handoff`, and this session did not write the code it is checking. Running the checks
in `review-handoff` alone was rejected (#78, Constraints).

### Step 5 - Push and update the pull request

A push landing while the review ran is a stop because pushing over it - or merging it in, or
describing it - publishes a tree nobody reviewed. A rejected push is a stop for the same reason.

Run-check results are placed as `implement-handoff` Step 5 places them, for the reasons its
notes give. Where the loop applied fixes and no run checks ran, an earlier passing reading
returns under `## Not verified here` because it was taken before those fixes. A review a person
starts by hand is that case: it reads as `launcher=local`, which the shipped `launchers` does
not list.

### Step 6 - Report

The replies run in Step 6 rather than Step 5 because Step 5 is skipped when the loop applied
nothing and left nothing standing, and a reviewer whose every finding was rejected is still owed
the rejections. They run after the worktree checks so an `applied` reply names a commit `origin`
holds. A failed reply is not a stop because by then the push and the body have landed, and a
stop would only turn `reviewed` into `stopped` while losing nothing it could save. The reviewer's
login is matched with `[bot]` removed and case ignored because a bot's two logins differ: on both
routes `review-threads` returns a Copilot thread author as `copilot-pull-request-reviewer`, while
`review-list` returns its review as `copilot-pull-request-reviewer[bot]`. Matching exactly would
answer no bot thread.

The worktree checks stand in for the confirmation `remove` otherwise asks for. A report missing
an unresolved finding reads as a clean review under any contract, which is why the findings are
required content.

## skills/investigate-issue/SKILL.md

### Preamble (before Step 1, under `# Investigate issue`)

Running a command the backend does not define is forbidden because an improvised equivalent writes to a tracker the project did not choose.

### Step 1 - Load

An issue waiting on an implementation run is settled work, and investigating it again ends in a second plan and a second run against the same change.

The pointer alone says an issue is scoped without saying by what, which leaves the user nothing to overrule.

`view` output need not carry a comment address to match the locator against, so the reader resolves it rather than this step: that reader is present, which is the whole difference between this skill and `implement-handoff`.

A line number located in the wrong clone is worse than no line number at all.

### Step 2 - Verify

Step 6 writes one handoff per repository and every handoff's `base` is its own repository's HEAD, so a HEAD not recorded here is a `base` guessed later.

### Step 4 - Requirements

A requirement the specification states and the issue omits never reached the approach before this step, so it was missing from the handoff and from the pull request built on it (#64).

The routing is a backend section rather than prose in `CLAUDE.md` or `AGENTS.md` because prose gives the skill no way to tell a routing that matched nothing from a project with no documents, and an issue would reach the approach without its specification with nothing reporting it.

It is not a `## Workflow` `agent:` entry because that hands `.docx` reading and file selection to a reader the project writes, so the skill could promise neither, and adding the entry means restating every other `## Workflow` entry.

A non-Markdown document goes through `pandoc -t gfm` and a missing `pandoc` stops the investigation, because skipping the document is the failure this step exists to prevent.

A pattern row picks the file sorting last under `sort -V` and ignores modification times, because copying or saving a file on a shared drive changes its time without changing its version.

`-maxdepth 1` is there so an `archive/` subfolder's older versions never win the sort.

A matching row that resolves to nothing stops rather than being skipped for the same reason a missing `pandoc` does.

A section none of whose rows match says so, because a mistyped Repository or a renamed label otherwise sends the issue to the approach without its specification as silently as prose routing would.

A document is read by heading rather than whole because a base specification matched by `*` is read on every investigation, and its full text spends the context the approach needs for the code.

Matching and resolution are stated once, in `track`, so `track:setup` and this step cannot resolve a row two different ways.

The step sits between Cause and Approach because the approach is what the documents constrain, and the cause is found in the code without them.

### Step 5 - Approach

Where the work removes an arrangement, what the code needs today is a product of that arrangement.

Stating the question plainly is also what exposes a mis-framed one - a decision resting on a misread comment dissolves once it is in words.

A conflict between the issue and a document goes to the user because either may be the one that is wrong, and only the user can say which.

An issue the approach bundles selects documents by its own labels too, because the pull request settles it, and a requirement routed to it binds that pull request as the primary issue's do.

### Step 6 - Record

This issue stays first because it drove the investigation and it keeps the handoff.

`base` is the HEAD Step 2 reproduced against so the plan stays falsifiable against the code it was formed on.

The implementing session shares no disk with this one, and the run reaches only the asset files that line lists (`write-handoff` Step 3), so a file left off is a file the run silently builds without.

Each `assets` entry is one more thing that can stop a run.

Posting a held handoff now works because nothing here asks for a `base` that does not exist yet.

Every handoff but the last gets `closes: no` so the issue stays open while work on it remains.

The launcher for a handoff with run checks is asked before writing, because the `run-checks`
line names it and a port block depends on it, as a stack's `next` lines do.

The live-handoff scan and the port block follow only an answer in `launchers`, because a run
under any other launcher checks nothing and needs no ports.

A handoff counts as live until a comment opening with `claude-run-report` names its locator, because
the shipped `started` is `none` and nothing else tells a finished handoff from a waiting or
running one; a waiting handoff will need its ports as surely as a running one. Old reports carry
no marker, which is harmless: only handoffs carrying a `run-checks` line are counted, and none
did before 0.3.13.

`claude agents --json` is read too because the investigation cannot see the handoffs of another
repository on the same machine. On Claude Code 2.1.348 its elements carried `pid`, `cwd`,
`kind`, `startedAt`, `sessionId`, `name` and `status`, and no prompt, so a session's `cwd` under
`.claude/worktrees/<issue>-<6 hex>`, or `<issue>-review-<6 hex>` for a `review-handoff` run, is
what names its issue. Only an interactive session's output was observed.

A session in another checkout is busy whatever its issue number because issue numbers repeat
across repositories: a live handoff on this repository's issue of the same number says nothing
about that session's ports.

### Step 7 - Launch

A held handoff's run would build against an upstream version that does not exist, and the report is what the developer relaunching it later works from.

`<pr-url>` and `<head-branch>` are empty because no pull request exists yet, and the implementation run cuts its own branch.

`wrap-up` runs where the answer names no launcher too because the investigation ended either way.

### Done

A repository reached through `## Repositories` is the user's own working checkout rather than a copy, so an edit there lands in a tree nobody asked this run to touch.

### Step 1 - Load, picking the issue

An issue carrying the marker has been investigated, and picking it up again produces a second investigation of settled work.

The walk stops at the first unmarked candidate because `view` costs a call per issue, and the ones below the answer do not need one.

Skipped issues are listed so the choice can be overruled. A skip the report does not explain is one nobody can judge.

Each skipped handoff's `closes` value is reported because under `closes: no` the marker may record finished work rather than pending work.

When nothing survives, the skipped list is what a person picks from.

`next-issue` was folded in because, beyond listing your issues, all it did was skip those with a
handoff, which only baton users need.

## skills/write-handoff/SKILL.md

### Preamble (before Step 1, under `# Write handoff`)

Running a command the backend does not define is forbidden because an improvised equivalent writes to a tracker the project did not choose.

### Step 1 - Place

Without the blank line after `<summary>`, GitHub renders the fenced header as literal backticks.

The pointer is written to a file of its own since `comment` takes a path.

With a fenced header the pointer would read as a second handoff, and a launcher handed its locator would start a second run on the branch the primary handoff already names.

Bundling is a judgement made from the session's own work, and nothing here checks it.

A session on another machine reaches the tracker and nothing else - no file of this machine's, and no path that resolves.

The first handoff is not edited for rework because it alone carries the approach that failed and the constraint that ruled the alternatives out.

### Step 2 - Header

The header is fenced because a tracker renders consecutive lines as one paragraph, so an unfenced header arrives as prose.

`base` must be on `origin` because a session that clones never sees a commit held only here.

A repository with no `## Repositories` row is a stop because the commit cannot be checked in the only clone this machine offers for it, and the check run in the wrong clone answers confidently about the wrong repository rather than failing.

`closes` is `no` on every handoff but the finishing one so the issue is not marked done while work on it remains.

A bundle takes the primary's category because one pull request carries one label.

The category is written exactly as the `## Categories` row spells it because a project can rename its categories, so the row is the spelling, not this skill.

`pr-base` is not checked here because a stack is written top layer first - see `## Done` - so at the moment this handoff is posted the layer below has usually not pushed yet, and a check here would fail on every layer but the bottom one.

Omitting `next` launches nothing, which is what every handoff written before this line did.

The assets-in-a-stack question is settled before posting because the `next` lines are written on the way down and a layer's own header is fixed once it is posted.

An upstream repository's next published version is something no run produces and no branch stands for.

Of the asset path rules, the last two keep the path inside the root. The character rule keeps it out of a shell: the path is spent inside `test -e` by this step and again by the run, so a quote, a `$`, a backtick or a `;` in it would execute there.

`root` is checked before any path because an empty one turns the second line into `test -e "/<path>"`, which answers about the filesystem root and can pass on a file nobody meant.

The assets check runs here because the session that reads the handoff has nobody to ask where a file went.

`run-checks` takes a port range only under a `shared-host` launcher because an
`own-environment` launcher gives every session a machine of its own, so there is nothing to
share. It is written only for a launcher in `launchers` because any other runs no checks, and
the line would claim otherwise.

### Step 3 - Body

The session reading a handoff has no one to ask, so a banked question stalls that run and returns the decision to the user anyway - later, and with the work halted.

An asset path resolves in the reading session because Step 2 checked it.

An asset's absolute path stays banned because the root is the backend's to supply per machine, and a body that spells it out is wrong on the next one.

A bare relative path reads as a repo-relative citation like every other one in the body, and the reading session would look for it in the checkout and find nothing.

A path that is not on the `assets` line is a path the run will not have.

A reference document is named by file name and section heading, never by path, because the run reads the handoff and not the drive, and a pattern-selected file name carries its version, which is what tells a reader which version the clause came from.

A reference document is called one where it is named because a bare file name reads as a file in the checkout, as a bare asset path does.

Acceptance criteria cover every part of the approach since a part no row names is a part nothing checks.

Every command finishes with nobody at the machine because the implementation run is unattended, so a command waiting on a keypress hangs it with nobody there to answer. A command is headless unless marked `(desktop)`, and a `(desktop)` command is listed whatever the investigating machine's `## Host` says, because the investigation and the run can be on different machines. Deciding at investigation time lost because a handoff written on a person's own machine would then carry no desktop work for a dedicated one to do. The cost is that a pull request from a shared machine lists commands its run skipped (#82, #83).

The pass output is named beside each command since the run has no other way to read the result.

**Not verified here** is left out where there is nothing to check because an empty list copied into every pull request body tells the reviewer nothing, and pushes the run to fill it with entries that are not checks.

These sections are named here rather than in the **Handoff / context note** contract because it also covers the note left when stopping mid-task, which has no criteria to state.

Without being carried into the brief's `GOAL`, the outline verdict cuts them as sections no reader question asks for - the reader here is a run that cannot check itself without them.

Each "Not verified here" item names a readable state because a screenshot is not evidence. In
the issue's probe both sessions reported their screenshot showing an unobstructed Add button
while real clicks left the count at 0; the count reads showed the failure, and only an
element-at-point read showed a faded overlay catching the clicks (#78).

An item on a native desktop UI stays for a person unless the run may drive the desktop, because
driving one elsewhere means computer use on a person's own desktop, which an unattended run must
not take over (#78, Constraints). A machine that declares `## Host` `dedicated` has no such
person, so the rule became conditional (#82).

### Step 4 - Update

A claim found only in the update reaches the run without the handoff's reasoning.

### Done

The primary-first order is forced: the pointers carry the locator the primary's call returns.

The primary locator is reported even though the stop lands before `## Done`, because nothing else in the run recovers it.

The pointers' own locators address nothing a run can read, and naming one to a launcher starts a run with no handoff to work from.

An issue splits into several handoffs whenever its fix lands as more than one change, so the issue number addresses none of them and whatever launches the work takes the locator.

Each layer's `next` carries the locator of the layer above, which exists only once that layer's handoff is posted, so the order is forced.

Posting every layer before any runs is what lets each one name a `pr-base` branch nothing has pushed yet, and it is why the branch is checked in the run rather than here.

## skills/self-review/SKILL.md

### Self review

Never run a command this backend does not define, because an improvised equivalent writes to a tracker the project did not choose.

### Step 0 - Collect the threads and the spec

With no pull request, the target is the full branch diff against the merge target so every commit on the branch is covered rather than only uncommitted edits.

The spec is resolved because the shipped `code-review` entry passes only `<target>` (`track`'s `github.md`, `## Workflow`), so `code-review` never sees what the issue and handoff ask for.

With no pull request there is no spec, because `resolving-the-spec.md` reaches issues only through `pr-issues`.

### Step 1 - Review

`<spec>` is empty because it carries the handoff between `investigate-issue`, `implement-handoff` and `review-handoff`, and this skill is not one of them. Step 1 checks the diff against the spec itself.

A change to a routed document that the spec does not ask for is Critical because the document check reads the changed clause, so it cannot report code that contradicts the original.

Documents are read as the working tree holds them, not at the pull request's base, because a pull request may be the one that updates a document; the spec says whether it may.

Findings land as fixes, never as comments on the pull request, because the branch is yours to fix, not yours to have written.

### Step 2 - Close the run's open items

A standing finding's scope follows where its fix lands, not whether the diff or a handoff step touches the code, because a handoff is an investigation's output and can miss a constraint. A test bound to the diff and the handoff's steps turned each such miss - a routed document clause governing the new behaviour, a repo doc the change leaves false - into a deferral in the pull request that caused it (#73). Naming those two kinds as exceptions was rejected: a miss of a third kind would still be deferred.

Test 4 names a third kind, a defect that exists only because of what the diff adds, and is not the exception-naming that was rejected above, because it is keyed to something a reviewer can check against the diff: reachability only through a type, member or code path the diff introduces, or a test the diff adds that asserts the defect. Without it a defect the diff creates, whose fix lands in a file the diff does not edit, passed none of the tests and reached the user as outside scope (#76). The key keeps out a pre-existing defect the diff merely sits near, since that one is reachable without anything the diff introduces. Widening test 1 to "the code the finding is about" was rejected because it leaves that judgement open rather than checkable against the diff. Recording these findings as `unresolved` instead of ruling them in scope was rejected because the branch would still keep the defect.

A fix that lands partly in another repository is judged per part because, ruled whole, a fix needing one new value whose display text lives in another repository takes its same-repository part out of scope with it (#76).

A fix, or the part of one, landing in another repository, in the pull request's base branch or a branch below it, or in work the spec assigns to another pull request stays outside the scope even where the change makes it necessary, because that fix belongs to another repository's or another pull request's change.

### Step 3 - The gate

Which fixes to apply is input only the user can give, so stopping is this step's required outcome.

### Step 4 - Apply and verify

The pre-publish check question is kept separate from asking to publish because asking to push while verification is still undecided inverts the order.

### Step 5 - Publish

`pr-update` runs whenever Step 2 collected an item because closing an item changes the body.

## reference/defining-backends.md

### Where overrides live

A setting an unattended run must use goes in `.claude/baton.md` because a cloud or CI session clones the repo and never sees your home directory.

`~/.claude/baton.md` is read before `.claude/baton.md`, so the project section of a heading replaces the personal one, because a committed section has to win for every contributor's run, local runs included: otherwise a contributor's personal section silently overrides what the project committed, and only in that contributor's local runs. Claude Code ranks project settings above user settings the same way ([Settings precedence](https://code.claude.com/docs/en/settings#settings-precedence)). The precedence is made by reordering the reads, and "Where overrides live" states it as what that order yields, rather than as a rule beside an unchanged order, so that the skills' "later files overriding earlier" sentences stay true of their own reads (#66).

### Sections

`## Assets` belongs in `~/.claude/baton.md` rather than the committed `.claude/baton.md` because the root differs per machine.

The `cloud` launcher cannot resolve `## Assets` because it clones the repository and never sees a home directory.

`## Host` belongs to the machine rather than to a launcher because `local` starts runs on a
person's own machine and on a dedicated VM alike, and each has its own `~/.claude/baton.md`. A
`desktop` line in `## Launcher` notes lost because the declaring file would restate every
launcher entry, and a committed `## Launcher` would hide it. A `desktop` entry in `## Run checks`
lost because a committed `## Run checks` would hide the VM's, and declaring `local` in the
committed one would cover every contributor's machine (#82, Decision 1).

Only `~/.claude/baton.md` supplies `## Host`, an exception to "Where overrides live", because a
committed `dedicated` would hand every contributor's desktop to unattended runs (#82,
Decision 2).

A run may drive the desktop only where its machine is `dedicated` and its launcher is
`own-environment` or the loaded `shared-host rules` say how one run at a time drives the
desktop. The second condition sits in the contract rather than in the shipped rules because a
project restating `## Run checks` would not receive a rule added only to the shipped section
(#82, Decision 4).

A `(desktop)` command a run may not execute is skipped rather than failed because the run lacks
the machine, not a working change: failing it would spend fix attempts and stop the run over a
command no fix could make pass. The pull request names it and the criteria it alone proves so
a person knows what is still unchecked (#82, Decision 6). It sits under `## Not verified here`
because `self-review` collects its checks from that heading.

`launchers` is a gate rather than a preference so a backend owner can tell from one line which
runs will start servers and browsers. The shipped list is `cloud` alone because a `local` run
shares a host with other runs and with the person's own work; a project opts in by restating
the section.

An entry with no `isolation` line counts as `shared-host` because that default runs the
stricter rules: a launcher wrongly taken as `own-environment` lets two runs collide on one
port.

The shared-host rules bind at run time as well as in the investigation, because a run started
later by hand never asked for a block (#78, Constraints).

### Operations

`repo-tests` is a literal the skills recognise rather than a command they run because no single command is every repo's suite.

A `verify` sequence that rewrites files does so before any of its checks because `implement-handoff` commits the tree `verify` leaves (`implement-handoff` Step 3), so a rewrite after the checks commits a tree none of them ran against.

`none` is not among `verify`'s values because a project that wants nothing repo-wide already has `repo-tests`, which runs nothing where there is nothing to run, and a project that has a sequence should not be able to turn the check off from the same field it configures it in.

`verify` takes no placeholders because what it checks is the whole repo, not this change, which is what the handoff's own commands cover.

`reviewed` is kept apart from `published` so that a `published` moving a ticket's status does not move it again when the review finishes.

The `review-wait` cap of 60 keeps the wait inside `Monitor`'s `timeout_ms` maximum of 3600000 ms.

### Operations, `review-wait`

The cap of 60 minutes exists because an unattended run that waits longer is holding a finished
branch for a reviewer who is not coming.

### Settings that moved to `track`

A `stack-link` entry stays in baton, under `## Workflow`, because only baton's runs register
stack layers, and `## Forge`, where it sat, moved to `track` whole.

`load-settings.sh` stops a skill on a moved section rather than reading it, because a
`## Tracker` left in `baton.md` would otherwise be ignored, and a non-GitHub project would fall
back to GitHub without a word.

A `published`, `reviewed` or `stopped` entry that posts a comment is a stop because, with every
report already posted as a comment, it would post each one twice.

A skill stops on the `STOP:` line `load-settings.sh` prints rather than on its exit code, because a
sandboxed shell can report exit 1 for a command that succeeded: in the eval sandbox every command
does.

### Operations, reports

Every run report is posted with `comment`, and `published`, `reviewed` and `stopped` run after it
as extra steps, because a handoff and its reports always live on the issue as comments: an entry
can add a ticket move, but not replace the report.

## reference/backend-github.md

### Launcher

The `cloud` launcher passes the launching session's model, as `create_session`'s `model` or `claude --cloud`'s `--model`, because an investigation formed under one model does not hand its plan to a weaker one.

Every launcher asks for `auto` for its run, because `auto` runs tool calls without a permission prompt while an automated check reviews each one.

The `create_session` route stops in a session running in neither `auto` nor `bypassPermissions` because `create_session`'s schema, as #80 quotes it, says the mode "Cannot be more permissive than the calling session's mode". Launching anyway would start a run that is not in `auto`.

The mode is a literal in each entry, not a setting, because a setting would have to refuse `plan`, which, as #80 quotes the `create_session` schema, "BLOCKS waiting for human approval via the claude.ai/code web UI".

The `local` launcher's ignore check takes the same root because the worktree Step 2 creates lands in the repository being launched rather than this one.

`--bg` and `--print` conflict because `--print` leaves no session for `claude attach <id>` to open.

### Run checks

The shared-host rules come from the issue's probe (#78). A second `python3 -m http.server` on a
busy port exits with `OSError: [Errno 98] Address already in use` while the port keeps serving
the first run's files, so a run that misses the error checks another checkout and reports
success: hence the rule confirming that the app reached serves this worktree. Both probe
sessions served on fixed port 8765 and the local one drove Firefox on debugging port 9333,
hence free ports and a fresh profile with `--no-remote`.

Port blocks are 20 ports wide from 20000 so an app's ports and a browser's debugging port fit in
one block, and the browser port cannot land in another run's block.

`driver` names Playwright because the cloud environment ships Chromium with a matching
Playwright, and the probe's cloud session used it.

### Workflow

`started` is `none` because a GitHub issue has no in-progress state.

`reviewed` and `published` are separate for the reason this file gives under `defining-backends.md`, Operations.

`verify` is `repo-tests` because GitHub says nothing about how a project is built.

`published`, `reviewed` and `stopped` are `none` because GitHub has no ticket state to move once
the report is posted.

`stack-link` is `none` because `pr-create` already opens each layer against the one below it.

## reference/reviewing-run-output.md

### Whose code this is

Each artifact the run produced is an unverified assertion by an agent whose reasoning cannot be inspected.

### Collecting the review threads

There is no resolved-state filter because, unlike in `address-review`, a resolved thread here records an agent's claim and nothing more.

The first comment's id and author are kept because `review-handoff` Step 6 replies in the threads
the requested reviewer opened, and the collected threads are the only place it can find either.
`self-review` writes back to no thread and carries them unused.

### Dispositions

The two judgements a round makes on its own take a disposition so neither reaches the reader as silence.

Every finding carries its severity because an unresolved Critical and a Minor left alone are different news.

## reference/resolving-the-spec.md

Moved from `address-review` Step 1 (#71), so that `self-review` resolves the same spec by the same rules. Each caller keeps what is its own: reading the routed documents, and stating the spec, which names those documents too.

Where several handoffs match on one issue, the one appearing last binds because rework is posted as a second handoff rather than an edit to the first.

Where the matches sit on different issues, none binds because no order across issues is defined.

Other issues found are context, not spec: a follow-up `baton:self-review` filed from a finding is one the pull request references too.

A dropped issue is named as not found or not readable with this session's credentials because a backend can answer not-found for an issue the session cannot read.

## reference/per-issue-calls.md

Moved from `implement-handoff` Step 1 and Stopping, and `review-handoff` Step 6 and Stopping.

A stop inside the `published` or `reviewed` sequence skips the issues already reached because
they have been told the pull request shipped or was reviewed, and a `stopped` behind that says
the opposite of the call before it on the same ticket.

The list of issues not reached is what tells a person which tickets are still theirs to move by
hand.

Final reports carry the `claude-run-report` marker because `investigate-issue` must tell a
finished handoff from a live one, and recognising those reports by their wording was ruled out:
wording moves with every edit to a Run report's contract. `published` carries none because the
handoff is not finished there: a reviewer is yet to run, and where `implement-handoff` Step 6
held the launch back or it failed, the handoff stays live until a person runs `review-handoff`.
The no-change exit is marked because it finishes its handoff too.

The report names its handoff locator on the line after the marker because one issue can carry
several handoffs - the layers of a stack, or a fresh handoff after a re-investigation. A marker
that named only the operation would let a report on one of them finish every handoff posted
before it, and hand a still-waiting layer's port block to a new run.

## reference/stacked-handoff.md

Moved from `implement-handoff` Steps 1, 2, 3, 6 and Stopping, and `review-handoff` Steps 1, 3, 6
and Stopping.

`implement-handoff` Step 1 runs a different checkout pair on a stacked handoff because `base` is
then a commit on the layer below, which is unmerged by definition, so it is not an ancestor of
the default branch the clone arrives on and `--is-ancestor <base> HEAD` fails on every stacked
handoff. The pair's first line answers whether the clone holds `base` with a fetch and then
discards the answer - `||` makes the whole line succeed whenever the fetch does, and a fetch
that brought nothing exits 0 - so the second line is what turns a missing `base` into a stop at
Step 1 rather than a confusing `pr-base` failure at Step 2.

A stacked handoff never takes the no-change exit because its work sits on an unmerged layer that
HEAD does not carry, so a HEAD that looks satisfied is evidence about a different tree - and the
layer above names this layer's branch as its base, which only the build will push.

The branch is cut from `origin/<pr-base>` because the layer below has pushed commits since the
plan was formed, and this layer's work belongs on top of all of them. The fetch names both sides
of its refspec because a clone made with `--single-branch` - which `--depth 1` implies, and
which is how a cloud run's checkout arrives - narrows `remote.origin.fetch` to the default branch
alone, and a bare `git fetch origin <pr-base>` there updates `FETCH_HEAD` and creates no
`origin/<pr-base>`. A failed ancestor check means the `file:line` citations in the handoff
resolve against a history `<pr-base>` does not carry.

Tests are measured against `origin/<pr-base>` because a stacked branch carries the layer below,
so a test run at `<base>` measures the change against a tree missing that layer's work, and a
test failing there may be failing on the layer below.

A stop or the no-change exit quotes the `next` locator because a stop strands every layer above
it, and that file is the only place the locator reaches anyone; it is how a person resumes the
stack by hand. A stop after the reviewer launched does not quote it as unlaunched because the
reviewer carries it, and a person who starts that layer as well puts two runs on one branch.

`review-handoff` holds `next` back where the head ref differs from the header's `branch` because
launching would stack the layer above onto the wrong history.

`review-handoff` launches `next` rather than `implement-handoff` so the layer above branches
from the reviewed tip.

## reference/handoff-assets.md

Moved from `implement-handoff` Step 1 (`assets`) and `review-handoff`, What this run may do
unasked.

Assets are read-only because the folder is shared across every repository on the machine, and
some of what it holds is not cleared to live in one.

`review-handoff` reads assets because the handoff's commands run after every fix, and a command
that reads an asset needs the file the implementation run read.

Every read of an asset is outside the checkout, so a harness that prompts for reads outside the
working directory prompts for these - and an unattended run has nobody to answer. That is why a
denied or unanswered read is a stop.

Assets are resolved at Step 1 rather than at the first read because a stop after
`EnterWorktree` leaves a worktree standing. The run never carries on with the assets that did
resolve because the handoff listed all of them because the work needs all of them. A path the
`assets` line does not carry is not an asset the run has, whatever the body calls it.

## reference/bundled-issues.md

`implement-handoff` Step 5 picks each issue's reference line by that issue's own `closes` value.
A `closes` line on an issue the bundle leaves open shuts it on merge whatever remains open on
it, and the run has no way to reopen it. An issue whose line goes missing from the body is
unlinked on merge, and nothing errors.

## reference/fixing-check-failures.md

A failing check used to end both unattended runs outright. Issue #57 records a `review-handoff`
run on a .NET repository whose `verify` ran cleanup, then tests and lint: lint failed on
analyzer warning CA1859, on a field in a test file one of the review's own fixes had edited, and
the run stopped at Step 4 and pushed none of its three fixes for want of a one-line type change.

The rule has one file of its own, loaded by both skills, so the bound and the scope rule have one
owner. `reviewing-run-output.md` was ruled out as its home: `self-review` loads it and
`implement-handoff` does not, and its provenance section addresses a reviewer of an unattended
run's branch rather than the run writing it. A paragraph in each skill would have given the rule
two owners.

The bound is 3 to match `review-handoff`'s three-round loop cap. Each attempt re-runs the whole
sequence from its first step because a sequence that rewrites files does so before its checks,
and a fix the formatter has not seen is unchecked.

There is no backend attribute for the bound because it covers the handoff's own commands as well
as `verify`, and a `verify` attribute cannot reach them.

Scope is set by cause and by the files a fix edits, not by where a failure is reported. A
failure that also occurs at the merge-base is a stop, because the branch did not cause it: that
is the issue's "a test already failing on the base". Any other failure is fixed, and a fix edits
only files the branch's diff changes. Keying scope on the reported file instead would make the
commonest failure - the change breaking an existing test in a file it did not touch - a stop
with no attempt, and would leave a failure that names no file, such as a `grep -c` check
printing the wrong count, with no rule at all. The CA1859 case is admitted either way.

The branch's diff deepens a shallow clone first because `review-handoff` Step 2 fetches only the
head ref and a `create_session` clone carries 50 commits by default, so `<branch point>` can lie
outside the clone's history, where `git merge-base` exits non-zero and every check failure would
be a stop.

The branch's diff is computed in the worktree from `<branch point>` rather than read from the
pull request, because `pr-view` cannot supply a base ref: the `gh` route's `pr-view` returns
none. The untracked-files listing adds the files a fix created that nothing has committed yet.
It diffs against the merge-base with `<branch point>`, not against `<branch point>` itself,
because `origin/<pr-base>` can move after this layer was cut, and a plain diff would then list
the files the layer below changed since. `review-handoff` Step 2 fetches only the head ref, so
the reference file fetches `<pr-base>` itself.

A fix may not edit a failing test's assertions, because that makes the test agree with the code
rather than the code with the test.

A loop fix in `review-handoff` counts as reviewed when the next round's item 4 reviewed it,
since item 4 reviews the uncommitted tree that holds it. Only the fixes no later round covered -
Step 4's, and item 2's in the round that ends the loop - go unreviewed. This narrows the issue's
wording ("reach no code-review round") to what actually runs.

Step 4's fixes are committed before each re-run because Step 4 runs with nothing uncommitted;
otherwise the re-run checks a tree Step 5 will not push.

`implement-handoff` marks none of its check fixes unreviewed because that run reviews nothing,
and `review-handoff`'s first round reviews the whole pull request.

## reference/backend-github.md, `## Launcher`, `cloud`

The `cloud` entry starts a cloud session directly and has no routine route, as a fallback or
otherwise. The `implement <owner>/<repo>` and `review <owner>/<repo>` routines were a
workaround for cloud sessions that did not clone the repository properly. A session started
directly now arrives with it: on 2026-11-03 a `claude --cloud` session cloned `ja-sos/relay`,
with `origin` at `https://github.com/ja-sos/relay` and `HEAD` at `95ca8da`, before its first
turn. Keeping a routine as a fallback kept the workaround in use. That day the #57 run's
reviewer launch went to `review ja-sos/relay` through `fire_trigger` and was refused, and the
#59 launch fired `implement ja-sos/relay` through a `~/.claude/baton.md` restating 0.3.1's
route order. 0.3.2's own `RemoteTrigger` route would have fired it from the same local session,
which carried no `create_session`. Do not add a routine route back; a session that can start no
cloud session fails at Step 1 instead.

`create_session` is looked for among the session's loaded tools before `ToolSearch`. A cloud
session started by `claude --cloud` on 2026-11-03 carried
`mcp__claude-code-remote__create_session` already loaded, and `ToolSearch +remote create_session`
returned no such tool, since the search returns deferred tools only. An entry that finds it by
search alone reports a session that has it as one without it.

`claude --cloud` is the second tool because a local CLI session can carry no
`claude-code-remote` tools: on 2026-11-03, `ToolSearch +remote create_session list_triggers
fire_trigger` in a local 2.1.317 session returned `RemoteTrigger` and nothing from that server.
The command runs under `script` because, from the Bash tool, it exits with `Error: --cloud
requires an interactive terminal.` Its prompt sits directly after `--cloud` because a flag there
fails with `Error: --cloud requires a description.`, and `--model` after the prompt took effect:
a session launched with `--model claude-sonnet-5-5` reported `init: model=claude-sonnet-5-5`.

`create_session` with `source_url` started a review session with the repository attached on
2026-10-29 (issue #53). `create_trigger` was passed over because it takes no `sources`.

## skills/implement-handoff/SKILL.md, Step 1, the launcher check

The launcher is checked for a usable tool at Step 1, not only for a definition, because a launch
that fails at Step 6 leaves a finished pull request with no reviewer, and the run cannot recover
it.
