#!/bin/sh

# -----------------------------------------------------------------------------------------
# Loop through all PDF papers and create basic bibtex entries
# -----------------------------------------------------------------------------------------

# Paper directory
DIR="/home/peet/papers"

# Create new bibtex file in home folder
BIB="/home/peet/papers.bib"
echo "" > "$BIB"

# Loop through all pdf papers
for file in $DIR/*.pdf; do
	name=$(basename "$file")
	year=$(echo "$name" | colrm 5)
	title=$(echo "$name" | colrm 1 5 | sed -e 's/ ([^()]*).pdf//g')
	author=$(echo "$name" | sed -e 's/^.*\((.*)\).*/\1/g' -e 's/(//g' -e 's/)//g' -e 's/,/ and/g')
	key="$(echo "$author" | awk '{if(NF==1) {print $1} else if($1=="Environment") {print "EA"} else {print $2}}')""-""$(echo "$year" | colrm 1 2)"
	fileloc=$(echo "$file" | sed -e 's/:/\\:/g')

	echo "@OTHER{$key," >> "$BIB"
	echo "\tauthor = {$author}," >> "$BIB"
	echo "\ttitle = {$title}," >> "$BIB"
	echo "\tyear = {$year}," >> "$BIB"
	echo "\tfile = {:$fileloc:PDF},\n}\n" >> "$BIB"
done
