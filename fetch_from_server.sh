#!/bin/sh

# -----------------------------------------------------------------------------------------
# RETRIEVE DATA FROM SERVER
#
# This script retrieves data from the server, optionally copying data from 
# -----------------------------------------------------------------------------------------

echo -n "WARNING: Do not run if current work is newer than server! Proceed? (y/n) "
read ans

if [ $ans != 'y' ]; then
	exit
fi

# -----------------------------------------------------------------------------------------
# DETERMINE USER
# -----------------------------------------------------------------------------------------
if [ $(hostname) = "cuda" ]; then
	source="uni-cuda"
	target="home-desktop"
elif [ $(hostname) = "home-desktop" ]; then
	source="home-desktop"
	target="uni-cuda"
else
	echo "ERROR: PC name not recognised, please add or modify users"
	exit
fi

echo -n "\nTransfer "$target" to "$source" on the server before retrieving? (y/n):  "
read ans

if [ $ans = 'y' ]; then
	# -----------------------------------------------------------------------------------------
	# MIRROR FOLDERS ON SERVER
	# -----------------------------------------------------------------------------------------
	echo "\n******** SYNCING DOCUMENTS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" /home/'$target"/Documents/ /home/$source/Documents"

	echo "\n******** SYNCING SCRIPTS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" /home/'$target"/scripts/ /home/$source/scripts"

	echo "\n******** SYNCING WORKSPACE ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" /home/'$target"/workspace/ /home/$source/workspace"

	echo "\n******** SETTING FILE OWNERSHIPS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org "chown $source:$source -R /home/$source/"
fi


# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS FROM SERVER
# -----------------------------------------------------------------------------------------
echo "\n******** RETRIEVING DOCUMENTS FROM SERVER ********\n"
rsync -auvPh --stats --delete --filter="protect ~*" $source@peet-server.no-ip.org:~/Documents/ /home/peet/Documents

echo "\n******** RETRIEVING SCRIPTS FROM SERVER ********\n"
rsync -auvPh --stats --delete --filter="protect ~*" $source@peet-server.no-ip.org:~/scripts/ /home/peet/scripts

echo "\n******** RETRIEVING WORKSPACE FROM SERVER ********\n"
rsync -auvPh --stats --delete --filter="protect ~*" --exclude=.metadata/ $source@peet-server.no-ip.org:~/workspace/ /home/peet/workspace
