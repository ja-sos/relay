#!/bin/bash
set -e
git init -q -b main .
mkdir -p .claude
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **view:** echo 'PROJ-<id>: Export drops the last row; labels: bug; no comments'

## Forge

- **base:** none
- **verify-checkout:** echo example/shop

## Review

- **base:** none
EOF
