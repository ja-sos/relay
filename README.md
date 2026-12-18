# relay

A Claude Code marketplace holding plugins for the points where work changes hands - between
sessions, people and machines - and the context does not travel with it.

## Add it

```
claude plugin marketplace add ja-sos/relay
```

`marketplace add` also takes a path, so a clone works with no remote involved:

```
claude plugin marketplace add /path/to/relay
```

## Plugins

| Plugin | What it does |
|---|---|
| [`baton`](plugins/baton) | Carries one unit of work from a tracker issue to a reviewed pull request. Builds on `track`. |
| [`track`](plugins/track) | Files issues, reviews pull requests, answers reviews, audits claims and writes documents. Works on its own. |

Install one with `claude plugin install <plugin>@relay`. Each plugin's own README covers what
it holds and how to configure it.

## License

MIT. See `LICENSE`.
