#!/bin/sh

viewHelp () {
cat << EOF
# -----------------------------------------------------------------------------
# Executes the commands contained in scripts added to: ~/Dropbox/run and sends
# notification email on success / failure. Note that this script is called
# automatically by incrontab.
#
#   Usage:
#       $0 DIR FILE
#
#   Where:
#       FILE is a script to be executed
# -----------------------------------------------------------------------------
EOF
}

# Get script name
EXEC="$1/$2"

# Ignore temporary system files and directories
if [ $(echo "$EXEC" | sed -e '/^\./d' -e '/\/\./d' -e '/\/$/d') ]; then

	# Run script
	chmod +x "$EXEC"
	$EXEC || FAIL=1

	# Check result
	if [ "$FAIL" ]; then
		SUB="Subject: ADMIN: Remote script failure"
		MSG="The following file failed to run properly:\n\n$EXEC"
	else
		SUB="Subject: ADMIN: Remote script success"
		MSG="The following file ran successfully:\n\n$EXEC"
	fi

	# Send notification mail (note 2 newlines after subject and full ssmtp path)
	EMAIL="peet.whittaker@gmail.com"
	HEAD="To: $EMAIL\nFrom: $EMAIL"
	echo "$HEAD\n$SUB\n\n$MSG" | /usr/sbin/ssmtp "$EMAIL"
fi
