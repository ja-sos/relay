# GitHub, over the MCP tools

The shipped entries for every section `track:backend` loads. `## Tracker`, `## Forge` and
`## Review` run through the GitHub MCP tools; `github-gh.md` gives the same three sections as
`gh` commands.

Before the first operation, load the tools:

```
ToolSearch select:mcp__github__get_me,mcp__github__issue_read,mcp__github__issue_write,mcp__github__list_issues,mcp__github__add_issue_comment,mcp__github__get_label,mcp__github__create_pull_request,mcp__github__list_pull_requests,mcp__github__pull_request_read,mcp__github__update_pull_request,mcp__github__pull_request_review_write,mcp__github__add_comment_to_pending_review,mcp__github__add_reply_to_pull_request_comment
```

Then pick the route, in this order:

1. Every tool named comes back, `mcp__github__get_me` succeeds, and
   `mcp__github__list_issues {"owner": "<owner>", "repo": "<repo>", "perPage": 1}` returns,
   with `<owner>` and `<repo>` from `verify-checkout` below: this file's sections stand as
   they are.
2. Otherwise, where `command -v gh >/dev/null && gh api user >/dev/null 2>&1` succeeds,
   load `github-gh.md`. It replaces `## Tracker`, `## Forge` and `## Review`, along with every
   note here it does not point back to. `## Categories` and `## Workflow` stay in force.
3. Otherwise keep this file's entries. Each one whose tool did not load, or cannot read this
   repository, is a stop when a skill reaches it and not before. Name the part of route 1 that
   failed - a tool not loaded, `get_me`, or `list_issues` - and `gh` as absent or
   unauthenticated.

## Tracker

- **list-categories:** tool: mcp__github__get_label {"owner": "<owner>", "repo": "<repo>", "name": "<category>"}
- **list-open:**        tool: mcp__github__list_issues {"owner": "<owner>", "repo": "<repo>", "state": "OPEN", "perPage": 100}
- **list-mine:**
  - tool: mcp__github__get_me {}
  - tool: mcp__github__list_issues {"owner": "<owner>", "repo": "<repo>", "state": "OPEN", "orderBy": "CREATED_AT", "direction": "ASC", "perPage": 100}
