#!/bin/sh

# -----------------------------------------------------------------------------------------
# RETRIEVE DATA FROM SERVER
#
# This script retrieves data from the server, optionally mirroring data from other location
# -----------------------------------------------------------------------------------------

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

# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS ON SERVER
# -----------------------------------------------------------------------------------------
echo -n "\nTransfer "$target" to "$source" on the server before retrieving? (y/n):  "
read ans

if [ $ans = "y" ]; then
	echo "\n******** SYNCING DOCUMENTS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" /home/'$target"/Documents/ /home/$source/Documents" | grep -v ".*/$"

	echo "\n******** SYNCING WORKSPACE ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=/home/'$target"/scripts/workspace.excl /home/$target/workspace/ /home/$source/workspace" | grep -v ".*/$"

	echo "\n******** SETTING FILE OWNERSHIPS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org "chown $source:$source -R /home/$source/"
fi

# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS FROM SERVER
# -----------------------------------------------------------------------------------------
echo -n "WARNING: Do not run if current work is newer than server! Proceed? (y/n) "
read ans

if [ $ans = "y" ]; then
	echo "\n******** RETRIEVING DOCUMENTS FROM SERVER ********\n"
	rsync -auvPh --stats --delete --filter="protect ~*" $source@peet-server.no-ip.org:~/Documents/ /home/peet/Documents | grep -v ".*/$"

	echo "\n******** RETRIEVING WORKSPACE FROM SERVER ********\n"
	rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=workspace.excl $source@peet-server.no-ip.org:~/workspace/ /home/peet/workspace | grep -v ".*/$"
fi
