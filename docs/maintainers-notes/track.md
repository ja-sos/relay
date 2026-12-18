# Maintainers' notes: track

Why the files under `plugins/track/` say what they say. No skill reads this file, and it does not
ship with the plugin. Before changing a rule, read its note here.

Headings name the source file by its path under `plugins/track/`. A number such as #67 is an issue
in this repository.

## The plugin

`track` names no plugin that depends on it. Someone who installs it alone must never meet a
reference to a skill they do not have, and a change to a dependent must never need a change here.
A dependent reaches `track` by invoking its skills, never by reading its files: a skill's
`${CLAUDE_PLUGIN_ROOT}` resolves to its own plugin, and installed plugins sit in separate cache
directories.

## skills/backend/SKILL.md

The loader is a skill so that every caller, in this plugin or another, runs it with one line.

The override files are read before the route check because a project that replaces all three GitHub
sections has no use for the check, and may have neither route.

Entries combine one by one so that changing one setting does not mean copying the rest, which then
miss every later fix to the shipped ones.

`base: none` exists because combining by entry has a cost: a Jira project that leaves out one
tracker operation would otherwise run GitHub's. With it, the omission is a stop.

The project's file beats the personal one because a committed setting has to hold in every
contributor's session; otherwise a personal entry overrides it, and only on that machine (#66).

Never run a command the backend does not define, because an improvised equivalent writes to a
tracker the project did not choose.

`pr-issues`, `closes` and `refs` sit in `## Tracker` because they name tracker issues: a project with
Jira issues and GitHub pull requests replaces them along with the tracker.

`<head-owner>` is separate because, in a fork clone, `verify-checkout` answers with the
upstream repository while the branch is pushed to `origin`.

An undefined `wrap-up` is no stop because the skill has finished its work by the time it runs.

## reference/defining-backends.md

`close-fixed` and `close-invalid` each take `none` on their own because a tracker can let a skill
resolve an issue as done while a triager owns "not planned", or the reverse.

`tool:` exists so that a tracker reachable only through an MCP connector needs no CLI and no second
set of credentials.

`<path>` is always a file because a CLI that takes body text on the command line mangles backticks
and fenced blocks through the shell. A `tool:` entry sends `<body>` instead because a tool call has
no shell to redirect a file into.

`list-categories` never prints the `## Categories` labels back because that passes whatever the
tracker holds. `none` records the decision that the tracker has no labels.

`wrap-up`'s placeholders are quoted so an empty value still arrives as its own argument instead of
shifting the ones after it.

`## References` may be committed only where every Document is relative, because an absolute path
names one machine's drive (#67). It stays one section rather than one per path form, because two
would need a rule for merging their rows.

## reference/reference-documents.md

A caller with no issue matches only `*` rows because it has no labels to match.

A relative Document with a `..` segment resolves to nothing because a committed row could otherwise
reach any file on a contributor's machine (#67).

`code-review` receives none of the documents, since the shipped entry takes none. `review-pr` checks
the diff against the clauses itself.

## reference/github.md

Route 1 calls `list_issues` because `get_me` takes no repository, so it does not show that the MCP
account can read this one.

`list-categories` uses `get_label` because `list_label` belongs to the server's `labels` toolset,
which a connection sending no `X-MCP-Toolsets` header does not enable.

`list-mine` reads every page because the assignee filter runs on each page's issues.

`pr-create` needs a second call for the label because `create_pull_request` has no `labels`
parameter. Every pull request is also an issue, so `issue_write` sets it.

`pr-create` always opens a draft, so that marking one ready stays a person's act.

`pr-view` compares owner and name ignoring case because GitHub returns `full_name` in the
repository's own case, while a remote URL keeps the case it was cloned with. The first pass compares
the owner alone because a repository renamed since the clone keeps its old name in `origin`'s URL.
The second separates a fork from its parent where one account owns both.

A `#<n>` in the title and a `<n>-` branch prefix naming an issue are this plugin's convention:
GitHub links neither.

`review-bodies` and `pr-comments` drop bots because a bot delivers its findings as inline threads,
and its summary is boilerplate.

