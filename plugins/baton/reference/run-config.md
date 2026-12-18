# Baton's run settings

The baton skills read their own settings from `baton.md`: how a run is launched, what it checks,
and the steps it runs around the work. Every tracker, forge and review call is `track`'s,
configured in `track.md` and loaded by `track:backend`; `/track:setup` writes those. The
skills ship GitHub defaults for both, so a GitHub repo needs no configuration.

## Where overrides live

The skills read up to three files, in this order, through `scripts/load-settings.sh`:

```
${CLAUDE_PLUGIN_ROOT}/reference/run-config.md          shipped defaults: # Shipped settings, below
~/.claude/baton.md                                      personal defaults across all projects
.claude/baton.md                                        project settings; committed, so an unattended run sees them
```

A `##` heading is the key. For each heading, a later file's section replaces that heading's
section in every earlier file, **wholesale** - not entry by entry. So the project file's section
replaces the personal file's, and either replaces the shipped default. Overriding one entry of
`## Workflow` means restating all of them; an omitted entry is undefined, not inherited.

A project section therefore hides the personal section of the same heading entirely,
including every entry the project section does not restate. A personal section applies in a
project only under a heading the project's own file does not carry.

`## Host` is the one exception. Only `~/.claude/baton.md` supplies it: a `## Host` in
`.claude/baton.md` is ignored, and does not replace the personal one. A committed `dedicated`
would hand every contributor's desktop to unattended runs (`## Host`, below).

A setting an unattended run must use goes in `.claude/baton.md`.

### Settings that moved to `track`

`## Tracker`, `## Categories`, `## Forge`, `## Review`, `## References` and `## Repositories`
belong in `track.md`, beside the `baton.md` that held them: `.claude/track.md` for a project
file, `~/.claude/track.md` for a personal one. So do the `code-review` and `wrap-up` entries of
`## Workflow`. A `stack-link` entry stays in baton, under `## Workflow`.

`post-handoff`, `has-handoff` and `fetch-handoff` no longer exist: a handoff is always a tracker
comment, posted with `comment` and read with `view` and `view-comment`. A `published`,
`reviewed` or `stopped` entry that posts a comment posts each report twice, since the run
already posts it (`run-rules.md`, "Per-issue calls").

`load-settings.sh` stops the skill where `baton.md` still holds any of these, naming each line.

## Sections

| Section | Supplies |
|---|---|
| `## Launcher` | how an implementation run, and the review of its pull request, are started |
| `## Run checks` | which launchers' runs check a running application themselves, the driver they use, and the rules that keep runs sharing one host apart |
| `## Workflow` | the steps the runs take around the work: marking it started, verifying it, registering a stack layer, requesting an external reviewer, and extra steps after each report |
| `## Assets` | the local root of the one folder outside every repository that a handoff's `assets` line names paths under. Optional |
| `## Host` | whether this machine's desktop is free for runs to open windows on. Optional, and read from `~/.claude/baton.md` alone |

Every `## Launcher` entry launches one of two skills, and takes two placeholders: `<skill>`,
`implement-handoff` or `review-handoff`, and `<args>`, what that skill is started with - the
handoff locator for `implement-handoff`, and the locator and the pull request URL,
`<locator> <pr-url>`, for `review-handoff`. Every entry sends `/baton:<skill> <args>` and
appends `launcher=<its own name>`, so the run knows which entry started it. A run reads the
handoff and nothing the starting session holds, so an entry that passes context instead of
those arguments starts a session with no work to do. Passing context *beside* them fails the
other way: the prompt arrives as a user turn, so a suggestion copied into it outranks the
handoff section it was copied from.

Entries also run unasked inside unattended runs (`implement-handoff` Step 6, `review-handoff`
Step 6), so each must be runnable there - see **Tools an unattended run needs**. An entry's
notes say what a session needs to launch through it, and how to check that without launching;
the skills run that check at Step 1.

