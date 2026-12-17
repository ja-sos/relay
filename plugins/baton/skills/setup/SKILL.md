---
name: setup
description: Use when baton has to be pointed at a tracker other than GitHub, or an existing backend file has to be completed or repaired - "/baton:setup", "configure the baton backend", "point baton at Linear". Writes the backend file with every operation its sections own and verifies it by running them. Does not apply to filing, investigating, implementing or reviewing work.
---

# Setup

Write one backend file for this project and prove it runs. Invoked only: no other baton skill
calls this one.

**Goal:** every operation a baton skill names resolves in this project's backend, and each one
works when run.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

The output is configuration, not prose. `baton:write-deliverables` does not apply to it, and
`reference/defining-backends.md` fixes the sections, the operation names and the placeholder
spellings.

## Step 1 - Route on what exists

```
ls .claude/baton.md ~/.claude/baton.md 2>/dev/null
```

Run the route check that opens `${CLAUDE_PLUGIN_ROOT}/reference/backend-github.md`. Its
routes 1 and 2 are the two ways the shipped defaults run; route 3 is neither.

| Found | Action |
|---|---|
| The request is for `## Repositories` alone, whether or not a backend file exists | Add or replace that one section in `~/.claude/baton.md`, creating the file if absent and leaving every other section as it is. Run only Step 3's two `## Repositories` checks and Step 4's `## Repositories` checks, then stop. |
| The request is for `## Assets` alone, whether or not a backend file exists | The same, for that section: add or replace it in `~/.claude/baton.md`, creating the file if absent and leaving every other section as it is. Run only Step 3's two `## Assets` checks, then stop. |
| The request is for `## References` alone, whether or not a backend file exists | The same, for that section, in the file the paragraph after this table picks: add or replace it there, creating the file if absent and leaving every other section as it is. Run only Step 3's `## References` checks, then stop. |
| The request is for `## Host` alone, whether or not a backend file exists | The same, for that section: add or replace it in `~/.claude/baton.md`, creating the file if absent and leaving every other section as it is. Never write it to `.claude/baton.md`. Run only Step 3's `## Host` check, then stop. |
| The request is for any two or more of `## Repositories`, `## Assets`, `## References` and `## Host`, whether or not a backend file exists | The rows above for each section named: write each section and run each one's checks. `## Repositories`, `## Assets` and `## Host` go in `~/.claude/baton.md`; `## References` goes in the file the paragraph after this table picks, which may be `.claude/baton.md`. |
| No backend file; route 1 or 2 selected | Stop, and tell the user the shipped defaults already apply, so there is no backend file to write. |
| No backend file; route 3 | Step 2. |
| A backend file | Print it, name the sections it defines, and ask before continuing. Step 3 overwrites it. |

Which file takes `## References` turns on its Documents. Where any Document is absolute, write
`~/.claude/baton.md` without asking. Where every Document is relative, ask the user which of
`.claude/baton.md` and `~/.claude/baton.md` to write before writing either, and say in the
question that a `## References` in `.claude/baton.md` hides every contributor's personal
`## References` in this project (`defining-backends.md`, `## Where overrides live`). Never pick
`.claude/baton.md` unasked.

## Step 2 - Load the contract

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github.md
cat ${CLAUDE_PLUGIN_ROOT}/reference/backend-github-gh.md
```

Copy the structure from the file the "Example" section of `defining-backends.md` names for how
the tracker is reached. Ask which tracker and forge the project uses when the request names
neither.

## Step 3 - Write the file

Target `.claude/baton.md`. Write `~/.claude/baton.md` only on request.

Restate all five sections - `## Tracker`, `## Categories`, `## Forge`, `## Review`,
`## Launcher` - and every operation each one owns.

```
grep -c '^## \(Tracker\|Categories\|Forge\|Review\|Launcher\)$' .claude/baton.md
```

- PASS: 5.
- FAIL: fewer. Add the missing sections before Step 4.

`## Forge` gets the same count of its own operations that `## Workflow` gets below.

```
grep -c '^- \*\*\(verify-checkout\|pr-create\|stack-link\|pr-view\|pr-issues\|pr-update\|closes\|refs\):\*\*' .claude/baton.md
```

- PASS: 8.
- FAIL: fewer. Add the missing operations before Step 4.

A tracker that carries no labels gets `- **list-categories:** none` rather than an entry that
prints the `## Categories` labels back. A `create` that substitutes `<category>` carries the
empty-value note `defining-backends.md` requires under `list-categories: none`.

