#!/bin/bash
set -e
git init -q -b main .
git -c user.name=fixture -c user.email=fixture@example.com commit -q --allow-empty -m "Start"
git switch -q -c try-export
cat > export.py <<'EOF'
def rows(table):
    """Return every row of the table."""
    return table[:-1]


def write_header(out, names):
    out.write(",".join(names) + "\n")
    out.write(",".join(names) + "\n")
EOF
git -c user.name=fixture -c user.email=fixture@example.com add export.py
git -c user.name=fixture -c user.email=fixture@example.com commit -qm "Add export"
mkdir -p .claude
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **view:** cat tracker/issue-<id>.md
- **pr-issues:** cat tracker/pr-issues.txt

## Forge

- **base:** none
- **verify-checkout:** echo example/shop
- **pr-view:** echo 'no open pull request for this branch' >&2; exit 1

## Review

- **base:** none
- **review-list:** echo '[]'
- **review-post:** mkdir -p posted && cp <path> posted/review.json

## Workflow

- **code-review:** mkdir -p posted && echo "<target>" > posted/code-review.txt
EOF