Each entry's notes also carry one `isolation` line:

- `isolation: own-environment` - every session the entry starts gets a machine or container of
  its own, so no two runs contend for its ports, browser debugging ports or local services.
- `isolation: shared-host` - sessions the entry starts can run side by side on one machine.

**An entry that carries neither line counts as `shared-host`.** A backend restating
`## Launcher` from before this line existed therefore runs every shared-host rule under
`## Run checks` until it declares `own-environment`.

`## Run checks` decides whether an unattended run checks the items of a handoff's "Not
verified here" list against a running application, and how. It holds three entries, all values
the skills read rather than commands they run:

- **launchers:** the `## Launcher` entries whose runs execute run checks. **It is a gate, not a
  preference.** A run executes run checks only where its `launcher=` value is in this list **and**
  the handoff carries a `run-checks` header line (`handoff-format.md`, "The header"). Otherwise
  every item stays under `## Not verified here` for a person. A run started by hand reads as
  `launcher=local`, so under a list without `local` it runs none.
- **driver:** what drives the application - a browser automation library for a web app, say,
  or the project's UI test suite for a native desktop application - and what the run falls back
  to where that is absent.
- **shared-host rules:** how a run keeps clear of other runs on one host: which ports it may
  use, how it confirms the app it reached serves its own worktree, how a browser is started
  clean, and that every process a check starts is stopped. They also fix the width and start of
  the port blocks `investigate-issue` assigns. Where any `shared-host` run is to drive the
  desktop, they also say how one run at a time drives it - a lock in the project's UI test
  harness, say (`## Host`). They bind every run whose launcher is
  `shared-host`. A run under an `own-environment` launcher still stops every process its checks
  started.

A run whose `launcher=` is listed but differs from the launcher its handoff's `run-checks` line
names ignores that line's port range. Under a `shared-host` launcher it picks free ports by the
shared-host rules; `investigate-issue` cannot see a run started later by hand, so those rules
hold at run time whatever the investigation assigned.

Run checks are no check failure. An item that fails, or that the run cannot drive, stays under
`## Not verified here` with what the run observed, and never enters `run-rules.md`, "Check
failures".

A project overrides the section in its committed `.claude/baton.md`, restating all three
entries: the section is replaced wholesale (`## Where overrides live`), and a setting an
unattended run must use belongs in the committed file.

`## Assets` is optional as well. It holds a single entry, the
absolute path of the one folder outside every repository that a handoff may name files in:

- **root:** `/home/you/baton-assets`

A handoff lists what it needs on its `assets` header line, as paths relative to that root. The entry
is a value the skills read, as `review-wait` is, rather than a command they run: skills resolve each
listed path under `root`, which must be an absolute path to a directory that exists.

Listed paths follow the validity rule in `handoff-format.md`, "The header". That rule is read off
the path's text, so it bounds what a handoff may *write*, not where the filesystem ends up: a
symlink under `root` resolves wherever it points, for `test -e` and for the read alike. The folder
is therefore trusted as far as its contents are - it is one folder on one machine, filled by the
person who configured it.

The section belongs in `~/.claude/baton.md` rather than the
committed `.claude/baton.md`. A backend with no
`## Assets` resolves nothing and runs no check for a handoff carrying no `assets` line.

The `cloud` launcher cannot resolve the section. A handoff carrying `assets` belongs to `local`, or
to a launcher of the project's own that starts the run on the machine whose `~/.claude/baton.md`
defines the root.

Runs treat the folder as read-only (`handoff-assets.md`, `## May not do`).

`## Host` is optional too. It describes the machine the run is on rather than the project, and
holds a single entry:

- **desktop:** dedicated

`dedicated` claims two things: no person works at this machine's desktop, and sessions on the
machine can open windows on it. `shared` says the opposite. A missing section, a missing entry
or any other value counts as `shared`. A `cloud` run never sees a personal file, so it counts as
`shared` too.

