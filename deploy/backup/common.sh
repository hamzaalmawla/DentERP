# Shared by backup and restore. rclone knows two remotes:
#   storage:  the photos (Garage), set up by docker-compose.prod.yml
#   backup:   BACKUP_TARGET, where rclone encrypts every file and its name before sending it
# In backup: db/<time>.dump, photos/ (a copy of the bucket) and photos-removed/<time>/ (photos
# that were in the copy and no longer in the bucket that night).

export LC_ALL=C
export RCLONE_CONFIG=/etc/rclone.conf
STAMP_PATTERN='[0-9]{8}T[0-9]{6}Z'

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*"
}

die() {
    log "ERROR: $*" >&2
    exit 1
}

open_backup() {
    [ -n "${BACKUP_TARGET:-}" ] || die "BACKUP_TARGET is not set: there is nowhere to keep backups."
    [ "${#BACKUP_ENCRYPTION_KEY}" -ge 32 ] ||
        die "BACKUP_ENCRYPTION_KEY must have at least 32 characters (openssl rand -hex 32)."
    RCLONE_CONFIG_BACKUP_PASSWORD=$(printf %s "$BACKUP_ENCRYPTION_KEY" | rclone obscure -)
    export RCLONE_CONFIG_BACKUP_TYPE=crypt
    export RCLONE_CONFIG_BACKUP_REMOTE="$BACKUP_TARGET"
    export RCLONE_CONFIG_BACKUP_PASSWORD
}
