---
name: backend
description: "Use when another skill says to load the backend, or before reading or writing an issue, pull request or review through a named operation such as view, pr-view or review-post. Loads those operations for this project's tracker and forge, and says how to run one. Does not apply to plain git commands."
user-invocable: false
---

# Backend

Load the named operations this project reaches its tracker and forge through, then go back to
the skill that asked for them.

**Goal:** every operation the calling skill names runs the entry this project chose, and nothing
else.

## Step 1 - Load

Skip this step where the entries are already in your context, for this checkout, and neither
override file has changed since.

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/github.md
cat ~/.claude/track.md 2>/dev/null
cat "$(git rev-parse --show-toplevel 2>/dev/null || pwd)/.claude/track.md" 2>/dev/null
```

Then run the route check `github.md` opens with, and where it selects the `gh` route:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/github-gh.md
```

Skip the route check where the override files set `base: none`, below, in `## Tracker`,
`## Forge` and `## Review` alike.

## Step 2 - Combine

The files rank in this order, each one beating those before it:

1. the shipped entries, from `github.md` and, where selected, `github-gh.md`
2. `~/.claude/track.md`
3. the project's `.claude/track.md`

- **`## Tracker`, `## Forge`, `## Review` and `## Workflow` combine entry by entry.** An entry
  replaces the lower-ranked entry of the same name, and every other entry stands. A note belongs
  to the entry it describes: where that entry is replaced, its note no longer applies.
- **`- **base:** none` empties a section.** Where a file lists it in one of those four sections,
  drop every lower-ranked entry of that section. An operation the file leaves out is then
  undefined.
- **`## Categories`, `## References` and `## Repositories` are tables.** The highest-ranked file
  that carries the heading supplies the whole table.

## Running an entry

Entries are `- **<name>:** <value>`. A value spanning lines sits in a fenced block below the
entry, and is one multi-line command.

| Value | Do |
|---|---|
| `<command>` | run it in a shell |
| `tool: <tool-name> <json-args>` | call that tool, loading it with `ToolSearch select:<tool-name>` first where it is deferred |
| `skill: /<name> <args>` | invoke that skill |
| `agent: <type> <prompt>` | dispatch a subagent of that type with that prompt; its report is the operation's output |
| `op: <operation> <args>` | run that operation, with these substitutions |
| a nested list | run each bullet in order; the first failure stops the rest |
| `none` | skip the call, for `list-categories`, `close-fixed`, `close-invalid`, `pr-issues`, `closes`, `refs` and `wrap-up`. Any other operation set to `none` is undefined |

`closes` and `refs` are text to write, not commands to run.

`<path>` is always a file: write the text there first. In a `tool:` entry, `<body>` is that
file's text, JSON-escaped. Where an entry's note says how to filter or page its output, do so
before using the answer.

## Placeholders

The calling skill supplies the rest. These are derived:

| Placeholder | Value |
|---|---|
| `<owner>` `<repo>`, in `## Tracker` apart from `pr-issues` | the issue's repository: the one the issue or comment locator came with, and `verify-checkout`'s answer, split at the slash, where it came with none |
| `<owner>` `<repo>`, everywhere else | `verify-checkout`'s answer, split at the slash |
| `<head-owner>` | the owner in `origin`'s URL, printed by the command below |
| `<branch>` | `git branch --show-current` |
| `<default-branch>` | `git symbolic-ref --short refs/remotes/origin/HEAD`, without its `origin/`; where that exits non-zero, the name after `refs/heads/` in the `ref:` line of `git ls-remote --symref origin HEAD` |

```
git remote get-url origin | sed -E 's#\.git$##; s#.*[/:]([^/:]+)/[^/]+$#\1#'
```

## Stops

Two failures stop the calling skill, with no fallback:

- it reaches an operation no loaded file defines;
- an operation fails because a command exits non-zero, or because the session lacks its tool or
  cannot authorize it.

Report the operation, the entry that failed, and
`${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md`. Never run a command the backend does not
define in its place.

Three answers are not failures:

- `view` or `view-comment` answering not-found.
- `pr-view` with an empty `<id>` finding no pull request for the branch, whatever it exits with.
- An undefined `wrap-up`, which reads as `none`. A `wrap-up` that fails is reported by name and
  not retried.

## What the operations answer

- **`view`**: the issue's title, body, state and labels, its components where the tracker has
  them, and its comments in the order they were posted.
- **`comment`**: the new comment's **locator**, which `view-comment` takes to read that comment
  back. Pass a locator on whole; only the backend takes it apart.
- **`list-mine`**: the open issues assigned to the user, in the order to pick them up.
- **`list-categories`**: every category the tracker offers, or the answer for one `<category>` at
  a time. The entry's note says which. Run the second kind once per row of `## Categories`.
- **`pr-view`** with an empty `<id>`: the pull request for the current branch.
- **`pr-issues`**: each issue the pull request names, with its repository, and whether the pull
  request delivers it or only references it. Under `none`, no issue is found.
- **`pr-update`** replaces the whole body. Write the complete body, with every `closes` and
  `refs` line carried across unchanged.
- **`review-bodies`, `pr-comments` and `review-threads`** each read a surface the others cannot
  see. A step that collects feedback runs all three.
- **`code-review`** takes `<target>`, a pull request number, a branch, or empty for the working
  tree, and `<spec>`, the issue ids or comment locator the change was built from, which may be
  empty.
- **`wrap-up`** takes `<skill>`, `<id>`, `<pr-url>` and `<head-branch>`, any of which may be empty.

## Specification documents

Where a `## References` table is loaded and a step says to read the specification documents,
follow:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/reference-documents.md
```

Where none is loaded, there are none to read, and that step does nothing.

## Done

Return to the calling skill once Step 2 has settled which entry each operation uses.
