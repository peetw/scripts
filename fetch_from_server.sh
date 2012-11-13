#!/bin/sh

# -----------------------------------------------------------------------------------------
# RETRIEVE DATA FROM SERVER
#
# This script retrieves data from the server, optionally mirroring data from other location
# -----------------------------------------------------------------------------------------

# Verbose notifications
notify() {
	echo "\n\n\n# ----------------------------------------------------------------------"
	echo "# "$1
	echo "# ----------------------------------------------------------------------\n"
}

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
	echo "\n\nERROR: PC name not recognised, please add or modify users\n\n"
	exit
fi

# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS ON SERVER
# -----------------------------------------------------------------------------------------
echo -n "\nTransfer "$target" to "$source" on the server before retrieving? (y/n):  "
read ans

if [ $ans = "y" ]; then
	notify "SYNCING DOCUMENTS ON SERVER"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" /home/'$target"/Documents/ /home/$source/Documents" | grep -v ".*/$"

	notify "SYNCING WORKSPACE ON SERVER"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=/home/'$target"/scripts/workspace.excl /home/$target/workspace/ /home/$source/workspace" | grep -v ".*/$"

	notify "SETTING FILE OWNERSHIPS ON SERVER"
	ssh root@peet-server.no-ip.org "chown $source:$source -R /home/$source/"
fi

# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS FROM SERVER
# -----------------------------------------------------------------------------------------
echo -n "WARNING: Do not run if current work is newer than server! Proceed? (y/n) "
read ans

if [ $ans = "y" ]; then
	notify "RETRIEVING DOCUMENTS FROM SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" $source@peet-server.no-ip.org:~/Documents/ /home/peet/Documents | grep -v ".*/$"

	notify "RETRIEVING WORKSPACE FROM SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=/home/peet/scripts/workspace.excl $source@peet-server.no-ip.org:~/workspace/ /home/peet/workspace | grep -v ".*/$"
fi
