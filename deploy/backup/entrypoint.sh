#!/usr/bin/env bash
# Without a command: run the backup every night at BACKUP_TIME (Damascus time).
# With one: run it (backup, restore list, ...).
set -euo pipefail

if [ $# -gt 0 ]; then
    exec "$@"
fi

[[ "$BACKUP_TIME" =~ ^([01][0-9]|2[0-3]):([0-5][0-9])$ ]] || {
    echo "BACKUP_TIME must be a time such as 02:00." >&2
    exit 1
}
echo "${BASH_REMATCH[2]} ${BASH_REMATCH[1]} * * * backup >/proc/1/fd/1 2>&1" | crontab -

# backup-health counts from here until the first backup.
[ -e /state/started ] || date +%s > /state/started
echo "Backup every night at $BACKUP_TIME $(date +%Z), kept $BACKUP_KEEP_DAYS days."
exec crond -f -l 8 -L /dev/stdout