`code-review` with an empty `<target>` runs on `git diff HEAD` because `/code-review` given no
target also diffs the branch against its upstream, per its prompt in Claude Code 2.1.312.

## reference/github-gh.md

Each GraphQL-backed entry carries its REST fallback because cloud sessions refuse GraphQL while
`gh api` on REST paths works. With the fallback left to the session, some improvised REST calls and
others stopped. The first command stays first so a session where GraphQL works keeps its output, and
the fallback runs only on that refusal so that any other failure keeps its own error.

The REST branches page with `page=N` because the cloud environment's guidance says `--paginate` can
stop after the first page without an error. A probe in a cloud session on 2026-12-16 did not
reproduce that.

Tracker entries pass `-R` because they address the issue's repository, which may not be the
checkout's.

`view` runs `gh issue view` without and then with `--comments` because, piped, `--comments` prints
the comments alone.

`list-categories` passes `--limit` because `gh label list` defaults to 30, and `list-mine` sorts
because `gh issue list` defaults to newest first.

`list-open`'s REST branch counts the issues it prints, not the pages it reads, because the `issues`
path returns pull requests too.

`pr-comments` uses the `issues` path because it is the only endpoint returning top-level notes that
belong to no review.

`review-threads` sets `isResolved` to `null` on REST, which has no such field. `address-review`
counts that as unresolved because a resolved thread shown as a row costs one dismissal, while an
unresolved one left out goes unanswered.

## skills/file-issue/SKILL.md

The SHA is recorded because line numbers move, and it keeps `src/hub.c:117` resolvable.

The body's path is spelled in full because a relative one leaves the reader hunting for the
session's scratchpad directory. Filing waits for approval because an issue, once created, can be
closed but not withdrawn.

## skills/review-pr/SKILL.md

The target is stated before any review work because the user cannot see when a message was composed:
an answer that seems to address your latest question may have been typed before it.

The user's own pull request is a stop because its findings call for fixes, not comments.

## skills/address-review/SKILL.md

The spec is resolved because a reviewer may ask for behaviour the pull request was opened to replace.
The code still has that behaviour wherever the change has not reached, so the code argues for the
request, and only the spec says it was replaced. The code still decides what the program does now.

A plan counts only as an issue comment, the one place any tool that plans work can leave it without
this skill knowing that tool.

The pull request body settles no row where it records a deviation, because the side under review
wrote it.

The inventory is the turn's last message because text between tool calls may never be shown.

The question about pre-publish checks is kept apart from asking to publish because asking to push
while verification is undecided inverts the order.

An inline finding is never answered at top level because its thread then stays open and the reviewer
never sees the answer.

## skills/write-deliverables/SKILL.md

A mandated heading is never dropped because an empty one is a signal to its reader.

The steps are re-read for each run because a half-remembered checklist is the failure the skill
exists to prevent. Documents written together share a run because the gate still checks each one's
text.

A mandating skill's contract file ranks below the user's so that a user's override of a type holds
whichever skill asks for it.

The short path is the mandating skill's to name, never the writer's, because a writer under pressure
would always find the document at hand to be short-path work.

The gate restarts at G1 because a fix can introduce a new violation. A CUT is deleted rather than
shortened because a shortened section leaves the skeleton behind.

## skills/claim-audit/SKILL.md

A claim about a running application needs a state read from this session because a screenshot once
showed a button unobstructed while every real click landed on an invisible overlay (#78).

A specification document outranks an issue or plan as the authority on target state, but a claim
resting on an issue or plan alone is still accepted: withholding that until a document was checked
would withhold it in every session with none.

## skills/setup/SKILL.md

It shows each change before writing because the file it edits may be committed and shared.

Writing operations are never run as a check because each one changes the tracker or the forge.

`check-references.sh` converts each file with `pandoc` rather than testing that `pandoc` exists,
because that also fails a format `pandoc` has no reader for, such as `.pdf`.

## hooks/gate-subagent-claim-audit.sh

The script's header carries its reasons.