`## Workflow` is the sixth section and stays out of the file unless the user asks for a step
its defaults do not give - a ticket moved to in-progress when implementation starts, a
pre-push sequence of the project's own rather than its test command alone, a reviewer
requested on every pull request, a worklog after publishing, something logged when an
attended flow ends, handoffs kept somewhere other than the tracker. Written, the section
restates all eleven of its operations.

```
grep -c '^- \*\*\(post-handoff\|has-handoff\|started\|verify\|code-review\|request-reviewer\|review-wait\|published\|reviewed\|stopped\|wrap-up\):\*\*' .claude/baton.md
```

- PASS: 11, or 0 where the file has no `## Workflow`.
- FAIL: anything between. Add the missing operations, `wrap-up` included, before Step 4.

`## Repositories` is the seventh section and the second optional one. It stays out of
`.claude/baton.md` altogether: it maps `owner/repo` to an absolute local path. Write it in
`~/.claude/baton.md`, and only on request - a change spanning repositories that depend on each
other is what needs it. No count above requires it.

```
grep -c '^## Repositories$' ~/.claude/baton.md 2>/dev/null
```

- PASS: `1` where the user asked for the section; `0`, or no output at all, where they did not.
  `grep` prints nothing and exits 2 when the file does not exist, which is the usual case.
- FAIL: more than 1.

Written, it carries one row per repository, each naming an absolute path:

```
grep -c '^| `[^/`]*/[^`]*` | `/' ~/.claude/baton.md 2>/dev/null
```

- PASS: one per repository the user named.
- FAIL: fewer. A row that is not absolute is a row to rewrite.

`## Assets` is the eighth section and the third optional one. It stays out of
`.claude/baton.md`: write it in `~/.claude/baton.md`, and only on request. Its one entry is
`root`, in the form the "Sections" part of `defining-backends.md` gives for `## Assets`.

```
grep -c '^## Assets$' ~/.claude/baton.md 2>/dev/null
```

- PASS: `1` where the user asked for the section; `0`, or no output at all, where they did not.
  `grep` prints nothing and exits 2 when the file does not exist, which is the usual case.
- FAIL: more than 1. Keep one heading.

This next check runs only where the check above found the section. Skip it where the user did
not ask for `## Assets`.

Written, its `root` must be an absolute path to a directory that exists:

```
root=$(sed -n 's/^- \*\*root:\*\* *//p' ~/.claude/baton.md 2>/dev/null | tr -d '`' | tail -1)
case "$root" in /*) test -d "$root" && echo "ok $root" || echo "FAIL not a directory: $root";;
  *) echo "FAIL not absolute: $root";; esac
```

- PASS: `ok` and the path.
- FAIL: either message. `FAIL not absolute:` with nothing after the colon is the section
  carrying no `root` entry at all. Fix the entry before stopping.

`## References` is the ninth section and the fourth optional one. Write it only on request,
in the file Step 1 picks; where it may sit is `defining-backends.md`'s to say, under
`## References`. Its rows take the `Repository | Match | Document` form the "Sections" part of
`defining-backends.md` gives for `## References`. Run the checks below against the file
written, `.claude/baton.md` or `~/.claude/baton.md`, in place of `<file>`.

```
grep -c '^## References$' <file> 2>/dev/null
```

- PASS: `1` where the user asked for the section; `0`, or no output at all, where they did not.
  `grep` prints nothing and exits 2 when the file does not exist, which is the usual case.
- FAIL: more than 1. Keep one heading.

The checks below run only where the check above found the section. Skip them where the user
did not ask for `## References`.

Every row's Document must resolve, by the rules `defining-backends.md` gives for
`## References`, and `pandoc` must read every resolved file that is not `.md` or `.txt`. Run
this from the checkout for each row, with the Document between the `DOC` lines exactly as the
row writes it - the quoted heredoc keeps an apostrophe in the path from breaking the shell -
`repo` set to the row's Repository, `here` to `verify-checkout`'s answer, and `target` to the
file written. Any `target` but `~/.claude/baton.md` or its `$HOME` form counts as the project
file:

```
doc=$(cat <<'DOC'
<document>
DOC
)
repo='<repository>'
here='<verify-checkout answer>'
target='<.claude/baton.md or ~/.claude/baton.md>'
f=
case "$doc" in
  /*) case "$target" in
        '~/.claude/baton.md'|"$HOME/.claude/baton.md") ;;
        *) echo "FAIL absolute Document in $target: $doc"; doc=;;
      esac;;
  *) case "/$doc/" in
       */../*) echo "FAIL .. segment: $doc"; doc=;;
       *) lc() { printf %s "$1" | tr '[:upper:]' '[:lower:]'; }
          if [ "$(lc "$repo")" = "$(lc "$here")" ]; then
            root=$(git rev-parse --show-toplevel) || root=
            miss="not run from a checkout of $here"
          else
            root=$(awk -F'`' -v r="$(lc "$repo")" '/^## /{s = ($0 == "## Repositories")} s && tolower($2) == r && $4 ~ /^\// {print $4; exit}' ~/.claude/baton.md 2>/dev/null)
            miss="no ## Repositories row for $repo"
          fi
          if [ -n "$root" ]; then doc=$root/$doc
          else echo "FAIL $miss: $doc"; doc=
          fi;;
     esac;;
esac
case "$doc" in
  '') ;;
  *) case "${doc##*/}" in
       *[*?]*) f=$(find "${doc%/*}/" -maxdepth 1 -type f -name "${doc##*/}" | sort -V | tail -1)
               test -n "$f" || echo "FAIL selects nothing: $doc";;
       *) test -f "$doc" && f=$doc || echo "FAIL no such file: $doc";;
     esac;;
