#!/usr/bin/env bash
set -e

TERMUX_FILES="/data/data/com.termux/files"
BACKUP_DIR="/sdcard/NewTermuxBackups"
STAMP="$(date '+%Y%m%d-%H%M%S')"
ARCHIVE="$BACKUP_DIR/newtermux-root-$STAMP.tar.gz"
KEEP_COUNT=3

if ! command -v su >/dev/null 2>&1; then
  echo "Error: su not found. This script requires root access."
  exit 1
fi

if [ ! -d "$TERMUX_FILES/home" ] || [ ! -d "$TERMUX_FILES/usr" ]; then
  echo "Error: $TERMUX_FILES/home or usr not found."
  exit 1
fi

mkdir -p "$BACKUP_DIR"
echo "==> Creating backup archive at $ARCHIVE ..."
su -c "cd $TERMUX_FILES && find home usr -type s 2>/dev/null | sed 's/^\.\///' > /tmp/tar-excludes.txt; tar -zcf $ARCHIVE -X /tmp/tar-excludes.txt home usr; rm -f /tmp/tar-excludes.txt"

echo "==> Pruning old backups (keeping latest $KEEP_COUNT)..."
ls -1t "$BACKUP_DIR"/newtermux-root-*.tar.gz 2>/dev/null | tail -n +$((KEEP_COUNT + 1)) | xargs -r rm -f

echo "==> Done! Backup saved:"
ls -lh "$ARCHIVE"
echo ""
echo "To restore on a fresh rooted NewTermux install (after opening once and force-stopping):"
echo "  su -c \"cd $TERMUX_FILES && rm -rf home usr && tar -zxf $ARCHIVE && UID_GID=\\$(stat -c '%u:%g' /data/data/com.termux) && chown -R \\"\\$UID_GID\\" $TERMUX_FILES && restorecon -RF $TERMUX_FILES\""
