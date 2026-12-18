---
name: address-review
description: Use when addressing code-review feedback on a pull request this side owns - "/track:address-review", "address the review comments", "handle the PR feedback". Collects every surface feedback lands on, builds an inventory, stops for a ruling, then applies, verifies, publishes, and answers each item where it arrived.
---

# Address review

Turn review feedback on one pull request into changes and answers. Does not apply to reviewing
someone else's pull request, which is `track:review-pr`.

**Goal:** every piece of feedback ends in the change or the answer it calls for, judged against
what the pull request is meant to deliver, and its reviewer can see what became of it.

The steps below serve this goal. Where following a step as written would work against it, tell
the user which step and what following it would cost the goal, and let them rule, rather than
following or skipping it silently.

Invoke `track:backend` first. It loads every operation named below, and says how to run one and
when a failed one stops this skill.

## Step 1 - Resolve the target, and state it

In order:

1. A number in the request - "PR 631", "#631", "pull 631" - is the target: run `pr-view`
   with it.
2. No number: run `pr-view` with an empty `<id>` to get the pull request for the current branch.
3. Still nothing: say so and ask which one.

State the resolved target - number, author, head branch - before anything else runs against
it.

A pull request this side does not own is not this skill's. Stop and switch to
`track:review-pr`.

Then resolve the **spec**, what the pull request was opened to deliver:

1. Run `pr-issues`, then `view` on each issue it returns, in the repository it came with. The
   delivered issues are the spec, or the referenced ones where none is delivered.
2. An issue's comments count where they record the plan or a decision for this work. Where a
   comment only points to a plan elsewhere, read that one with `view` or `view-comment`. Where
   comments hold several plans, the one naming this pull request's head branch, or a name that
   branch extends with a suffix, is the spec, and the latest of those where several do. Where none
   names it, put them to the user with the statement below and take the answer before Step 2.
3. Read the specification documents (`track:backend`, "Specification documents") for those issues.
   They join the spec. A stop while reading them ends the run: report it, then run `wrap-up` as
   `## Done` gives it.

An issue or comment answering not-found is dropped and named in the statement.

State the resolved spec before collecting anything: each issue id, the locator of each plan, and
each document's file name. Where nothing resolves, say "no spec found" and go on, ruling against
the code alone.

## Step 2 - Collect every surface

Run `review-bodies`, `pr-comments` and `review-threads` - all three, before evaluating
anything.

Never pre-filter on resolved state.

## Step 3 - Inventory, then stop

Build the inventory before touching code. One summary body routinely carries several distinct
asks alongside meta-requests - rebase this, split that, prefer another name. Each ask is its own
row, recorded with the surface it came from.

The inventory holds exactly the actionable candidates: every distinct ask from a person, and
every unresolved inline finding. Resolved threads are context for judging related rows, never
rows themselves, and nothing in them is owed an action or a reply. A thread whose `isResolved`
is `null` - a backend that cannot report resolved state - counts as unresolved, and its row
says its resolved state is unknown.

Rule on each row against the spec first, and the code second. Within the spec the specification
documents come first, then the issues and their plans:

- A row a document's clause settles is ruled on that clause, and its verdict quotes it by file
  name, section heading and clause.
- Where two parts of the spec disagree on a row's point - a document and an issue, an issue and
  its plan - the skill does not settle it. The verdict quotes both passages, and the user rules at
  this step's stop.

Where no document bears on a row, it is ruled against the issues and their plans:

- A row asking to keep or restore behaviour the spec replaces is not valid, and its verdict
  quotes the passage that replaces it.
- A row its reviewer calls a product decision, or otherwise leaves open, is not open where the
  spec settles it, and its verdict quotes the passage that does.
- A row the spec says nothing on, or every row where there is no spec, is ruled against the
  code.

The code still decides whether a factual claim about current behaviour holds. Where the pull
request's body records a deviation from an issue or its plan on a row's point, that passage
no longer settles the row, and neither does the body. Name the deviation in the verdict and rule
the row against the code. Where the body records a deviation from a document's clause, the skill
does not settle it: the verdict quotes the clause and the deviation, and the user rules at this
step's stop.

Present the inventory with a verdict on each row - valid or not, and the authority it rests
on - and the action proposed, as the **final message of the turn**. End the turn there with no
tool call after it. A message between tool calls does not satisfy this gate.

## Step 4 - Address

Judge each row's relevance against the spec, where there is one, and its correctness against
the code, and push back with technical reasoning where a suggestion is wrong. Take them one at a time, changing code first.

Verify before publishing, never after.

Ask about any pre-publish check the repo's own instructions leave to a human - one its
`CLAUDE.md` or `AGENTS.md` says to run before publishing, or forbids running unprompted. A check
never asked about leaves this step open rather than merely unused.

Keep that question separate from asking to publish.

## Step 5 - Publish, then answer

Only once verification clears and the user approves, in this order:

1. Push.
2. Run `pr-update` when the changes left the body inaccurate.
3. Answer every Step 3 row in the venue it arrived: an inline finding takes `thread-reply` in its
   own thread, while rows from summary bodies and conversation comments take one `pr-comment`
   covering them.

Answering an *inline* finding at top level is the failure to avoid. Feedback that arrived at top level is answered where it
arrived.

Write the pull request body and every reply under `track:write-deliverables`: the body as a
**PR description** of the branch as it now stands, not of the rounds it went through, and each
reply as a **Review reply**.

## Done

Every inventory row is answered or declined with its reasoning. Report what changed, what was
pushed back on, and anything still open.

Then run `wrap-up` as the last action of the run, with `address-review` as `<skill>`, the pull
request number as `<id>`, and its URL and head branch as `<pr-url>` and `<head-branch>`, from
Step 1's `pr-view`.

Run it where the user declines the push, too.
