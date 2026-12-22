#!/usr/bin/env bash
# One backup. Exit status 0 only when the database and the photos are stored and checked.
set -euo pipefail
. /usr/local/lib/backup-common.sh

exec 9> /state/lock
flock -n 9 || die "another backup is running."

stamp=$(date -u +%Y%m%dT%H%M%SZ)
work=$(mktemp -d)

finish() {
    local status=$?
    rm -rf "$work"
    if [ "$status" -eq 0 ]; then
        date +%s > /state/last-success
        echo ok > /state/last-result
        log "BACKUP DONE: $stamp"
    else
        echo failed > /state/last-result
        log "BACKUP FAILED (exit status $status): see deploy/README.md, \"If a backup fails\"" >&2
    fi
}
trap finish EXIT

[[ "$BACKUP_KEEP_DAYS" =~ ^[1-9][0-9]*$ ]] || die "BACKUP_KEEP_DAYS must be a whole number of days."
open_backup

# The database first: every photo it names is then already in the bucket copied after it.
log "Database $PGDATABASE: dumping"
pg_dump --format=custom --file="$work/$stamp.dump"
pg_restore --list "$work/$stamp.dump" > /dev/null
log "Database: sending $(du -h "$work/$stamp.dump" | cut -f1), encrypted"
rclone copy "$work/$stamp.dump" backup:db
# Read it back and compare.
rclone check "$work" backup:db --one-way --download --include "$stamp.dump"

log "Photos: copying what is new"
rclone mkdir backup:photos
if [ -z "$(rclone lsf "storage:$S3_BUCKET" --recursive --files-only)" ] &&
    [ -n "$(rclone lsf backup:photos --recursive --files-only)" ]; then
    die "the storage has no photos but the backup has. Bring them back first: restore photos."
fi
rclone sync "storage:$S3_BUCKET" backup:photos --backup-dir "backup:photos-removed/$stamp" \
    --use-server-modtime --fast-list --stats-one-line --stats 1h --stats-log-level NOTICE

# Only after a good backup, so old ones stay while new ones fail.
oldest=$(date -u -d "@$(($(date +%s) - BACKUP_KEEP_DAYS * 86400))" +%Y%m%dT%H%M%SZ)
rclone mkdir backup:photos-removed
dumps=$(rclone lsf backup:db --files-only)
removed=$(rclone lsf backup:photos-removed --dirs-only)
for name in $dumps; do
    if [[ "$name" =~ ^$STAMP_PATTERN\.dump$ && "$name" < "$oldest" ]]; then
        rclone deletefile "backup:db/$name"
        log "Removed db/$name (older than $BACKUP_KEEP_DAYS days)"
    fi
done
for name in $removed; do
    if [[ "$name" =~ ^$STAMP_PATTERN/$ && "$name" < "$oldest" ]]; then
        rclone purge "backup:photos-removed/${name%/}"
        log "Removed photos-removed/$name (older than $BACKUP_KEEP_DAYS days)"
    fi
done
