# GitHub backend

The shipped entries for the sections baton reads from `baton.md`. Override any of them in
`.claude/baton.md` or `~/.claude/baton.md`, to the contract `defining-backends.md` sets. Issues,
pull requests and reviews are `track`'s, and `track:backend` loads them.

## Launcher

Each entry takes `<skill>` and `<args>` and appends `launcher=<entry name>`, per
`defining-backends.md`, `## Sections`.

- **cloud:** starts one cloud session on `<owner>/<repo>` whose opening prompt runs
  `baton:<skill>` with `<args>`. No routine takes part: a launch lists, creates, updates and
  fires none, through `RemoteTrigger`, `list_triggers`, `fire_trigger` or any other tool.

  isolation: own-environment

  The opening prompt, with `<skill>` and `<args>` filled in:

  ```
  This is a cloud run. Invoke the `baton:<skill>` skill with the text of the launch-payload below, verbatim, as its arguments.
  <launch-payload>
  <args> launcher=cloud
  </launch-payload>
  ```

  Start the session with `create_session` where this session has it, and with `claude --cloud`
  where it does not:

  - **`create_session`**, the `claude-code-remote` server's tool, named
    `mcp__claude-code-remote__create_session` or `mcp__Claude_Code_Remote__create_session` by
    harness build. Look for it in the tools this session already carries first: a loaded tool
    is not deferred, so `ToolSearch +remote create_session` does not return it. Search only
    where it is not already loaded. One call:

    ```json
    {"source_url": "https://github.com/<owner>/<repo>",
     "model": "<the model this session is running>",
     "permission_mode": "auto",
     "title": "<implement or review> <owner>/<repo>",
     "prompt": "<the opening prompt above>"}
    ```

  - **`claude --cloud`**, run from `<repo root>`, whose `origin` names the repository the
    session starts on. Run from the Bash tool, `--cloud` exits with `Error: --cloud requires an
    interactive terminal.`, so write the command to a script and run that under `script`:

    ```
    cat > <scratch dir>/launch.sh <<'LAUNCH'
    #!/bin/sh
    cd <repo root> && claude --cloud '<the opening prompt above>' --model <the model this session is running> --permission-mode auto
    LAUNCH
    chmod +x <scratch dir>/launch.sh
    timeout 90 script -qec <scratch dir>/launch.sh /dev/null
    ```

    The prompt follows `--cloud` directly, as its argument; a flag in that place fails with
    `Error: --cloud requires a description.` Single quotes keep the shell from expanding the
    prompt's backticks. A launch prints `Created cloud session: <title>` and a
    `View: https://claude.ai/code/session_...` line, and that URL is what the launch returns.

  `<repo root>` is resolved as the `local` entry resolves it.

  A session can launch through this entry where it carries `create_session`, loaded or found
  by `ToolSearch`, or where `command -v claude` succeeds. Step 1 of `implement-handoff`, and of
  `review-handoff` where the header carries `next`, checks that and stops where neither holds.

  Every route asks for `auto`. Whether `claude --cloud` starts its session in the mode
  `--permission-mode` names has not been observed. `create_session` cannot give the new session a mode
  more permissive than the launching session's own, so a session that carries `create_session`
  and runs in neither `auto` nor `bypassPermissions` cannot launch through this entry, and
  neither can one that cannot tell its mode. A session in `auto` carries an "Auto mode" system
  reminder in its context. The same Step 1 checks stop on either case, and the launch does not
  fall back to `claude --cloud`.

  A launch that fails is reported, naming both tools, and is never retried through a routine.

  **A handoff with an `assets` line stops under this entry** (`implement-handoff` Step 1);
  launch it with `local`.

