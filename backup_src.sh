#!/bin/sh

# -----------------------------------------------------------------------------------------
# BACKUP CUDA SOURCE FILES FOR DIVAST-TVD GPU
#
# This script automatically gets run on shutdown (called by shutdown.sh)
# -----------------------------------------------------------------------------------------

echo "\n\n\n# ----------------------------------------------------------------------"
echo "# BACKING UP MACTVD-GPU SOURCE CODE"
echo "# ----------------------------------------------------------------------\n"


# Backup function: $1 is the backup dir; $2 is the src dir
backup() {
	# Create fresh backup directory
	if [ ! -d $1 ]; then
		mkdir $1
	else
		rm -rf $1/*
	fi
	
	# Only backup if any file has been modified in the last day
	if [ "$(find $2 -maxdepth 1 -mtime -1 -and -not -type d)" ]; then
		rsync -aq $2/*.* $1/
	else
		rmdir $1
	fi
}


# Current date
timestamp=$(date '+%Y-%m-%d')

# Source code directories
CPP_src=/home/peet/workspace/MacTVD_GPU/src/C
CUDA_src=/home/peet/workspace/MacTVD_GPU/src/CUDA

# Backup directories
CPP_bak=$CPP_src/Backup/$timestamp
CUDA_bak=$CUDA_src/Backup/$timestamp

# Backup MacTVD_GPU C
backup $CPP_bak $CPP_src

# Backup MacTVD_GPU CUDA
backup $CUDA_bak $CUDA_src
