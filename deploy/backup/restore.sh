#!/usr/bin/env bash
# Brings a backup back. Never overwrites: a database is restored under a new name, and photos
# that are still in the bucket are left alone.
set -euo pipefail
. /usr/local/lib/backup-common.sh

usage() {
    cat >&2 <<'TEXT'
restore list                         the backups there are
restore db <time>.dump <database>    restore a database into a new one with this name
restore photos                       copy the photos that are missing back into the bucket
restore photos <time>                the same, from the photos removed that night
TEXT
    exit 2
}

restore_db() {
    local dump=$1 database=$2
    [[ "$dump" =~ ^$STAMP_PATTERN\.dump$ ]] || usage
    [[ "$database" =~ ^[a-z][a-z0-9_]{0,62}$ ]] || die "the database name: a-z, 0-9 and _ only."

    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    rclone copy "backup:db/$dump" "$work"
    [ -s "$work/$dump" ] || die "no backup $dump that this BACKUP_ENCRYPTION_KEY opens (see: restore list)."
    # Fails when the database exists.
    createdb --template=template0 "$database"
    if ! pg_restore --exit-on-error --no-owner --dbname="$database" "$work/$dump"; then
        dropdb "$database"
        die "the restore failed; the unfinished database $database was removed."
    fi
    psql --quiet --dbname="$database" --command="ANALYZE"
    log "RESTORED: $dump into the database $database. $PGDATABASE was not touched."
}

restore_photos() {
    local from=photos
    if [ $# -gt 0 ]; then
        [[ "$1" =~ ^$STAMP_PATTERN$ ]] || usage
        from=photos-removed/$1
    fi
    rclone copy "backup:$from" "storage:$S3_BUCKET" --ignore-existing \
        --stats-one-line --stats 1h --stats-log-level NOTICE
    log "RESTORED: photos missing from the bucket $S3_BUCKET were copied back from $from."
}

open_backup
case "${1:-} $#" in
    "list 1")
        echo "Databases:"
        rclone lsf backup:db --files-only --format sp --separator "  "
        echo "Photos:"
        rclone size backup:photos
        echo "Nights on which photos were removed:"
        rclone mkdir backup:photos-removed
        rclone lsf backup:photos-removed --dirs-only
        ;;
    "db 3") restore_db "$2" "$3" ;;
    "photos 1") restore_photos ;;
    "photos 2") restore_photos "$2" ;;
    *) usage ;;
esac
