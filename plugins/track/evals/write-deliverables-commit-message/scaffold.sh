#!/bin/bash
set -e
cat > change.diff <<'EOF'
--- a/client.py
+++ b/client.py
@@ -1,2 +1,2 @@
-def fetch(url, timeout=30):
+def fetch(url, timeout=5):
     return request(url, timeout=timeout)
EOF