- **local:** `cd <repo root> && claude --bg --permission-mode auto "/baton:<skill> <args> launcher=local"`

  isolation: shared-host

  The skills create the run's worktree under `.claude/worktrees/`, and an unignored path
  leaves it in `git status`, where an autonomous `git add -A` commits it. Check the repo
  ignores it first:
  `git -C <repo root> check-ignore -q .claude/worktrees/ || echo "add .claude/worktrees/ to <repo root>/.gitignore first"`.
  A `.gitignore` that keeps a tracked `.claude/settings.json` visible ignores the contents
  rather than the directory - `.claude/*` with `!.claude/settings.json` - so `.claude/`
  itself tests as unignored while `.claude/worktrees/` does not.

  `<repo root>` is the root of the checkout of the repository the handoff's `repo` line names.
  Where that is the repository this session is in, it is the current checkout's root,
  `git rev-parse --show-toplevel`. Where it is another repository, it is that repository's
  `## Repositories` path in `track.md`; a missing row stops this launch. The ignore
  check above takes the same root.
  `--bg` and `--print` conflict. The command returns a short id taken by
  `claude agents --json`, `claude logs <id>` and `claude stop <id>`.

  This is the shipped entry that can resolve a handoff's `assets` line: the run is a local
  session, so it reads `~/.claude/baton.md` and with it the `## Assets` root. That holds only
  where the machine running the command is the one whose `~/.claude/baton.md` defines the root
  and holds the files - `<repo root>` moves the run between checkouts, never between machines.

  The command grants no access of its own. It starts an ordinary session, so the asset root is
  read under whatever permissions that machine already gives a session for paths outside the
  checkout; where the harness prompts for them, an unattended run has nobody to answer.
  Settle that access on the machine before pointing a handoff's `assets` line at it.


## Run checks

- **launchers:** `cloud`
- **driver:** Playwright, for a web app, where it is installed; otherwise whatever Claude Code's
  `run` skill picks for the project.
- **shared-host rules:**
  - Ports come from the handoff's `run-checks` port range where the run uses it, and are free
    ports otherwise: a port is used only after a check that nothing listens on it.
  - Before any reading counts, confirm that the app reached serves the run's own worktree - a
    response that carries something only this worktree's change produces, or a process listing
    whose working directory is this worktree. A server that failed to bind exits while the port
    keeps answering from another run's checkout.
  - A browser starts with a fresh profile in a directory of its own, and with `--no-remote`
    where the browser takes it, so it never attaches to a browser another run started.
  - Every process a check starts is stopped before the run moves on, and the run confirms its
    ports are free again.
  - A port block is 20 ports wide, starting at 20000: 20000-20019, 20020-20039, and so on. The
    app's ports and the browser's debugging port all fall inside the run's block.

`launchers` is `cloud` alone, so a `local` run - and a run started by hand, which reads as
`launcher=local` - checks nothing until a project adds `local` to its own `## Run checks`.
`defining-backends.md` says what each entry governs.

The `shared-host rules` do not say how one run at a time drives the desktop, so no `shared-host`
run drives it - not even on a machine whose `~/.claude/baton.md` declares `## Host` `dedicated` -
until a project's own `## Run checks` adds that rule. `## Host` in `defining-backends.md` gives
the whole condition.

`driver` matches what the cloud environment carries: Chromium and a matching Playwright come
pre-installed there.


## Workflow

- **started:**          none
- **verify:**           repo-tests
- **stack-link:**       none
- **request-reviewer:** none
- **review-wait:**      10
- **published:**        none
- **reviewed:**         none
- **stopped:**          none

`published`, `reviewed` and `stopped` are `none` because every run report is already posted
with `comment` (`per-issue-calls.md`). `started` is `none` too.

`stack-link` is `none`: `pr-create` opens each layer against the branch below it through
`<pr-base>`, and registers no GitHub Stack. The `gh stack` extension creates Stacks
([github/gh-stack](https://github.com/github/gh-stack)); a project that uses it defines
`stack-link` to `defining-backends.md`'s contract.

`verify` is `repo-tests` (`defining-backends.md`).

`request-reviewer` is `none`. Either form below turns on `review-handoff` Step 3's external
review, which requests the reviewer and waits up to `review-wait` minutes for it. Pick the form
your sessions can run:

- `tool: mcp__github__request_copilot_review {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}`
- `gh pr edit <id> --add-reviewer @copilot`

Copilot's reviews carry the login `copilot-pull-request-reviewer[bot]` in `review-list`.
