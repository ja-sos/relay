---
name: review-pr
description: Use when reviewing someone else's pull request - "/track:review-pr", "review PR 631", "review this PR", "go through the PR and comment". Resolves the target, reviews its diff, drafts the findings for approval, and posts them as one review only on an explicit go-ahead.
---

# Review PR

Review someone else's pull request and leave the findings on it. Does not apply to a pull request
the user authored, whose findings become fixes rather than comments.

**Goal:** the pull request's author gets findings on whether the change does what it sets out
to do and is correct, each one they can act on. Weigh every finding by what it changes about
that.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

Invoke `track:backend` first. It loads every operation named below, and says how to run one and
when a failed one stops this skill.

## Step 1 - Resolve the target, and state it before reviewing

In order:

1. A number in the request - "PR 631", "#631", "pull 631" - is the target: run `pr-view`
   with it.
2. No number: run `pr-view` with an empty `<id>` to get the pull request for the current branch.
3. Still nothing: say so and ask which one.

Never fall back to the local branch diff: it is not a pull request.

State the resolved target - number, author, head branch - before any review work, and never
announce one target then switch to another inside the same turn. State the target first and let them correct it.

A pull request the user authored is a stop. Tell them so, and offer to run the `code-review`
operation on it, with the findings reported here rather than posted.

Then read the specification documents (`track:backend`, "Specification documents"). The issue set
is the issues `pr-issues` returns as delivered, or the referenced ones where it returns none
delivered. A stop while reading them ends the review: report it, then run `wrap-up` as Step 5
gives it.

## Step 2 - Review

Run `code-review` with the pull request number as its `<target>`, and the issues in Step 1's issue
set as its `<spec>`.

Where Step 1 read documents, check the diff against each clause in them that bears on it:
`code-review` received none of them. A diff that contradicts a clause is a finding, and its
inline comment quotes the clause by file name, section heading and clause.

Every claim in the pull request body is an unverified assertion. What was tested, why an approach
was chosen, which edge cases are covered: check each against the diff. A body never resolves a
finding.

## Step 3 - Draft, and post nothing

Write the payload to a file, shaped as the note on `review-post` describes.

Write every piece of text that ships under `track:write-deliverables` - the summary and each
inline comment alike.

Then show the user that text and stop.

## Step 4 - Post on an explicit go-ahead

The go-ahead names the action. Nothing else counts - not a message that merely mentions the pull
request, not a correction to the target, not silence, not an offer of yours going unanswered.

Run `review-list` first. Where a review already stands, say it is there and ask whether to add
another or edit it.

Re-read the head SHA for `commit_id` immediately before posting, as the `review-post` payload
requires. Then run `review-post` once, and report the review URL with which
anchors landed.

## Step 5 - Wrap up

Run `wrap-up` as the last action of the run, with `review-pr` as `<skill>`, the pull request
number as `<id>`, and its URL and head branch as `<pr-url>` and `<head-branch>` - both from
Step 1's `pr-view`.

Run it where the user declines to post, too.

## Red flags

- Reviewing before the resolved target has been stated.
- Reading a go-ahead out of a message that never named posting.
- A second `review-post` call to correct the first.
- A finding dropped because the pull request body says it was handled.
