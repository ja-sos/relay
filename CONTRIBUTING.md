# Contributing

A pull request that adds or changes a skill adds or updates that skill's eval cases too. A case runs
the skill in a fresh session and grades what it did.

## Which cases a change needs

| Change | Cases |
|---|---|
| A new skill | one for what it produces, and one for each point where it must stop or ask the user |
| A skill behaves differently | one that fails on the old text and passes on the new; update every case whose expected outcome changed |
| A fixed defect | one that reproduces it |
| Wording that changes no behaviour | none; run the skill's existing cases |

A reference file, hook or script counts as part of each skill that uses it.

## Write a case

Each case is a directory, `plugins/<plugin>/evals/<skill>-<behaviour>/`. Copy the nearest one in
`plugins/track/evals/`; [Test plugins with evals](https://code.claude.com/docs/en/plugin-evals)
gives every field.

- **`prompt.md`** is what a user would type. Never tell the skill the behaviour under test.
- **`scaffold.sh`** builds the workspace. Where the skill reaches a tracker or forge, have it write the
  plugin's settings file (`.claude/track.md` for `track`) with `- **base:** none` in `## Tracker`,
  `## Forge` and `## Review`, and a local command for each operation the case reaches. No case may
  reach a real tracker.
- **Operations that write** print `stub-post <operation>` and write nothing. A case for a skill that
  must wait for approval has a `tool_used` grader on `Bash` with `input_match: 'stub-post'` and
  `max: 0`.
- **A `baton` case** loads `track` beside it: `plugins: ["../..", "../../../track"]` in `case.yaml`.
- **`graders/`** use `regex`, `file_exists` or `tool_used` wherever one can decide the point. Use `llm`
  for the rest, and list each condition for PASS.

Four things fail inside an eval session under the grants in "Run them":

- `git` commands. Give the commit SHA in the prompt, or the diff as a file.
- Edits under `.claude/`. Grade the change the skill proposes instead.
- A shell command writing a file in the workspace. Stubs print instead.
- Exit codes. Every shell command exits 1, so a skill must not decide on one alone.

## Run them

From the repository root, one case once, then the whole plugin:

```
claude plugin eval plugins/track --scaffold --no-publish --runs 1 --case 'review-pr*' --allow-tools Bash Write Edit
claude plugin eval plugins/track --scaffold --no-publish --allow-tools Bash Write Edit
```

`baton` cases load `track` from outside `plugins/baton`, which the eval allows only with the
repository root as its target:

```
claude plugin eval . --eval-dir plugins/baton/evals --scaffold --no-publish --allow-tools Bash Write Edit
```

`--scaffold` runs each `scaffold.sh` as you, outside the sandbox: read the ones you did not write.
Without `--no-publish`, the report is published to claude.ai where your account supports it.
Every run is a full session on your own account, and the second command starts six per case, so it
can use up a usage limit.

- PASS: every case of each skill you changed scores 1.00 under `WITH`.
- FAIL: a case scores lower, or scores the same under `W/OUT`, the run without the plugin. The second
  kind does not test the plugin: tighten its graders.
