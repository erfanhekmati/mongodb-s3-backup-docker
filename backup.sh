#!/bin/bash
set -e

TIMESTAMP=$(date +"%Y-%m-%d-%H%M")
BACKUP_PATH="/backups/mongodb-backup-$TIMESTAMP"
ARCHIVE_NAME="mongodb-backup-$TIMESTAMP.tar.gz"

echo "=== Starting MongoDB backup at $TIMESTAMP ==="

# Dump the database
mongodump --uri="$MONGODB_URI" --out="$BACKUP_PATH"

# Compress
tar -czf "/backups/$ARCHIVE_NAME" -C "$BACKUP_PATH" .

# Upload to S3-compatible storage
aws --endpoint-url="$AWS_ENDPOINT_URL" s3 cp "/backups/$ARCHIVE_NAME" "s3://$S3_BUCKET/$ARCHIVE_NAME"

echo "=== Backup completed and uploaded successfully ==="
