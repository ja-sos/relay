# Per-issue calls

`implement-handoff` and `review-handoff` load this file before Step 1. It governs every tracker
call they make once per issue: `started`, `published`, `reviewed` and `stopped`.

## Reports

`published`, `reviewed` and `stopped` each carry a Run report. Running one on an issue is two
calls, in this order:

1. `comment`, with that issue as `<id>` and the report as `<path>`.
2. The backend's entry of that name, with the same `<id>` and `<path>`, and `<pr-url>` for
   `published` and `reviewed`. An entry set to `none` skips this call alone.

A failure of either call is that operation's failure in the walk below. Where the `comment` of a
`stopped` fails, report the stop in the session only.

## The walk

Run the operation **once per issue the header's `issue` line names, in header order**. Each
call takes one issue as its `<id>`, never the list.

Where a call fails, the run stops on it. The report names the operation, the issue it failed
on, and every issue after that one in the list as **not reached**.

`started` runs again from the first issue when a run resumes after a part-way failure, so an
entry for it must be harmless to repeat, or `none`.

## The final-report marker

Every Run report sent through `reviewed` or `stopped` opens with a marker naming that
operation, as its first line:

```
<!-- claude-run-report: reviewed -->
<!-- claude-run-report: stopped -->
```

Its second line is the handoff locator the run opened with, as written in its opening turn:

```
<!-- claude-run-report: reviewed -->
<handoff locator>
```

That covers every `stopped` call: a stop, and `implement-handoff`'s no-change exit, which
finishes its handoff as surely as a review does. `published` carries no marker. The handoff
stays live after it until a `reviewed` or a `stopped` names its locator - from the reviewer the
run launched, or, where `implement-handoff` Step 6 held that launch back or the launch failed,
from a `review-handoff` a person starts on the pull request.

The marker is how `investigate-issue` tells a finished handoff from a live one: a handoff is
finished where a comment opening with the marker names its locator on the second line. A
comment naming another locator says nothing about it, so a report from one stack layer, or
from a run on an earlier handoff for the same issue, never finishes another. The marker is not
the handoff marker, which a Run report still never carries, not even quoted.

## `stopped`

A stop runs `stopped` over the walk above, every call with the same one file: every issue the
run took on hears that it stopped, not just the primary.

A `stopped` that itself fails part-way through the list ends the run there, with the report the
walk gives. Nothing retries it.

A stop inside a `published` or `reviewed` sequence skips the issues that sequence already
reached. Run `stopped` on the issue that sequence failed on and on every one after it, and let
the file name the ones that did get their `published` or `reviewed`.

Two early stops walk a shorter list, or none:

- The stop on an `issue` and `closes` pair of different lengths has a list - `issue` parsed,
  and only the pairing did not. Run `stopped` on every entry of `issue`.
- A stop earlier than that runs `stopped` on the primary alone where only that parsed, and on
  nothing where `view-comment` itself failed on the handoff. The report says which issues went unnamed.
