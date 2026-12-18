#!/bin/bash
set -e
git init -q -b main .
mkdir -p .claude
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **reachable:** true

## Forge

- **base:** none
- **verify-checkout:** echo example/shop

## Review

- **base:** none

## Workflow

- **code-review:** echo "reviewing <target>"
EOF
