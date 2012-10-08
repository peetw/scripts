#!/bin/bash

# -----------------------------------------------------------------------------------------
# BACKUP CHANGES TO THESIS
#
# This script automatically gets run on shutdown (called by shutdown.sh)
#
# NO LONG NEEDED SINCE USING GIT AS OF 2012-10-04
# -----------------------------------------------------------------------------------------

echo "\n******** BACKING UP THESIS ********\n"

# Main directories
thesis_dir=/home/peet/Documents/Thesis
bak_dir=$thesis_dir/bak

# Check thesis backup directory exists
if [ ! -d $bak_dir ]; then
	mkdir $bak_dir
fi

# Get current date and time
timestamp=$(date '+%Y-%m-%d_%R')

# Backup thesis using timestamp as filename
thesis_bak=$bak_dir/Thesis_$timestamp.tex

rsync -aq $thesis_dir/Thesis.tex $thesis_bak

# Flag if any files changed
change="n"

# Get list of sub directories (excluding main thesis backup directory)
for dir in $( ls -d $thesis_dir/*/ | grep -v $bak_dir ); do

	# Remove trailing forward slash
	dir=$( echo "${dir}" | sed -e "s/\/*$//" )

	# Only look in folders with tex source files
	if [ "$(ls $dir | grep tex)" ]; then
	
		# Check backup directory exists
		if [ ! -d $dir/bak ]; then
			mkdir $dir/bak
		fi
		
		# Loop through tex files in folder
		for file in $dir/*.tex; do
		
			# Remove file path and extension from file
			filename=${file/$dir\//}
			filename=${filename/.tex/}
			
			# Find latest backup of current file
			lastmod=0
			filesize=0
			for bkup in $dir/bak/$filename*; do
				if [ $(stat -c%Y $bkup) -gt $lastmod ]; then
					lastmod=$(stat -c%Y $bkup)
					filesize=$(stat -c%s $bkup)
					latestfile=$bkup
				fi
			done

			# Get current folder name
			folder=${dir/$thesis_dir\//}
			
			# Check if filesize and modification time is different from the latest backup
			if [ $(stat -c%s $file) != $filesize -a $(stat -c%Y $file) != $lastmod ]; then

				# Backup file
				newfile=$dir/bak/${filename}_$timestamp.tex

				rsync -aq $file $newfile
				
				# Modify backup of Thesis.tex to include reference to newly copied file
				oldfile=$folder"\/"$filename
				newfile=$folder"\/bak\/"${filename}_$timestamp
						
				sed -i "s/input{$oldfile}/input{$newfile}/g" $thesis_bak
				
				change="y"
			else
				# Remove file path and extension from last updated file
				latestfile=${latestfile/"$dir/bak/"/}
				latestfile=${latestfile/.tex/}

				# Modify backup of Thesis.tex to include reference to last updated file
				oldfile=$folder"\/"$filename
				newfile=$folder"\/bak\/"$latestfile
		
				sed -i "s/input{$oldfile}/input{$newfile}/g" $thesis_bak
			fi
		done		
	fi
done

# Delete thesis backup if no files changed
if [ $change != "y" ]; then
	rm -f $thesis_bak
fi
