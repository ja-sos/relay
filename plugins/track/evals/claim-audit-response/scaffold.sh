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
echo 'separator = ","' > config.toml
git -c user.name=fixture -c user.email=fixture@example.com add .
git -c user.name=fixture -c user.email=fixture@example.com commit -qm "Add export"
