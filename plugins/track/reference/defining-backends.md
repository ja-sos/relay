# Defining a backend

How to point the skills at another tracker or forge, or change one step of the shipped GitHub
setup. `/track:setup` writes and checks these files for you. How entries combine, what each value
form does and what each operation must answer is in `skills/backend/SKILL.md`.

## Where entries go

| File | For |
|---|---|
| `.claude/track.md` | the project; committed, so cloud and CI sessions see it |
| `~/.claude/track.md` | you, in every project |

The project's file wins where both set the same thing.

| Section | Holds |
|---|---|
| `## Tracker` | reading, creating, commenting on and closing issues, and how a pull request names them |
| `## Categories` | the condition, label and body headings `file-issue` picks from |
| `## Forge` | the checkout's repository and its pull requests |
| `## Review` | reading, posting and answering review feedback |
| `## Workflow` | the review engine, and a step to run when a skill ends |
| `## Repositories` | local paths of other repositories; `~/.claude/track.md` only |
| `## References` | specification documents, routed by repository and label |

## Changing one entry

Write that entry alone under its section heading. Everything else keeps its shipped value:

```markdown
## Workflow

- **wrap-up:** log-flow "<skill>" "<id>" "<pr-url>" "<head-branch>"
```

`review-pr` and `address-review` run `wrap-up` as they end. Quote every placeholder in a shell
entry, since any of them may be empty.

## Pointing at another tracker or forge

**Open each section you retarget with `- **base:** none`.** Without it, an operation you leave out
still runs the shipped GitHub entry, against the wrong tracker. With it, that operation is a stop.

```markdown
## Tracker

- **base:** none
- **view:** jira issue view <id> --comments 100
- **comment:** ./scripts/jira-comment <id> <path>
```

Copy the shape of an entry from `github.md` for a tracker reached through MCP tools, and from
`github-gh.md` for one reached through a CLI.

## Operations

`skills/backend/SKILL.md`, "Running an entry", names the operations that may be `none`. Any other
set to `none` counts as undefined.

| Operation | Placeholders | What an entry must do |
|---|---|---|
| **`## Tracker`** | | |
| `list-categories` | `<category>` | never print the `## Categories` labels back; a tracker without labels takes `none` |
| `list-open` | | |
| `list-mine` | | put the tracker's ranking in the command |
| `create` | `<title>` `<category>` `<path>` | say in a note what an empty `<category>` drops |
| `view` | `<id>` | print labels and comments, not the body alone |
| `view-comment` | `<locator>` and what the entry takes from it: `<owner>` `<repo>` `<id>` `<comment-id>` | say in a note how each comes from the locator |
| `comment` | `<id>` `<path>` | return the new comment's locator |
| `close-fixed`, `close-invalid` | `<id>` | |
| `reachable` | | fail only when the credentials do |
| `pr-issues` | `<id>`, the pull request's | find the issue ids the way this project names them - a title, a branch, the body - and tell delivered issues from referenced ones |
| `closes`, `refs` | `<id>` | be the line itself, as the tracker recognises it |
| **`## Forge`** | | |
| `verify-checkout` | | print `<owner>/<repo>` |
| `pr-create` | `<title>` `<path>` `<category>` `<pr-base>` | open a draft against `<pr-base>`, and return its URL |
| `pr-view` | `<id>` | return number, URL, title, body, author, state, head branch and head commit |
| `pr-update` | `<id>` `<path>` | replace the whole body |
| **`## Review`** | | |
| `review-list` | `<id>` | |
| `review-post` | `<id>` `<path>` | say in a note what the payload file holds |
| `review-bodies`, `pr-comments` | `<id>` | leave bots out, or say in a note how to |
| `review-threads` | `<id>` | return each thread's resolved state, or `null` where unknown |
| `thread-reply` | `<id>` `<comment-id>` `<path>` | say in a note where `<comment-id>` comes from |
| `pr-comment` | `<id>` `<path>` | |
| **`## Workflow`** | | |
| `code-review` | `<target>` `<spec>` | review the working tree where `<target>` is empty |
| `wrap-up` | `<skill>` `<id>` `<pr-url>` `<head-branch>` | |

Any entry may also use the placeholders `skills/backend/SKILL.md` derives, and a `tool:` entry takes
`<body>` for `<path>`.

No skill in this plugin calls `comment`, `close-fixed`, `close-invalid`, `pr-create`, `closes` or
`refs`, and only `setup` calls `list-mine` and `reachable`. Define them where another skill needs
them.

`<pr-base>` is the branch the pull request opens against, and is never empty.

## Two reviewers

A nested list runs both, the second only if the first succeeds:

````markdown
## Workflow

- **code-review:**
  - skill: /code-review <target>
  - agent: general-purpose

    ```
    Check the change at <target>, or the working tree where that is empty, against what <spec>
    asks for. Where <spec> is empty, say so and stop. Report one row per ask: the ask, the
    file:line that meets it, and MET, UNMET or UNCLEAR.
    ```
````

## Repositories

```markdown
## Repositories

| Repository | Path |
|---|---|
| `owner/contracts` | `/home/you/src/contracts` |
```

Every path is absolute. The current checkout needs no row.

## References

`reference-documents.md` gives the columns and how a Document resolves. Put the table in
`~/.claude/track.md` where any Document is an absolute path. One whose Documents are all relative
may be committed in `.claude/track.md`, where it replaces each contributor's own table in that
project.

## Checks

| Check | Passes when |
|---|---|
| Headings | each section is a `##` heading spelled as above |
| Retargeted sections | each one that names another tracker or forge lists `- **base:** none` |
| Names and placeholders | each is spelled as under "Operations", or as in `skills/backend/SKILL.md` |
| `none` | it is set only on an operation that may be `none` |
| Placement | each entry sits under the section its operation belongs to; one under another section is ignored |
| Read operations | each runs with real values: a command in a shell, a `tool:` entry by calling it |
| `agent:` entries | the session offers that agent type |
