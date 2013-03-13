#!/bin/sh

# -----------------------------------------------------------------------------------------
# RUN AS A CRON JOB TO BACKUP MYSQL DATABASES
# -----------------------------------------------------------------------------------------

# Backup directory and current date
DIR_BAK="/home/peet/backup/mysql"
DATE=$(date -I)

# Backup each database in turn
mysql -s -r -u backup -pbackup_pw -e "SHOW DATABASES" | grep -Ev "(Database|information_schema)" | \
while read db; do \
mysqldump --single-transaction -u backup -pbackup_pw $db -r $DIR_BAK/${db}_$DATE.sql; \
done

# Compress and remove individual backups
tar -czvf $DIR_BAK/$DATE.tar.gz $DIR_BAK/*_$DATE.sql
rm $DIR_BAK/*_$DATE.sql
