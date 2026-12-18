---
name: setup
description: "Use when the track skills have to work with a tracker or forge other than GitHub, or when one of their settings has to be added, changed or repaired - '/track:setup', 'point track at Linear', 'route issues to our spec', 'log time after each review'. Writes .claude/track.md or ~/.claude/track.md and checks it by running it. Does not apply to filing issues or reviewing pull requests."
---

# Setup

Write the settings this project's backend needs, and prove they run.

**Goal:** every operation a skill will call in this project works when run, and reaches the
tracker and forge the project uses.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

## Step 1 - Find what is needed

Invoke `track:backend`, then load the contract:

```
cat ${CLAUDE_PLUGIN_ROOT}/reference/defining-backends.md
```

| The request | Go to |
|---|---|
| names an entry or section to add, change or repair | Step 2, for that alone |
| names a tracker or forge other than GitHub | Step 2, retargeting each section it replaces |
| names neither, and an override file exists | print the file, run Step 3 over all of it, and take each failure to Step 2 |
| names neither, with no override file, and route 1 or 2 was selected | stop: the shipped entries already work here, and there is nothing to write |
| names neither, with no override file, and route 3 was selected | ask which tracker and forge the project uses |

## Step 2 - Write it

Choose the file by the table under "Where entries go". Three cases are fixed:

- `## Repositories` goes in `~/.claude/track.md`.
- `## References` goes in `~/.claude/track.md` where any Document is absolute. Where all are
  relative, ask which file, saying that a committed table replaces each contributor's own.
- Anything else goes in `.claude/track.md`, unless the user asks for a personal setting.

Where the file exists, change only the entries or tables this request covers, and leave the rest
as it stands.

Show the user the change, new file or edit, and end the turn. Write it only after they approve that
change.

For a section that names another tracker or forge, write `- **base:** none` first, then every
operation of that section in the "Operations" table. Where the tool cannot do one, write `none`
if that operation may be `none`. Otherwise leave it out, and name it in the report: a skill that reaches it
will stop.

A new tracker needs its own `## Categories` too, unless it has the labels the shipped table names.

## Step 3 - Check it by running it

Run the table under "Checks" in `defining-backends.md` over what this run wrote, then the checks
for each part it wrote. Run only the operations that are defined and not `none`:

- **`## Tracker`:** run `reachable`, `list-open`, `list-mine` and `list-categories`, and `view`
  on one issue `list-open` returned. Run `pr-issues` on an open pull request where there is one.
- **`## Forge`:** run `verify-checkout`, and `pr-view` on an open pull request where there is one.
- **`## Review`:** run `review-list`, `review-bodies`, `pr-comments` and `review-threads` on that
  same pull request.
- **`## Categories`, and whenever `## Tracker` changed:** every label in the loaded table is in the
  `list-categories` answer. Report it as skipped where `list-categories` is `none`.
- **`## Repositories`:** in each row's path, `verify-checkout` prints that row's `owner/repo`.
- **`## References`:** from the checkout, this prints only `ok` lines:

  ```
  sh ${CLAUDE_PLUGIN_ROOT}/skills/setup/scripts/check-references.sh <file written> "<verify-checkout answer>"
  ```

- PASS: each check returns what the "Operations" table asks of it.
- FAIL: fix the entry and run that part's checks again.

Never run an operation that writes to check it: `create`, `comment`, `close-fixed`,
`close-invalid`, `pr-create`, `pr-update`, `review-post`, `thread-reply`, `pr-comment` or
`wrap-up`. Name each one written in the report as not tested.

## Step 4 - Offer document settings

After a first setup only, offer these two once, and write one only where the user names its
content:

- a document type, by
  `${CLAUDE_PLUGIN_ROOT}/skills/write-deliverables/reference/defining-doc-types.md`
- an owner map, by `${CLAUDE_PLUGIN_ROOT}/skills/write-deliverables/reference/defining-owners.md`

## Done

Report the file, what was written, each check's result, the operations left undefined, and the
ones not tested. Where a check still fails, report the setup as incomplete and name the entry.
