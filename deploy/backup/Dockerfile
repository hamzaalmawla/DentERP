# Nightly encrypted backup (deploy/README.md). The client must not be older than the server:
# keep this PostgreSQL version equal to the one of the service "db".
FROM postgres:18.7-alpine

RUN apk add --no-cache rclone tzdata

COPY common.sh /usr/local/lib/backup-common.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint
COPY --chmod=755 backup.sh /usr/local/bin/backup
COPY --chmod=755 restore.sh /usr/local/bin/restore
COPY --chmod=755 health.sh /usr/local/bin/backup-health

ENTRYPOINT ["entrypoint"]
CMD []