esac
case "$f" in
  '') ;;
  *.md|*.txt) echo "ok $f";;
  *) pandoc -t gfm "$f" >/dev/null && echo "ok $f" || echo "FAIL pandoc cannot read: $f";;
esac
```

- PASS: `ok` and the path, for every row.
- FAIL: any `FAIL` line. Fix the row before stopping. On `FAIL pandoc cannot read:`, run
  `command -v pandoc`: where it prints nothing, `pandoc` must be installed; where it prints a
  path, `pandoc` cannot read that file - it has no reader for `.pdf` - and the row must name a
  document it can read. Either way the row stops every investigation it matches.

`## Host` is the tenth section and the fifth optional one. Write it only on request, and only
in `~/.claude/baton.md`: it describes this machine, and a `## Host` in `.claude/baton.md` is
ignored (`defining-backends.md`, `## Where overrides live`). Its one entry is `desktop`, in the
form `defining-backends.md` gives for `## Host`. Before writing `dedicated`, say what it claims:
nobody works at this desktop, and runs on this machine may open windows on it.

```
awk '/^## /{s = ($0 == "## Host")} s' ~/.claude/baton.md 2>/dev/null | grep -cE '^- \*\*desktop:\*\* (dedicated|shared|`dedicated`|`shared`)$'
```

- PASS: `1` where the user asked for the section; `0` where they did not.
- FAIL: `0` where they asked for it, or more than 1. Write one `desktop` entry, `dedicated` or
  `shared`, under one `## Host` heading.

## Step 4 - Verify by running

Run the check table under `## Checks` in `reference/defining-backends.md` against the file.
Run the read-only operations and report each by name:

```
reachable
list-mine
list-categories
verify-checkout
```

Where the file's notes say `list-categories` answers one `<category>` at a time, run it with
the label from the first row of the file's `## Categories` table. Where `list-categories` is
`none`, the tracker carries no labels: run nothing for it and report it as skipped. A
`list-categories` the file does not define is not skipped - it fails the step as an
undefined operation.

- PASS: every row passes and all four operations return - or, where `list-categories` is
  `none`, the other three return.
- FAIL: any row fails or any operation errors. Fix the entry and restart Step 4.

Where the file carries `## Repositories`, check every row of it too. The check is the repository each path answers as,
not merely that something is there:

```
test -d <path> && git -C <path> rev-parse --show-toplevel
```

Then run `verify-checkout` in each row's path and compare its answer with that row's
`owner/repo`.

- PASS: every row's path is a git checkout whose `verify-checkout` answer equals its
  `owner/repo`.
- FAIL: any row whose path is missing, is not a checkout, or answers with a different
  repository. Fix the row and restart Step 4.

Never verify by running `create`, `comment`, `pr-create`, `stack-link`, `review-post`,
`post-handoff`, `started`, `published`, `reviewed`, `stopped`, `wrap-up` or
`request-reviewer`. Never run `verify` either.

## Step 5 - Offer document types and an owner map

Offer each once, as optional. For document types, name
`${CLAUDE_PLUGIN_ROOT}/skills/write-deliverables/reference/defining-doc-types.md`, and write a
contract only for a type the user names. For an owner map, name
`${CLAUDE_PLUGIN_ROOT}/skills/write-deliverables/reference/defining-owners.md`, and write a row
only for a fact the user names.

## Stop

Stop when Step 4 passes and Step 5 has been offered. An operation still failing at Step 4 stops
the run: report that operation by name and the file as incomplete, never as configured.