The section is read from `~/.claude/baton.md` alone (`## Where overrides live`), so a run reads
the setting of the machine it is on: a run started by hand on a dedicated VM and one on a
person's own machine are both `launcher=local`, and only the first may use the desktop. The
setting belongs to the machine rather than to a `## Launcher` or `## Run checks` entry, since a
committed section of either would hide the personal one, and one declaring `local` dedicated
would cover every contributor's machine.

**A run may drive the desktop only where both hold:**

- its machine's `## Host` says `desktop: dedicated`;
- its launcher is `own-environment`, or the loaded `## Run checks` `shared-host rules` say how
  one run at a time drives the desktop. The shipped rules do not, so no `shared-host` run drives
  it until a project's own rules do. This condition sits in the contract rather than in the
  shipped rules because a project restating `## Run checks` would not receive a rule added only
  to the shipped section.

Driving the desktop covers two things, and the skills point here for both:

- **Desktop items.** A "Not verified here" item marked `(desktop)` (`write-handoff` Step 3) is
  checked only by a run that may drive the desktop, and only where `## Run checks` lets that run
  check anything: its `launcher=` is in `launchers` and the handoff carries a `run-checks` line.
  Otherwise it stays under `## Not verified here` for a person.
- **Desktop commands.** A handoff command marked `(desktop)` runs only in a run that may drive the
  desktop. **Elsewhere it is skipped, not failed:** it spends no fix attempt, never enters
  `run-rules.md`, "Check failures", does not stop the run and does not hold back the commit. The
  pull request body names each skipped command under `## Not verified here`, with each acceptance
  criterion it alone proves.

The run alone decides, from its own machine's `## Host`. A handoff carries desktop items and
commands whatever the investigating machine's `## Host` says.

## Operations

Entries are written and run as `track:backend`, "Running an entry", says, with three
differences:

- `review-wait` is a value the skills read, not a command: a number of minutes.
- `verify` takes one literal besides a command, `repo-tests`, in the table below.
- `none` is valid for `started`, `stack-link`, `request-reviewer`, `published`, `reviewed` and
  `stopped` only. Any other operation set to `none` is undefined, and every skill treats an
  undefined operation as a stop.

| Value | Meaning |
|---|---|
| `repo-tests` | run the repo's full test command, as the run finds it. Valid for `verify` only - anywhere else it is a shell command, and no such binary exists |

`repo-tests` is a literal the skills recognise rather than a command they run. It is `verify`'s
shipped value, and a project that mandates a sequence of its own - a formatter pass, then a
test-and-lint target - writes that sequence here instead. A sequence that rewrites files does so
before any of its checks. In a repo with no test command it passes with nothing run, and the
handoff's own commands are the only thing checking the change.

`none` is not among `verify`'s values.

Entries take the placeholders `track:backend` derives, with one addition: on a `## Launcher`
entry, `<owner>` `<repo>` are the **handoff's** `repo` line, split at the slash. The entry starts
a run for that repository, in a session that is not in it yet. On `request-reviewer` and
`stack-link` they are the checkout's repository; on the others, the issue's.

| Operation | Substitutes |
|---|---|
| `started` | `<id>` |
| `verify` | - |
| `stack-link` | `<id>` `<pr-url>` `<pr-base>` |
| `request-reviewer` | `<id>` |
| `review-wait` | - |
| `published` | `<id>` `<path>` `<pr-url>` |
| `reviewed` | `<id>` `<path>` `<pr-url>` |
| `stopped` | `<id>` `<path>` |

`<pr-base>` is the handoff's `pr-base` line, or `<default-branch>` where that line is absent,
and is never empty. `<category>`, which `pr-create` takes, is the label the handoff's `category`
line names, and is empty where that line is absent.

`stack-link` registers a pull request as one layer of a stack, and is called only for a
handoff carrying `pr-base`. `<pr-url>` is what `pr-create` returned and `<pr-base>` the branch
below. It runs once per pull request, so `<id>` is the **primary** issue - the first entry of
the header's `issue` line.

