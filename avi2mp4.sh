#!/bin/sh

viewHelp () {
cat << EOF
# -----------------------------------------------------------------------------
# Convert videos from AVI to MP4 using HandBrakeCLI. AVI files will be deleted
# after conversion to MP4
#
#   Usage:
#       $0 [options] DIRS...
#
#   Options:
#       -h        View this text
#
#   Where:
#       Each DIR contains AVI files
# -----------------------------------------------------------------------------
EOF
[ "$1" ] && echo "\n  *** $1 ***\n"
exit 1
}

# Process command line options
while getopts ":h" opt; do
	case $opt in
		h)
			viewHelp
			;;
		\?)
			viewHelp "Invalid option: -$OPTARG"
			;;
		:)
			viewHelp "Option -$OPTARG requires an argument"
			;;
	esac
done

# Remove options from argument list and check for arguments
shift $((OPTIND-1))
if [ "$#" -lt 1 ]; then
	viewHelp "Please specify at least one directory"
fi

# Loop through each DIR
for DIR in "$@"; do

	# Get list of AVI videos in DIR
	for FILE in "$DIR/"*.avi; do

		# Convert video
		echo "Processing $FILE"
		HandBrakeCLI -i "$FILE" -o "${FILE%.avi}.mp4" -e x264 --x264-preset medium --x264-profile high --h264-level 4.1 -x level=4.1:ref=1:weightp=1:subme=2:mixed-refs=0:trellis=0:vbv-bufsize=200000:vbv-maxrate=200000:rc-lookahead=10 -2 -b 20000 -T -r 30 --modulus 2 --loose-anamorphic 2>/dev/null && SUCCESS=1

		# Remove AVI file
		if [ "$SUCCESS" ]; then
			rm "$FILE"
		fi

		# Reset flag
		SUCCESS=""
	done
done