- **create:**           tool: mcp__github__issue_write {"method": "create", "owner": "<owner>", "repo": "<repo>", "title": "<title>", "labels": ["<category>"], "body": "<body>"}
- **view:**
  - tool: mcp__github__issue_read {"method": "get", "owner": "<owner>", "repo": "<repo>", "issue_number": <id>}
  - tool: mcp__github__issue_read {"method": "get_comments", "owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "perPage": 100}
- **close-fixed:**      tool: mcp__github__issue_write {"method": "update", "owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "state": "closed", "state_reason": "completed"}
- **close-invalid:**    tool: mcp__github__issue_write {"method": "update", "owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "state": "closed", "state_reason": "not_planned"}
- **comment:**          tool: mcp__github__add_issue_comment {"owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "body": "<body>"}
- **view-comment:**     tool: mcp__github__issue_read {"method": "get_comments", "owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "perPage": 100, "page": 1}
- **reachable:**        tool: mcp__github__get_me {}
- **pr-issues:**        op: pr-view <id>
- **closes:**           Closes <owner>/<repo>#<id>
- **refs:**             Refs <owner>/<repo>#<id>

`get_label` is in the default `issues` toolset, so `list-categories` uses it and answers
for one `<category>` at a time.

A `<category>` the repository does not carry comes back not-found: that is this operation's
answer, not a backend failure - the tool loaded and replied. Reserve the stop rule for a tool that never loaded or could not
authorize.

`list_issues` returns at most 100 issues a call, so `list-open` and `list-mine` both page:
pass the response's `pageInfo.endCursor` as `after` while `pageInfo.hasNextPage` is true.
`list-open` stops at 500; `list-mine` reads every page. `issue_read` with
`get_comments` pages with `page` instead: read on while a page comes back with 100 comments.

`list_issues` has no assignee filter. For `list-mine`, keep the issues whose `assignees`
include the `login` that `get_me` returned.

`create` leaves `labels` out of the call where `<category>` is empty. An issue meant to carry no label must not be sent `[""]`.

`comment` returns `{"id", "url"}`, and `url`, the comment's URL, is its locator.

`view-comment` takes the locator apart: `<owner>` and `<repo>` are the two path segments
after the host, `<id>` is the number after `/issues/` and `<comment-id>` the digits of the
trailing `#issuecomment-<n>`. The locator's `<owner>` and `<repo>` replace the derived
ones. The answer is the `body` of the returned comment whose `id` equals `<comment-id>`;
raise `page` by one until it appears. A page of fewer than 100 comments that does not carry it
ends the search with not-found, the answer for a deleted comment.

GitHub answers a repository the credentials cannot read with not-found rather than an access
error ([Troubleshooting the REST API](https://docs.github.com/en/rest/using-the-rest-api/troubleshooting-the-rest-api)),
so a not-found from `view` or `view-comment` on another repository can mean either.

`pr-issues` reads the body, title and head branch out of `pr-view`'s answer. Each place the
body has a GitHub closing keyword followed by `#<id>` or `<owner>/<repo>#<id>` names an issue
the pull request delivers. The keywords are GitHub's nine - `close`, `closes`, `closed`, `fix`,
`fixes`, `fixed`, `resolve`, `resolves`, `resolved` - in upper or lower case, and a colon may
follow one ([Linking a pull request to an issue](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)).
`Refs` in the same position names an issue the pull request only references. A `#<id>` with no
`<owner>/<repo>` takes `verify-checkout`'s repository. Where the body names no issue, a `#<n>`
in the title other than the pull request's own number, and a `<n>-` prefix on the head branch,
each name a delivered issue in `verify-checkout`'s repository.

`closes` and `refs` name the issue's repository as well as its number, since the pull request
may open in another repository, where a bare `#<id>` resolves against that repository's issue of
the same number.

## Categories

| Condition | Category | Body headings |
|---|---|---|
| Code contradicts its documented or intended behavior | bug | `## Effect`, `## Reproduce`, `## Fix` |
| Code is correct; docs are wrong, missing or misleading | documentation | `## Says`, `## Actually`, `## Correction` |
| Code behaves as intended; something new is wanted | enhancement | `## Motivation`, `## Proposal`, `## Constraints` |

## Forge

- **verify-checkout:** { git remote get-url upstream 2>/dev/null || git remote get-url origin; } | sed -E 's#\.git$##; s#.*[/:]([^/:]+/[^/]+)$#\1#'
- **pr-create:**
  - tool: mcp__github__create_pull_request {"owner": "<owner>", "repo": "<repo>", "title": "<title>", "head": "<head-owner>:<branch>", "base": "<pr-base>", "body": "<body>", "draft": true}
  - tool: mcp__github__issue_write {"method": "update", "owner": "<owner>", "repo": "<repo>", "issue_number": <pr-number>, "labels": ["<category>"]}
- **pr-view:**
  - tool: mcp__github__list_pull_requests {"owner": "<owner>", "repo": "<repo>", "state": "open", "fields": ["number", "html_url", "head"], "perPage": 100}
  - tool: mcp__github__pull_request_read {"method": "get", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **pr-update:**       tool: mcp__github__update_pull_request {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>, "body": "<body>"}

`verify-checkout` prints `<owner>/<repo>` from the `upstream` remote's URL, or from
`origin`'s where there is no `upstream`, in HTTPS, SSH and proxied forms alike, with no
GitHub call. `pr-create` and `pr-view` name the branch by `<head-owner>`.

`pr-create` returns its **first** call's `{"id", "url"}`, and `url` is the pull request's
URL; the second call returns nothing the caller keeps. The pull request exists from the
first call on, so a failed label call leaves it open and unlabelled.

Fill `<pr-number>` from the last path segment of the first entry's `url`.

Skip the second call entirely where `<category>` is empty - a pull request meant to carry no
label must not be sent `[""]`.

`"draft": true` is unconditional.

`pr-view` with an `<id>` runs only its second entry. With `<id>` empty, the first lists the
open pull requests and the caller picks out the current branch's in two passes:

1. Keep each one whose `head.ref` equals `<branch>` exactly and whose `head.repo.full_name`,
   up to the `/`, equals `<head-owner>` ignoring case.
2. Where the first pass kept more than one, keep only those whose whole
   `head.repo.full_name` equals `origin`'s `owner/name` ignoring case, which this prints:

   ```
   git remote get-url origin | sed -E 's#\.git$##; s#.*[/:]([^/:]+/[^/]+)$#\1#'
   ```

   Where this pass keeps none, stop and report the numbers the first pass kept: the branch's
   pull request cannot be told apart from them.

A match's `number` is the second entry's `<id>`. The list pages with `page`: read on while a
page comes back with 100 pull requests, and run both passes over every page read. No match
across them means the branch has no open pull request.

The entry passes no `head` filter because, over REST, that filter returns `[]` in a fork
whose owner also owns the parent, which reads as "no open pull request" for a branch that
has one.

A 403 naming `add_repo` means the session holds no grant for the repo, not that the
credentials are wrong. Attach the repo at `access: push`; the read default covers neither
the API calls nor the push.

## Review

- **review-list:**     tool: mcp__github__pull_request_read {"method": "get_reviews", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **review-post:**
  - tool: mcp__github__pull_request_review_write {"method": "create", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
  - tool: mcp__github__add_comment_to_pending_review {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>, "subjectType": "LINE"}
  - tool: mcp__github__pull_request_review_write {"method": "submit_pending", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **review-bodies:**   tool: mcp__github__pull_request_read {"method": "get_reviews", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **pr-comments:**     tool: mcp__github__pull_request_read {"method": "get_comments", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **review-threads:**  tool: mcp__github__pull_request_read {"method": "get_review_comments", "owner": "<owner>", "repo": "<repo>", "pullNumber": <id>, "perPage": 100}
- **thread-reply:**    tool: mcp__github__add_reply_to_pull_request_comment {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>, "commentId": <comment-id>, "body": "<body>"}
- **pr-comment:**      tool: mcp__github__add_issue_comment {"owner": "<owner>", "repo": "<repo>", "issue_number": <id>, "body": "<body>"}

`review-bodies` and `pr-comments` drop bots.

`review-post` reads the payload file at `<path>` and spreads it over three calls. The
payload carries the summary and every inline comment:

```json
{"commit_id": "<the pull request's head SHA>",
 "event": "COMMENT",
 "body": "<summary>",
 "comments": [{"path": "<file>", "line": 42, "side": "RIGHT", "body": "<finding>"}]}
```

The first call opens a pending review, adding the payload's `commit_id` as `commitID`. The
second runs once per `comments` entry, adding its `path`, `line`, `side` and `body`, and
`start_line` as `startLine` for a multi-line comment. The third submits, adding the
payload's `event` and `body`. `commit_id` is required and a push invalidates every anchor
built against an older one. A review left pending is invisible, so a failure after the
first call is a stop, and its report says a pending review is open on the pull request for
the user to submit or discard in GitHub.

The user objects these tools return carry a `login` and no `type`. For `review-bodies`,
keep the reviews with a non-empty `body` whose author's `login` does not end in `[bot]`; for
`pr-comments`, the comments whose author's `login` does not end in `[bot]`.

`review-threads` returns each thread's `is_resolved` and its comments, which carry an
`html_url` but no numeric id. The `<comment-id>` `thread-reply` takes is the number after
`#discussion_r` in a thread comment's `html_url`.

## Workflow

- **code-review:**      skill: /code-review <target>
- **wrap-up:**          none

`code-review` reviews the pull request number or branch `<target>` names. Where `<target>` is
empty, run it as `/code-review git diff HEAD`, which reviews the uncommitted changes alone. It
ignores `<spec>`: `/code-review` checks correctness, not what the change was meant to deliver.
