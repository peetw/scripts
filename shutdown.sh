#!/bin/sh

# -----------------------------------------------------------------------------------------
# SHUTOWN SCRIPT FOR UNI-CUDA
#
# This script backs up selected folders to dropbox, USB and server and then turns off the PC
# -----------------------------------------------------------------------------------------

# Double check that script should be run
sudo echo
echo -n "\nBackup documents to server and shut down PC? (y/n):  "
read ans

if [ "$ans" = "y" ]; then
	# -----------------------------------------------------------------------------------------
	# BACKUP CHANGES TO THESIS
	#
	# No longer needed since using Git
	# -----------------------------------------------------------------------------------------

#	/home/peet/scripts/./backup_thesis.sh

	# -----------------------------------------------------------------------------------------
	# BACKUP SOURCE CODE
	# -----------------------------------------------------------------------------------------

	/home/peet/scripts/./backup_src.sh

	# -----------------------------------------------------------------------------------------
	# MIRROR PHD DOCUMENTS TO DROPBOX
	# -----------------------------------------------------------------------------------------

	# Desktop
	echo "\n******** SYNCING DESKTOP TO DROPBOX ********\n"
	rsync -auvqPh --no-l --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Desktop/ /home/peet/Dropbox/Desktop

	# PhD Documents
	echo "\n******** SYNCING PHD DOCUMENTS TO DROPBOX ********\n"
	rsync -auvqPh --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Documents/ /home/peet/Dropbox/PhD

	# Update file permissions
#	sudo chmod -R ug+rw /home/peet/Dropbox

	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO USB
	# -----------------------------------------------------------------------------------------

	if [ -d /media/USB_WD160GB ]; then
		echo "\n******** SYNCING DESKTOP TO USB ********\n"
		rsync -auvPh --no-l --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Desktop/ /media/USB_WD160GB/home/uni-cuda/Desktop
		
		echo "\n******** SYNCING DOCUMENTS TO USB ********\n"
		rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Documents/ /media/USB_WD160GB/home/uni-cuda/Documents
		
		echo "\n******** SYNCING SCRIPTS TO USB ********\n"
		rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/scripts/ /media/USB_WD160GB/home/uni-cuda/scripts
		
		echo "\n******** SYNCING WORKSPACE TO USB ********\n"
		rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" --exclude=.metadata/ /home/peet/workspace/ /media/USB_WD160GB/home/uni-cuda/workspace
	else
		echo "\n******** ERROR: USB_WD160GB NOT MOUNTED ********\n"
	fi

	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO SERVER
	# -----------------------------------------------------------------------------------------

	echo "\n******** SYNCING DESKTOP TO SERVER ********\n"
	rsync -auvPh --no-l --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Desktop/ uni-cuda@peet-server.no-ip.org:/home/uni-cuda/Desktop

	echo "\n******** SYNCING DOCUMENTS TO SERVER ********\n"
	rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/Documents/ uni-cuda@peet-server.no-ip.org:/home/uni-cuda/Documents

	echo "\n******** SYNCING SCRIPTS TO SERVER ********\n"
	rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" /home/peet/scripts/ uni-cuda@peet-server.no-ip.org:/home/uni-cuda/scripts

	echo "\n******** SYNCING WORKSPACE TO SERVER ********\n"
	rsync -auvPh --stats --max-size=80000kb --delete --filter="protect ~*" --exclude=.metadata/ /home/peet/workspace/ uni-cuda@peet-server.no-ip.org:/home/uni-cuda/workspace

	# -----------------------------------------------------------------------------------------
	# TURN OFF PC
	# -----------------------------------------------------------------------------------------

	sudo shutdown -h now
fi
