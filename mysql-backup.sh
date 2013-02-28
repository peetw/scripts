#!/bin/sh

# -----------------------------------------------------------------------------------------
# RUN AS A CRON JOB TO BACKUP MYSQL DATABASES
# -----------------------------------------------------------------------------------------

# Variables
DIR_BAK="/home/peet/backup/mysql"
DATE=$(date -I)
OLD_DUMP="$DIR_BAK/full_db_backup.sql"
NEW_DUMP="$DIR_BAK/$DATE.sql"

# Remove previous diff
rm -f "$DIR_BAK"/*.patch

# Backup all databases
mysqldump -u backup -pbackup_pw --all-databases --single-transaction --quick > $NEW_DUMP

# Compare current backup to original and save patch
diff -u $OLD_DUMP $NEW_DUMP > "$DIR_BAK/$DATE.patch"

# Remove new dump
rm -f $NEW_DUMP
