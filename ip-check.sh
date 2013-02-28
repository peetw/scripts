#!/bin/sh

# Get current external IP address from internet
IP_EXT=$(curl --silent http://ipecho.net/plain)

# Read cached IP from file
CACHE_FILE="/home/peet/scripts/.ip-cache"
IP_CACHED="0"

if [ -r "$CACHE_FILE" ]; then
	read IP_CACHED < "$CACHE_FILE"
fi

# Check if IP address has changed; if yes, alert over email and update cache file
if [ "$IP_EXT" != "$IP_CACHED"  ] && [ "$IP_EXT" != "" ]; then
	echo "$IP_EXT" > "$CACHE_FILE"
	echo "\nIP was: $IP_CACHED\nIP now: $IP_EXT" | mail -s "SERVER - IP address changed" peet.whittaker@gmail.com
fi