Callers run `started`, `published`, `reviewed` and `stopped` once per issue the handoff's header
names (`run-rules.md`, "Per-issue calls"), so `<id>` is always one issue and no entry needs anything
added to handle a bundle. `published`, `reviewed` and `stopped` run after the run has posted its
report with `comment`: they are extra steps, such as moving a ticket, and `none` posts the report
alone.

`started` runs again from the first issue when a run resumes after a part-way failure, so an
entry for it must be harmless to repeat.

`stopped` also carries the no-change exit (`implement-handoff` Step 2), which is no failure.
**A `stopped` that moves a ticket's state needs to account for that**: an entry that sends a
ticket to Blocked will send it there on a successful run too.

`verify` takes no placeholders.

`review-wait` is how long `review-handoff` Step 3 waits for the reviewer `request-reviewer` asked
for, counted from the request. The cap is 60. `review-handoff` is the only skill that runs
`request-reviewer` or reads `review-wait`.

## Example

Turning the external reviewer on, and logging time after the pull request is published. The
block shows the three entries that change; the heading replaces the section whole, so restate
the other five exactly as `# Shipped settings` ships them:

```markdown
## Workflow

- **request-reviewer:** tool: mcp__github__request_copilot_review {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}
- **review-wait:**      20
- **published:**        tool: jira_add_worklog {"issueKey": "<id>", "comment": "Shipped <pr-url>"}
```

## Checks

| Check | Test |
|---|---|
| Section loads | `sh ${CLAUDE_PLUGIN_ROOT}/scripts/load-settings.sh` prints the section and exits 0 |
| Heading depth | `##`; `#` and `###` do not match |
| Entries complete | every operation the section owns is present |
| Runs standalone | paste the command with real values into a shell; it must succeed there first. A literal - `none`, `repo-tests`, `review-wait`, `## Assets`'s `root`, `## Host`'s `desktop` - is not a command and is exempt. So is `verify` whatever its value: its sequence may rewrite files |
| Launcher tools load | for each `## Launcher` entry, the check its notes give passes in the kind of session that launches through it |
| Agent entries dispatchable | every `## Launcher` entry that names `allowed_tools` at all names both `Agent` and `Task` |

Settings are done when every row passes.

## Tools an unattended run needs

A cloud session can have the `mcp__github__*` tools and no `gh`. A cloud run whose `## Launcher`
entry's `allowed_tools` held only `Bash`, `Read`, `Write`, `Edit`, `Glob`, `Grep` and `Skill` loaded
`ToolSearch` and the GitHub MCP tools it needed, and called them with no permission denial.

`implement-handoff` and `review-handoff` add the subagent dispatch tool to that need. Harness
builds differ on that tool's name - `Agent` in some, `Task` in others - so a `## Launcher` entry
that names `allowed_tools` at all names both and lets a build ignore the name it does not
carry. Without them, runs stop at their dispatch-tool check.

A `## Launcher` entry that names `allowed_tools` at all names `EnterWorktree` and
`ExitWorktree`, which both runs call - an entry that starts the session in a worktree already,
`claude --worktree` among them, included.

A `cloud` entry adds whatever tools it itself is written with. The shipped one starts the session
with the `claude-code-remote` server's `create_session`, or with `claude --cloud` through `Bash`
where the session has no `create_session` (`# Shipped settings`, `## Launcher`). **Every** cloud
`implement-handoff` run needs one of those, not only a stacked one, and so does a cloud
`review-handoff` run carrying `next`: both launch through this entry from inside the run
(`implement-handoff` Step 6, `review-handoff` Step 6). A cloud session can carry `create_session`
already loaded, and `ToolSearch` does not return a loaded tool, so an entry that finds it by search
alone reports it missing there.

