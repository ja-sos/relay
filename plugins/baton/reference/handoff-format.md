# Handoff format

A handoff is one tracker comment recording a unit of ready work for a session that shares none of
the context that produced it. `write-handoff` writes it to this file; `implement-handoff` and
`review-handoff` read it by "Reading a handoff"; `self-review` finds the one a pull request was
built from by "Which handoff binds a pull request".

## The comment

The marker is what a reader of the issue's comments finds. The update follows it, and the handoff
sits collapsed beneath, labelled as a work order rather than a decision the project has taken:

````
<!-- claude-handoff -->
## Investigation

<update>

<details>
<summary>Implementation handoff - what one implementation run will attempt</summary>

```
<header>
```

<body>

</details>
````

Keep the blank lines inside `<details>` as shown.

## Pointers

Where the header names more than one issue, the whole comment goes on the **primary** issue -
the first entry of `issue` - and every other issue named gets a pointer to it:

```
<!-- claude-handoff -->
This issue is bundled into the handoff on issue <primary id>: <locator>
That handoff carries the header, the approach and the acceptance criteria for this issue
as well.
```

The marker is the first line and there is **no fenced header anywhere in it**.

The pointer puts the marker on its issue. The locator beside it says which handoff on the
primary issue covers this one, where the primary carries more than one.

## The header

First inside the collapsed section, five required lines in a fenced block:

```
repo:   <owner>/<name>
base:   <sha the plan was formed against>
issue:  <number, or several separated by spaces>
closes: <yes or no, one value per issue in the same order>
branch: <branch the work belongs on>
```

Five optional lines may follow them inside that same block, each written only where it has a
value. Their padding is cosmetic - a header is read by line name, not by column:

```
category:   <the issue's label matching a row of track's ## Categories table>
pr-base:    <the branch the pull request opens against>
next:       <a ## Launcher entry name> <the locator of the layer above>
assets:     <path> [<path> ...]
run-checks: <a ## Launcher entry name> [<first port>-<last port>]
```

`issue` names every issue this handoff's pull request settles, separated by spaces, and
`closes` carries one value per issue in the same order: `issue: 15 16 17` pairs with
`closes: yes no yes`. Space separation is the `next` line's, below. One value in each is a
handoff naming one issue. Every entry names an issue in the repository this handoff is posted in,
which is where `comment` puts the pointers too - not necessarily the `repo` line's
repository, which names where the work goes.

**The two lists must be the same length.**

**The first entry is the primary issue.** The investigation, this whole handoff comment and the
run's worktree name all come from it, and every other entry gets a pointer ("Pointers").

`closes` is `yes` on the handoff that finishes the issue and `no` on every other. `no` is the safe
value whenever the split is unsettled. It is judged per entry, not per handoff: a bundle that
finishes one issue and leaves another open writes `yes` for the first and `no` for the second.

`category` is the label the pull request will carry. Read the primary issue's own labels -
a bundle takes the primary's - keep the one matching
a row of `track`'s `## Categories` table, and write it exactly as that row
spells it. An issue carrying no such label gets no `category` line.

`pr-base` is for a handoff that is one layer of a stack: its work sits on top of the layer
below, so its pull request opens against that layer's branch rather than the default branch,
and the run cuts its own branch from there. Omit the line everywhere else.

`next` names the layer above and authorizes starting it; `review-handoff` Step 6 launches it.
Write two values separated by a space - the name of a `## Launcher` entry the backend defines,
`local` or `cloud` on the shipped one, and the locator `comment` returned for that
layer's handoff. Omit the line on the top layer, and on any handoff that is not part of a
stack; nothing is launched then.

A layer names `pr-base` and `next` independently. The bottom layer of a stack carries `next`
and no `pr-base`; the top carries `pr-base` and no `next`.

**Both lines are single-repository.** `pr-base` names a branch in the repository `repo` gives,
and neither line chains repositories. A handoff for a repository downstream of another waits on
that upstream repository's next *published* version, so such a handoff carries neither line.

`assets` names files the work needs that live outside every repository, in the one folder the
backend's `## Assets` section roots. Write each path relative to that root, separated by spaces as
`issue` and `next` are; each may name a file or a directory. Omit the line wherever the work needs
nothing outside the checkout, which is most handoffs - a handoff with no `assets` line needs no
`## Assets` section anywhere, and no assets check runs for it.

A path is valid only where **every character is a letter, a digit, `.`, `-`, `_` or `/`**, it
does not start with `/`, and no segment of it is `..`.
Whitespace is not on the list either, which is why a file whose name has a space is named by
listing its containing directory instead.

