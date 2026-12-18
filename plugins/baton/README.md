# baton

Five Claude Code skills that carry one unit of work from a tracker issue to a reviewed pull
request, across sessions that share no context. They run on top of [`track`](../track), which
supplies the tracker, forge and review calls and the skills around a change.

## Install

`relay` is the marketplace; `baton` is the plugin inside it. Installing `baton` installs `track`
too.

```
claude plugin marketplace add ja-sos/relay
claude plugin install baton@relay
```

For cloud sessions, turn on both `baton` and `track` at claude.ai/customize/plugins. The
[marketplace README](../../README.md) covers adding from a clone.

## The skills

Each is invocable as `/baton:<name>`, and each also fires on its own description.

- `investigate-issue` verifies an issue, names its cause, records the approach as a handoff on
  the issue, and starts the implementation run you pick. Named no issue, it picks your next one
  that no handoff covers.
- `write-handoff` posts a handoff a session with none of this context can build from.
- `implement-handoff` turns a handoff into a draft pull request, unattended, and launches
  `review-handoff` on it.
- `review-handoff` reviews that pull request unattended, pushes the fixes it can settle, and
  reports on the issue.
- `self-review` reviews a branch a run produced, with you, before anyone else sees it.

## Settings

Tracker, forge and review settings are `track`'s: `/track:setup` writes them to `track.md`.

baton's own settings live in `.claude/baton.md` for a project and `~/.claude/baton.md` for you,
and `reference/defining-backends.md` lists them. The shipped defaults work on GitHub. Change
them by hand:

- `## Launcher` starts runs: `cloud` and `local` ship.
- `## Run checks` decides which runs check a running application themselves.
- `## Workflow` holds the steps around the work: `verify`, an external reviewer, and extra steps
  after each report.
- `## Assets`, in `~/.claude/baton.md`, names a folder outside every repository that handoffs
  may name files in. Cloud runs cannot read it.
- `## Host`, read from `~/.claude/baton.md` alone, declares whether that machine's desktop is
  free for unattended runs to use.

Upgrading from 0.3.x moves several sections to `track.md`: see `CHANGELOG.md`, 1.0.0.

## Document contracts

The handoff and the Run report are written to the contracts in `reference/doc-types.md`. A type
of the same name in `.claude/doc-types.md` or `~/.claude/doc-types.md` overrides one there.
Overriding `Run report` sets the reader and shape of every report `implement-handoff` and
`review-handoff` post; what each skill requires (`implement-handoff` Step 6, `review-handoff`
Step 6) stays in.

## Requires

- `track`, installed with `baton`.
- A repo with an `origin` remote: `write-handoff` records only a pushed `base`.

## License

MIT. See `../../LICENSE`.
