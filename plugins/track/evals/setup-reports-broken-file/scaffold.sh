#!/bin/bash
set -e
git init -q -b main .
mkdir -p .claude
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **reachable:** false
- **list-open:** echo 'PROJ-1 Export drops the last row'
- **view:** echo '<id>: Export drops the last row; labels: bug; no comments'
- **list-categories:** none
- **review-threads:** echo '[]'

## Forge

- **base:** none
- **verify-checkout:** echo example/shop

## Review

- **base:** none
EOF
