# Nightly encrypted backup (deploy/README.md): rclone on the same PostgreSQL image as the service
# "db". pg_dump must not be older than the server, so change the two versions together.
FROM postgres:18.7

COPY --from=rclone/rclone:1.76.1 /usr/local/bin/rclone /usr/local/bin/rclone
# This PostgreSQL image has no certificate authorities; the storage is reached over HTTPS.
COPY --from=rclone/rclone:1.76.1 /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

COPY common.sh /usr/local/lib/backup-common.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint
COPY --chmod=755 backup.sh /usr/local/bin/backup
COPY --chmod=755 restore.sh /usr/local/bin/restore
COPY --chmod=755 health.sh /usr/local/bin/backup-health

ENTRYPOINT ["entrypoint"]
CMD []
