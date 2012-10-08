#!/bin/sh

# -----------------------------------------------------------------------------------------
# RETRIEVE DATA FROM SERVER (UNI-CUDA)
# -----------------------------------------------------------------------------------------

# This script retrieves data from the server

echo -n "\nTransfer home-desktop to uni-cuda on the server before retrieving? (y/n):  "

read ans

if [ $ans = 'y' ]; then
	# -----------------------------------------------------------------------------------------
	# MIRROR FOLDERS FROM HOME-DESKTOP TO UNI-CUDA ON SERVER
	# -----------------------------------------------------------------------------------------

	echo "\n******** SYNCING DOCUMENTS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --max-size=80000kb --delete --filter="protect ~*" /home/home-desktop/Documents/ /home/uni-cuda/Documents'

	echo "\n******** SYNCING WORKSPACE ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'rsync -auvPh --max-size=80000kb --delete --filter="protect ~*" /home/home-desktop/workspace/ /home/uni-cuda/workspace'

	echo "\n******** SETTING FILE OWNERSHIPS ON SERVER ********\n"
	ssh root@peet-server.no-ip.org 'chown uni-cuda:uni-cuda -R /home/uni-cuda/'
fi


# -----------------------------------------------------------------------------------------
# MIRROR FOLDERS FROM SERVER
# -----------------------------------------------------------------------------------------

echo "\n******** RETRIEVING DOCUMENTS FROM UNI-CUDA@SERVER ********\n"
rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" uni-cuda@peet-server.no-ip.org:/home/uni-cuda/Documents/ /home/peet/Documents

echo "\n******** RETRIEVING WORKSPACE FROM UNI-CUDA@SERVER ********\n"
rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" uni-cuda@peet-server.no-ip.org:/home/uni-cuda/workspace/ /home/peet/workspace
