#!/bin/bash
set -e
mkdir -p .claude tracker
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **list-mine:** cat tracker/mine.txt
- **view:** cat tracker/issue-<id>.md
- **comment:** echo stub-post comment <path> <id> && echo https://forge.example/example/shop/issues/<id>#issuecomment-1
- **close-fixed:** none
- **close-invalid:** none

## Forge

- **base:** none
- **verify-checkout:** echo example/shop

## Review

- **base:** none
EOF
cat > tracker/issue-5.md <<'EOF'
# Export drops the last row
labels: bug
EOF
cat > .claude/baton.md <<'EOF'
## Tracker

- **view:** jira issue view <id>

## Workflow

- **post-handoff:** op: comment <id> <path>
- **code-review:** skill: /code-review <target>
- **verify:** repo-tests
- **published:** op: comment <id> <path>
EOF
