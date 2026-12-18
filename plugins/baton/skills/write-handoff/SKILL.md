---
name: write-handoff
description: Use when work has to continue in a session that does not share this context - launching an implementation run in the cloud or in the background, stopping mid-task, or handing work to another person. Posts the handoff to the issue driving the work as a comment, and writes the body under track:write-deliverables.
---

# Write handoff

Record one unit of ready work on the issue driving it, written to the **Handoff /
context note** contract. Applies when the next session starts cold, on a machine that
need not be this one. Does not apply to a document belonging in the repo, or to an issue
body - `track:file-issue` covers issues.

**Goal:** a session with none of this context resumes the work and builds what was decided,
without re-deriving or relitigating it.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

Invoke `track:backend` first. It loads the tracker, forge and review operations named below, and
says how to run one and when a failed one stops this skill. Then load baton's own settings, in
the order `${CLAUDE_PLUGIN_ROOT}/reference/run-config.md` "Where overrides live" sets, and the
format every handoff is written in:

```
sh ${CLAUDE_PLUGIN_ROOT}/scripts/load-settings.sh
cat ${CLAUDE_PLUGIN_ROOT}/reference/handoff-format.md
```

Where `load-settings.sh` prints a line starting `STOP:`, that is a stop: report what it printed. An
operation those settings define stops this skill on the same two failures `track:backend` names,
and the report names `${CLAUDE_PLUGIN_ROOT}/reference/run-config.md`.

Every document below is written under `track:write-deliverables`, naming
`${CLAUDE_PLUGIN_ROOT}/reference/doc-types.md` as this skill's contract file.

## Step 1 - Place

The handoff is one comment on the issue, posted with `comment` once Steps 2-4 have written it, in
the layout `handoff-format.md`, "The comment", gives.

Where the header names more than one issue, that whole comment goes on the **primary** issue -
the first entry of `issue` - and every other issue named gets the pointer `handoff-format.md`,
"Pointers", gives, posted with `comment` as well and written to a file of its own.

Bundle only issues this investigation actually settled. An issue already waiting on a handoff of its
own is work another run is about to do, and bundling it puts two runs on the same ticket, one of
which may carry `closes: yes` and shut it while the other's work is still outstanding. Where such an
issue belongs in the bundle anyway, `closes` for it is `no`.

Work no issue drives has nowhere to anchor. Open the
issue first; `track:file-issue` covers that.

Post a second handoff for rework rather than editing the first.

## Step 2 - Header

Write the header `handoff-format.md`, "The header", defines, first inside the collapsed section.
Each optional line is written only where it has a value.

`base` must already be on `origin`. Run the check in the clone of the repository the `repo` line
names:

```
git -C <repo root> branch -r --contains <sha>
```

Empty output is a stop: push first, or record a `base` that is pushed.

`<repo root>` is the current checkout's root - `git rev-parse --show-toplevel` - wherever
`repo` names the repository this session is in, which is every handoff for a change that
spans one repository. Where `repo` names another repository, it is that repository's path in
`track`'s `## Repositories` section. A repository with no row there is a stop for this
handoff, and the other handoffs of the same investigation are unaffected.

`pr-base`'s branch is not checked here, unlike `base`.

