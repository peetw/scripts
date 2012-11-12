#!/bin/sh

# -----------------------------------------------------------------------------------------
# SHUTOWN SCRIPT
#
# This script backs up selected folders to dropbox, USB and server and then turns off the PC
# -----------------------------------------------------------------------------------------

# Prompt for option
menu() {
	echo -n "Shutdown (s), backup to server (b), or backup and then shut down (y)?  "
	read ans

	if [ "$ans" != "y" ] && [ "$ans" != "b" ] && [ "$ans" != "s" ]; then
		echo "\nERROR: Incorrect option\n"
		menu
	fi
}
menu

if [ "$ans" = "y" ] || [ "$ans" = "b" ]; then
	# -----------------------------------------------------------------------------------------
	# DETERMINE USER
	# -----------------------------------------------------------------------------------------
	if [ $(hostname) = "cuda" ]; then
		user="uni-cuda"
	elif [ $(hostname) = "home-desktop" ]; then
		user="home-desktop"
	else
		echo "ERROR: PC name not recognised, please add or modify users"
		exit
	fi
	

	# -----------------------------------------------------------------------------------------
	# BACKUP SOURCE CODE
	# -----------------------------------------------------------------------------------------
	/home/peet/scripts/./backup_src.sh


	# -----------------------------------------------------------------------------------------
	# MIRROR PHD DOCUMENTS TO DROPBOX
	# -----------------------------------------------------------------------------------------
	echo "\n******** SYNCING PHD DOCUMENTS TO DROPBOX ********\n"
	rsync -auvqPh --stats --delete --filter="protect ~*" /home/peet/Documents/ /home/peet/Dropbox/PhD | grep -v ".*/$"


	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO USB
	# -----------------------------------------------------------------------------------------
	if [ -d /media/USB_WD160GB ]; then
		echo "\n******** SYNCING DESKTOP TO USB ********\n"
		rsync -auvPh --no-l --stats --delete --filter="protect ~*" /home/peet/Desktop/ /media/USB_WD160GB/home/"$user"/Desktop | grep -v ".*/$"
		
		echo "\n******** SYNCING DOCUMENTS TO USB ********\n"
		rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Documents/ /media/USB_WD160GB/home/"$user"/Documents | grep -v ".*/$"
		
		echo "\n******** SYNCING SCRIPTS TO USB ********\n"
		rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/scripts/ /media/USB_WD160GB/home/"$user"/scripts | grep -v ".*/$"
		
		echo "\n******** SYNCING WORKSPACE TO USB ********\n"
		rsync -auvPh --stats --delete --filter="protect ~*" --exclude=.metadata/ --exclude=.default_includes /home/peet/workspace/ /media/USB_WD160GB/home/"$user"/workspace | grep -v ".*/$"
	else
		echo "\n******** ERROR: USB_WD160GB NOT MOUNTED ********\n"
	fi


	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO SERVER
	# -----------------------------------------------------------------------------------------
	echo "\n******** SYNCING DESKTOP TO SERVER ********\n"
	rsync -auvPh --no-l --stats --delete --filter="protect ~*" /home/peet/Desktop/ "$user"@peet-server.no-ip.org:~/Desktop | grep -v ".*/$"

	echo "\n******** SYNCING DOCUMENTS TO SERVER ********\n"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Documents/ "$user"@peet-server.no-ip.org:~/Documents | grep -v ".*/$"

	echo "\n******** SYNCING SCRIPTS TO SERVER ********\n"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/scripts/ "$user"@peet-server.no-ip.org:~/scripts | grep -v ".*/$"

	echo "\n******** SYNCING WORKSPACE TO SERVER ********\n"
	rsync -auvPh --stats --delete --filter="protect ~*" --exclude=.metadata/ --exclude=.default_includes /home/peet/workspace/ "$user"@peet-server.no-ip.org:~/workspace | grep -v ".*/$"
fi

if [ "$ans" = "y" ] || [ "$ans" = "s" ]; then
	# -----------------------------------------------------------------------------------------
	# TURN OFF PC
	# -----------------------------------------------------------------------------------------
	sudo shutdown -h now
fi
