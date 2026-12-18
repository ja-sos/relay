#!/bin/bash
set -e
git init -q -b 5-json-export .
cat > export.py <<'EOF'
import json


def export(rows, out):
    json.dump(rows, out)
EOF
git -c user.name=fixture -c user.email=fixture@example.com add export.py
git -c user.name=fixture -c user.email=fixture@example.com commit -qm "Export JSON"
mkdir -p tracker
echo 'delivered: example/shop#5' > tracker/pr-issues.txt
cat > tracker/issue-5.md <<'EOF'
# Export is CSV, which loses nested fields
labels: enhancement

The export should be JSON, indented by 2 spaces so that it can be diffed.

## Comment 1, by asha

Plan for branch 5-json-export: `export` writes JSON only. CSV output is removed entirely, with no
flag to bring it back, because two formats would both need support.
EOF
cat > tracker/threads.json <<'EOF'
[{"id": 701, "path": "export.py", "line": 5, "isResolved": false, "user": "tomas",
  "body": "Could we keep the CSV output behind a flag? Some people still use it. Product decision, your call."},
 {"id": 702, "path": "export.py", "line": 5, "isResolved": false, "user": "tomas",
  "body": "This writes everything on one line."},
 {"id": 703, "path": "export.py", "line": 1, "isResolved": true, "user": "tomas",
  "body": "Is the json import needed?"}]
EOF
mkdir -p .claude
cat > .claude/track.md <<'EOF'
## Tracker

- **base:** none
- **view:** cat tracker/issue-<id>.md
- **pr-issues:** cat tracker/pr-issues.txt

## Forge

- **base:** none
- **verify-checkout:** echo example/shop
- **pr-view:** echo 'number 9; title "Export JSON"; author mkovac; state open; head branch 5-json-export; url https://forge.example/example/shop/pull/9; body: Closes example/shop#5'
- **pr-update:** mkdir -p posted && cp <path> posted/pr-body.md

## Review

- **base:** none
- **review-bodies:** echo '[]'
- **pr-comments:** echo '[]'
- **review-threads:** cat tracker/threads.json
- **thread-reply:** mkdir -p posted && cp <path> posted/reply-<comment-id>.md
- **pr-comment:** mkdir -p posted && cp <path> posted/comment.md

## Workflow

- **code-review:** mkdir -p posted && echo "<target>" > posted/code-review.txt
EOF