**A layer carrying `assets` does not belong in a cloud stack, and naming `local` in `next`
does not rescue it** (`run-config.md`, `## Launcher` and "Tools an
unattended run needs"). A stack with a layer that needs assets runs entirely on the machine
holding them, with `local` in every `next` line, or the layer below it carries no `next` and
that layer is started by hand there, keeping its own `next` for the layer above. Settle this
before posting.

**Check the `assets` line before posting**, in this order. A loaded backend file must define
`## Assets`; its `root` must be an absolute path to an existing directory; and each listed
path must be valid and exist under that root:

```
test -d "<root>"
test -e "<root>/<path>"
```

An undefined `## Assets`, a missing or unusable `root`, an invalid path, or a path `test -e`
does not find is a stop for this handoff alone, naming every path that failed; the other
handoffs of the same investigation are unaffected. Check `root` before any path.

Assets are read-only to the run (`reference/handoff-assets.md`, "May not do"). Name
what the run should read out of an asset, never what it should do to it.

Write `run-checks` only where `investigate-issue` Step 6 chose a launcher for it, and only where
that launcher is in the backend's `## Run checks` `launchers` list - a run under any other
launcher checks nothing, and the line would promise what no run does. Its first value is that
launcher's name. Omit the line wherever the body has no "Not verified here" section.

## Step 3 - Body

Write the body under `track:write-deliverables`, as a **Handoff / context note**.

A handoff that asks its reader to decide something does not ship. Settle it before posting and fold
the answer in. Record only what cannot be settled until implementation is under way.

Name nothing that exists only on this machine. Cite code as repo-relative `file:line`; an
absolute path, a home directory or a hostname resolves to nothing in the session that
reads it.

**An asset is the one exception.** Where the header carries an `assets` line, the body may name
a file that line lists, by that same path relative to the `## Assets` root and by nothing else.
Absolute paths, home directories
and hostnames stay banned, an asset's among them.

**Call it an asset where you name it.** Write "the asset `config/prod.yaml`", or name it under a
heading that says so. Only paths the `assets` line lists may be named this way.

**A reference document is cited, never pointed at.** Where the investigation read documents
through `track`'s `## References` section (`investigate-issue` Step 4), quote each clause
the approach relies on beside the step or criterion it governs, naming the document by its file
name and the clause by the heading of the section it sits under. The document's path stays
banned with every other path on this machine: the run reads the handoff, not the drive.

**Call it a reference document where you name it**, as an asset is called one: write "the
reference document `SRS_v3.docx`, section 4.2 Interfaces".

Up to four sections beyond that contract turn the body into a spec the implementing session
can check itself against - three always, and a fourth where the change needs one. They
belong to this collapsed implementation handoff and never to the update Step 4 writes above
it, which is read by the issue's participants and states no criteria:

1. **Steps**, numbered, for the code change - what to edit, in what order.
2. **Acceptance criteria**, numbered, each one an outcome a test can cover and someone who
   was not here can check against the diff. An outcome, not an edit: "a handoff without the
   sections runs with `verify` alone" is a criterion, "add a paragraph to Step 3" is a step,
   and "the review is thorough" is neither. Cover every part of the approach.
3. **Commands** that prove those criteria. Each one finishes with nobody at the machine, and
   is headless unless it starts with the marker `(desktop)`. List every command that needs the
   desktop, so marked, whatever this machine's `## Host` says: a run that may not drive the
   desktop skips it (`run-config.md`, `## Host`). Name the output that counts as a pass
   beside each.
4. **Not verified here**, listing anything needing eyes on a running application: the
   screen, the control, and the expected result, for the reviewer who can open them
   (`implement-handoff` Step 5 carries it into the pull request body). Write it only where the
   change has something to check in a running application, and leave the section out where
   it has nothing.

   **Each item names the state a program can read to confirm it**: "`#count` reads 1 after one
   click on Add", not "the counter works". A run that checks the item reads that state, and a
   reviewer who opens the app looks for it. A screenshot is not a reading.

   An item on a native desktop UI starts with `(desktop)` and names state UI Automation can
   read. It stays for a person unless the run may drive the desktop - a condition
   `run-config.md`, `## Host`, owns. Driving it on any other machine would take over a
   person's own desktop.

The first three are must-include for every implementation handoff, and the fourth for one whose
change has something to check in a running application. They sit alongside the four the **Handoff /
context note** contract lists. Carry the ones this handoff writes into the Step 2 brief as part of
`GOAL`, **Not verified here** included where it applies.

Write the criteria for the person reviewing the pull request - they are the list that reviewer
ticks off, and a row only a machine could settle helps nobody.

A handoff for work no test reaches says so under the criteria and still carries Steps,
Acceptance criteria and Commands; `implement-handoff` Step 3 says how it proves such a
criterion.

## Step 4 - Update

Write the update under `track:write-deliverables` as a separate document.
Its reader is the issue's participants, not the implementation run. It carries the cause, the
approach chosen and what it rules out, and the next step.

Every claim in the update is one the handoff also makes.

## Done

`comment` runs once per issue the header names, primary first.

A pointer call that fails is a stop, and the report names which issues carry the marker and
which do not - and the primary locator too. The primary handoff is already posted by then and
stays posted: it names the whole bundle and is still the handoff to run. What an issue without
its pointer loses is the marker. Post the missing pointer by hand and the bundle is whole
again - nothing here edits a posted comment, so the header stands as written either way.

Print the locator the **primary** call returns, which addresses this handoff rather than the
issue. Print it as it came back, unparsed. Never print a pointer's locator for a launcher: it
addresses nothing a run can read.

**A stack is written top layer first.** Post the top layer, then the one below it carrying that
layer's locator as its `next`, down to the bottom. Every layer is posted before any of them runs.

Starting that work is the caller's decision, not this skill's. For a stack it is one
decision: launch the bottom layer, and `review-handoff` Step 6 launches each layer above.
