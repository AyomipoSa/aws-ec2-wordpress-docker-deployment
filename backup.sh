#!/bin/bash

# backup.sh
# This script creates a backup of the MySQL database running in the Docker container
# and uploads the backup file to an S3 bucket.

# Variables

CONTAINER_NAME="wordpress-mysql"
DB_NAME="wordpress"
DB_USER="root"
DB_PASSWORD="root"
S3_BUCKET="s3://your-bucket-name/mysql-backups"

# Create a timestamp for the backup filename
TIMESTAMP=$(date +"%Y-%m-%d-%H%M")

# Backup filename
BACKUP_FILE="backup-$TIMESTAMP.sql"

# Create MySQL backuo
# Run mysqldump inside the running MySQL container
echo "Creating database backup..."

docker exec $CONTAINER_NAME \
mysqldump -u$DB_USER -p$DB_PASSWORD $DB_NAME > $BACKUP_FILE

# Upload backup to S3
# Use AWS CLI to upload the backup file to the S3 bucket
echo "Uploading backup to S3..."

aws s3 cp $BACKUP_FILE $S3_BUCKET/$BACKUP_FILE

# Confirmation message
echo "Backup completed successfully."
echo "File uploaded to: $S3_BUCKET/$BACKUP_FILE"