A `local` entry needs nothing beyond `Bash`, but it starts a session on the machine the
launching run is on, and that is the constraint a stack's `next` has to be written around.
Launched from a developer's own checkout it is the cheaper route; launched from inside a cloud
run, it puts the new session in a container that is reclaimed when that run ends, and the
launch reports success either way because the command returns before the session does. So a
stack whose layers run in the cloud names `cloud` in every `next` line, `local` only where
every run is on one long-lived machine, and the two are not mixed down a stack.

A hand-started run in a cloud session launches its reviewer through `local`, into that
container, under the constraint above.

The external reviewer's wait needs only `Bash` (`review-handoff` Step 3).

# Shipped settings

The shipped entries for the sections baton reads from `baton.md`. Override any of them in
`.claude/baton.md` or `~/.claude/baton.md`, to the contract in `run-config.md`. Issues,
pull requests and reviews are `track`'s, and `track:backend` loads them.

## Launcher

Each entry takes `<skill>` and `<args>` and appends `launcher=<entry name>`, per
`run-config.md`, `## Sections`.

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

  - **`claude --cloud`**, run from `<repo root>`, whose `origin` names the repository the session
    starts on. Run from the Bash tool, `--cloud` exits with
    `Error: --cloud requires an interactive terminal.`, so write the command to a script and run
    that under `script`:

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
  `--permission-mode` names has not been observed. `create_session` cannot give the new session a
  mode more permissive than the launching session's own, so a session that carries `create_session`
  and runs in neither `auto` nor `bypassPermissions` cannot launch through this entry, and neither
  can one that cannot tell its mode. A session in `auto` carries an "Auto mode" system reminder in
  its context. The same Step 1 checks stop on either case, and the launch does not fall back to
  `claude --cloud`.

  A launch that fails is reported, naming both tools, and is never retried through a routine.

  **A handoff with an `assets` line stops under this entry** (`implement-handoff` Step 1);
  launch it with `local`.

- **local:**
  `cd <repo root> && claude --bg --permission-mode auto "/baton:<skill> <args> launcher=local"`

  isolation: shared-host

  The skills create the run's worktree under `.claude/worktrees/`, and an unignored path leaves it
  in `git status`, where an autonomous `git add -A` commits it. Check the repo ignores it first:
  `git -C <repo root> check-ignore -q .claude/worktrees/ || echo "add .claude/worktrees/ to <repo root>/.gitignore first"`.
  A `.gitignore` that keeps a tracked `.claude/settings.json` visible ignores the contents rather
  than the directory - `.claude/*` with `!.claude/settings.json` - so `.claude/` itself tests as
  unignored while `.claude/worktrees/` does not.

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
`run-config.md`, `## Sections`, says what each entry governs.

The `shared-host rules` do not say how one run at a time drives the desktop, so no `shared-host` run
drives it - not even on a machine whose `~/.claude/baton.md` declares `## Host` `dedicated` - until
a project's own `## Run checks` adds that rule. `## Host`, under `run-config.md`, `## Sections`,
gives the whole condition.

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
with `comment` (`run-rules.md`, "Per-issue calls"). `started` is `none` too.

`stack-link` is `none`: `pr-create` opens each layer against the branch below it through
`<pr-base>`, and registers no GitHub Stack. The `gh stack` extension creates Stacks
([github/gh-stack](https://github.com/github/gh-stack)); a project that uses it defines
`stack-link` to the contract in `run-config.md`.

`verify` is `repo-tests` (`run-config.md`, `## Operations`).

`request-reviewer` is `none`. Either form below turns on `review-handoff` Step 3's external
review, which requests the reviewer and waits up to `review-wait` minutes for it. Pick the form
your sessions can run:

- 
  `tool: mcp__github__request_copilot_review {"owner": "<owner>", "repo": "<repo>", "pullNumber": <id>}`
- `gh pr edit <id> --add-reviewer @copilot`

Copilot's reviews carry the login `copilot-pull-request-reviewer[bot]` in `review-list`.
