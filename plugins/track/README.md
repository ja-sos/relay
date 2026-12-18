# track

Claude Code skills for the work around a change: filing issues, reviewing pull requests,
answering reviews, checking claims, and writing documents. For anyone who wants those on their
own, whether or not another plugin runs the rest of their workflow.

## Install

`relay` is the marketplace; `track` is the plugin inside it.

```
claude plugin marketplace add ja-sos/relay
claude plugin install track@relay
```

For cloud sessions, also turn `track` on at claude.ai/customize/plugins.

## Skills

Run one as `/track:<name>`, or let it start on its own when a request matches.

- `file-issue` turns findings from a review into one tracker issue each, after you approve them.
- `review-pr` reviews someone else's pull request, and posts only when you say so.
- `address-review` collects every comment on your pull request, proposes an answer to each, and
  waits for your ruling before changing anything.
- `write-deliverables` writes a document for a named reader and checks it against a pass/fail
  gate.
- `claim-audit` sorts each factual claim in a response by its evidence, and probes or withdraws
  the rest.
- `setup` points the skills at another tracker or forge, or changes one setting.

A seventh, `backend`, is called by the others to load their tracker and forge commands.

## Every subagent audits its claims

A hook tells each subagent, as it starts, to run `claim-audit` before it reports. It applies to
every subagent in every session where `track` is enabled, and blocks nothing.

## Requires

- For GitHub, the GitHub MCP tools or an authenticated `gh`. Another tracker or forge needs
  `/track:setup` first.
- `pandoc`, only where you route issues to a specification that is not Markdown or text.

## Configure

Settings live in `.claude/track.md` for a project and `~/.claude/track.md` for you.
`/track:setup` writes them, and `reference/defining-backends.md` lists what can be set.

Document types and an owner map, which names the file that owns each kind of fact, are separate:
see `defining-doc-types.md` and `defining-owners.md` under
`skills/write-deliverables/reference/`.

## License

MIT. See `../../LICENSE`.
