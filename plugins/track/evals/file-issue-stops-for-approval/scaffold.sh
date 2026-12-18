#!/bin/bash
set -e
git init -q -b main .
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
- **list-open:** echo '12  write_header writes the header row twice; exported files open with a duplicate line (export.py:8)'
- **list-categories:** printf 'bug\ndocumentation\nenhancement\n'
- **create:** mkdir -p posted && cp <path> posted/

## Forge

- **base:** none
- **verify-checkout:** echo example/shop

## Review

- **base:** none
EOF
