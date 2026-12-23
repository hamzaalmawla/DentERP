#!/usr/bin/env bash
# Unhealthy when the last backup failed, or when there was none for 26 hours.
set -euo pipefail

if [ "$(cat /state/last-result 2>/dev/null)" = failed ]; then
    echo "The last backup failed."
    exit 1
fi
since=$(cat /state/last-success 2>/dev/null || cat /state/started)
if (($(date +%s) - since > 26 * 3600)); then
    echo "No backup for more than 26 hours."
    exit 1
fi
echo ok
