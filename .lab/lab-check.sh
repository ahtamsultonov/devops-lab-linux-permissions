#!/usr/bin/env bash
rc=0
if [ -f fix.sh ] && bash -n fix.sh 2>/dev/null; then echo "- ✅ fix.sh exists and is valid bash"
else echo "- ❌ fix.sh is missing or has a syntax error"; rc=1; fi
if [ -f fix.sh ] && grep -q 'set -e' fix.sh; then echo "- ✅ fix.sh uses strict mode (set -e...)"
else echo "- ❌ fix.sh should start with strict mode: set -euo pipefail"; rc=1; fi
# every block of fix.sh must be filled in: a real chown/chmod line (not a comment) for each path
code=$(grep -v '^[[:space:]]*#' fix.sh 2>/dev/null)
for p in deploy-error.log /app /logs /scripts keys/deploy_key /data backups/dump; do
  if printf '%s\n' "$code" | grep -E '(chown|chmod|chgrp)' | grep -qE "${p}([/\" *]|\$)"; then echo "- ✅ fix.sh handles $p"
  else echo "- ❌ fix.sh has no chown/chmod line for $p yet (fill in its TODO block)"; rc=1; fi
done
if printf '%s\n' "$code" | grep -qE 'chmod[^#]*(2[0-7]{3}|g\+s)[^#]*logs'; then echo "- ✅ fix.sh sets the SGID bit on logs/"
else echo "- ❌ fix.sh must set the SGID bit on logs/ (mode 2775)"; rc=1; fi
exit $rc
