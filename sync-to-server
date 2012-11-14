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

# Verbose notifications
notify() {
	echo "\n\n\n# ----------------------------------------------------------------------"
	echo "# "$1
	echo "# ----------------------------------------------------------------------\n"
}

if [ "$ans" = "y" ] || [ "$ans" = "b" ]; then
	# -----------------------------------------------------------------------------------------
	# DETERMINE USER
	# -----------------------------------------------------------------------------------------
	if [ $(hostname) = "cuda" ]; then
		user="uni-cuda"
	elif [ $(hostname) = "home-desktop" ]; then
		user="home-desktop"
	else
		echo "\n\nERROR: PC name not recognised, please add or modify users\n\n"
		exit
	fi
	

	# -----------------------------------------------------------------------------------------
	# BACKUP SOURCE CODE
	# -----------------------------------------------------------------------------------------
	/home/peet/scripts/./backup_src.sh


	# -----------------------------------------------------------------------------------------
	# MIRROR PHD DOCUMENTS TO DROPBOX
	# -----------------------------------------------------------------------------------------
	notify "SYNCING PHD DOCUMENTS TO DROPBOX"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Documents/ /home/peet/Dropbox/PhD | grep -v ".*/$"


	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO USB
	# -----------------------------------------------------------------------------------------
	if [ -d /media/USB_WD160GB ]; then
		notify "SYNCING DESKTOP TO USB"
		rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Desktop/ /media/USB_WD160GB/home/"$user"/Desktop | grep -v ".*/$"
		
		notify "SYNCING DOCUMENTS TO USB"
		rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Documents/ /media/USB_WD160GB/home/"$user"/Documents | grep -v ".*/$"
		
		notify "SYNCING SCRIPTS TO USB"
		rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/scripts/ /media/USB_WD160GB/home/"$user"/scripts | grep -v ".*/$"
		
		notify "SYNCING WORKSPACE TO USB"
		rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=/home/peet/scripts/workspace.excl /home/peet/workspace/ /media/USB_WD160GB/home/"$user"/workspace | grep -v ".*/$"
	else
		echo "\n\nERROR: USB_WD160GB NOT MOUNTED\n\n"
	fi


	# -----------------------------------------------------------------------------------------
	# MIRROR HOME FOLDER TO SERVER
	# -----------------------------------------------------------------------------------------
	notify "SYNCING DESKTOP TO SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Desktop/ "$user"@peet-server.no-ip.org:~/Desktop | grep -v ".*/$"

	notify "SYNCING DOCUMENTS TO SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/Documents/ "$user"@peet-server.no-ip.org:~/Documents | grep -v ".*/$"

	notify "SYNCING SCRIPTS TO SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" /home/peet/scripts/ "$user"@peet-server.no-ip.org:~/scripts | grep -v ".*/$"

	notify "SYNCING WORKSPACE TO SERVER"
	rsync -auvPh --stats --delete --filter="protect ~*" --exclude-from=/home/peet/scripts/workspace.excl /home/peet/workspace/ "$user"@peet-server.no-ip.org:~/workspace | grep -v ".*/$"
fi

if [ "$ans" = "y" ] || [ "$ans" = "s" ]; then
	# -----------------------------------------------------------------------------------------
	# WAIT UNTIL DROPBOX FINISHED SYNCING THEN TURN OFF PC
	# -----------------------------------------------------------------------------------------
	status=$(dropbox status)
	while test "$status" != "Idle"; do
		if [ "$status" = "Dropbox isn't running!" ]; then
			echo "\n\nERROR: Dropbox is not running\n\n"
			sudo shutdown -h now
		elif [ "$status" = "Dropbox isn't responding!" ]; then
			echo "\n\nERROR: Dropbox is not responding\n\n"
			sudo shutdown -h now
		fi
		status=$(dropbox status)
	done
		
	sudo shutdown -h now
fi
