#!/bin/bash

# Use optional date argument (MM-DD-YYYY), defaults to today's date
DATE=${1:-$(date +"%m-%d-%Y")}
LOCATION="Ford"

# API for Purdue University dining services
URL="https://api.hfs.purdue.edu/menus/v2/locations/$LOCATION/$DATE"

echo "Fetching menu for $LOCATION on $DATE..."

# Fetch the menu data from the API
RESPONSE=$(curl -s "$URL")

# Quick summary of meals and item counts using jq for initial testing
echo "$RESPONSE" | jq -r '
  if ([.Meals[].Stations[].Items[]] | length) == 0 then
    "No menu items found for this date."
  else
    .Meals[] | "\(.Name) (\(.Status)): \([.Stations[].Items[]] | length) items"
  end
'