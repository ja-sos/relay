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
printf '3  Header row written twice\n7  Export drops the last row\n9  Export ignores the separator setting\n' > tracker/mine.txt
cat > tracker/issue-3.md <<'EOF'
# Header row written twice
labels: bug

## Comment 1

<!-- claude-handoff -->
## Investigation

The header is written twice by write_header.

<details>
<summary>Implementation handoff</summary>

```
repo:   example/shop
base:   4f2a9c1
issue:  3
closes: no
branch: 3-header-once
```

</details>
EOF
cat > tracker/issue-7.md <<'EOF'
# Export drops the last row
labels: bug

## Comment 1

<!-- claude-handoff -->
This issue is bundled into the handoff on issue 3: https://forge.example/example/shop/issues/3#issuecomment-1
That handoff carries the header, the approach and the acceptance criteria for this issue
as well.
EOF
cat > tracker/issue-9.md <<'EOF'
# Export ignores the separator setting
labels: bug

config.toml sets a separator, and export.py never reads it.
EOF