`run-checks` lets the implementation and review runs check the body's "Not verified here"
items against a running application themselves (`run-config.md`, `## Run checks`). Its first
value is a `## Launcher` entry's name. A port range follows only where that launcher's
`isolation` is `shared-host`: the block `investigate-issue` assigned, written as `20020-20039`.
An `own-environment` launcher takes no range.

## Reading a handoff

`implement-handoff` and `review-handoff` read a handoff this way at Step 1.

Run `view-comment` on the locator. The handoff's header carries the lines "The header"
defines; an absent optional line is not a stop. Where `category` or `pr-base` is absent,
`<category>` and `<pr-base>` take the values `run-config.md`, `## Operations`, gives them.

A fetched comment carrying the handoff marker but **no fenced header** is a pointer
("Pointers"), not a handoff. It is a stop. Name the issue and locator the pointer carries -
that is the handoff to run.

Then load the reference file for each header line that needs one, from
`${CLAUDE_PLUGIN_ROOT}/reference/`, and apply it as the file itself says. Where a loaded file
differs from a step of the skill, or from `run-rules.md`, the file wins:

| Where the header carries | Load |
|---|---|
| a `pr-base` line or a `next` line | `stacked-handoff.md` |
| an `assets` line | `handoff-assets.md` |

Where the `issue` line names more than one entry, "Bundles" below applies too.

`issue` and `closes` are the paired lists "The header" defines. The **first `issue` entry is
the primary issue**, and the one the run names its worktree from.

**Two lists that differ in length are a stop**, before `EnterWorktree`, quoting both lines
as the handoff wrote them. Never pair what can be paired and guess at the rest.

## Bundles

This applies to `implement-handoff` and `review-handoff` where the handoff header's `issue` line
names more than one issue. Each part adds to the steps it names.

### Both skills

A header naming several issues is the authorization to move all of them: whoever wrote it
decided this one pull request settles that bundle. `started`, `published`, `reviewed` and
`stopped` walk every issue, as `run-rules.md`, "Per-issue calls", says.

Every issue the header names resolves against one repository, the locator's.

### implement-handoff

**Step 6.** The Run report names every issue and says which reference line each got, so every
issue's participants read the same account of what this one pull request settles.

### review-handoff

**Step 5.** The rewritten body keeps one reference line per issue, each in the form the body
Step 1 read gave it.

**Step 6.** The Run report names every issue.

## Which handoff binds a pull request

`self-review` loads this file to find what a pull request was built to deliver. It resolves the pull
request's **spec** - the issues it delivers and the handoff it was built from, where either exists.

The caller supplies the pull request, settled by its own `pr-view`. The caller reads the routed
documents and states the resolved spec itself.

### Resolving

In order:

1. **The issues.** Run `pr-issues` on the pull request. It returns each issue the pull request
   names, with its repository, and whether the pull request delivers it or only references
   it; how a pull request names its issues is `track`'s `pr-issues` entry to define.
   Under `none` no issue is found. Run `view` on each issue returned, in the repository it
   came with.
2. **The handoff.** Read the comments of each issue found, from the `view` output already read, for
   the handoff marker. Read no issue twice. Follow every pointer its comments carry - the marker
   with no fenced header - by running `view-comment` on the locator the pointer carries, and add the
   issue the pointer names to the issues found, running `view` on it as on any other. An issue can
   carry a pointer and a handoff of its own; collect both. Of the handoffs collected, the binding
   one is the handoff whose header `branch` line equals the pull request's head branch, or, failing
   that, the head branch with a trailing `-<6 hex>` removed - the name `implement-handoff`
   substitutes where the handoff's branch already existed. Where several match on one issue, the one
   posted last binds. Where the matches sit on different issues, bind none. Where none matches and
   exactly one handoff was collected, it binds, unless it was reached only through an issue the pull
   request references rather than delivers. Otherwise bind none, and name every handoff collected in
   the caller's statement of the spec.
3. **What counts.** Where a handoff binds, the spec is that handoff and the issues its header
   `issue` line names; run `view` on any of those not yet read, in the repository the handoff
   was posted in. Any other issue found is context, named in the statement as not spec.
   Where none binds, the spec is the issues the pull request delivers, or the ones it only
   references where it delivers none.

### Not found

A `view` or `view-comment` answering not-found - an issue that does not exist, a handoff since
deleted - is that candidate's answer, not a backend failure: drop the candidate, name it in the
statement, and go on. Any other failure, an access denial included, falls under the calling
skill's stop rule for a failed operation. The statement names a dropped issue as not found or
not readable with this session's credentials.

A delivered issue can carry no handoff at all; an issue is a spec on its own.
