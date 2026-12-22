#!/usr/bin/env bash
# Without a command: run the backup every night at BACKUP_TIME (Damascus time).
# With one: run it (backup, restore list, ...).
set -euo pipefail

if [ $# -gt 0 ]; then
    exec "$@"
fi

[[ "$BACKUP_TIME" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]] || {
    echo "BACKUP_TIME must be a time such as 02:00." >&2
    exit 1
}
trap 'exit 0' TERM INT

# backup-health counts from here until the first backup.
[ -e /state/started ] || date +%s > /state/started

while :; do
    now=$(date +%s)
    next=$(date -d "$BACKUP_TIME" +%s)
    ((next > now)) || next=$(date -d "tomorrow $BACKUP_TIME" +%s)
    echo "Next backup: $(date -d "@$next" '+%Y-%m-%d %H:%M %Z'). Kept for $BACKUP_KEEP_DAYS days."
    sleep $((next - now)) &
    wait $!
    # A failure is in the log and in backup-health; the next night tries again.
    backup || true
done
