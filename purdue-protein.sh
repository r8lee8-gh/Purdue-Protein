#!/bin/bash


# variable for the date as a paramater, default to today if none provided
date_str=$(date +"%m-%d-%Y")
if [[ "$1" != "" ]]; then
  date_str="$1"
fi

# minimum protein threshold for filtering menu items
min_protein=20

# list of dining court locations to check
locations="Ford Wiley Windsor Hillenbrand Earhart"

# Loop through each dining hall location and fetch the menu for the specified date
for location in $locations; do

  url="https://api.hfs.purdue.edu/menus/v2/locations/$location/$date_str"

  echo "Checking $location for $date_str:"

  # Fetch the JSON data from the API
  json=$(curl -s "$url")

  # Count the number of items in the JSON data
  items=$(echo "$json" | jq '[.Meals[].Stations[].Items[]] | length')

  # Check if there are any meals available for the specified date, if not, move to next location
  if (( "$items" == 0 )); then
    echo "No meals today for $location."
    continue
  fi

  # Finds every menu item that has nutrition information available and extracts the ID for each item.
  # Then, it uses the ID to fetch the nutrition information for each item and prints the name and macros
  ids=$(echo "$json" | jq -r '.Meals[].Stations[].Items[] | select(.NutritionReady == true) | .ID')

  # Loop through each item and fetch the nutrition information
  for id in $ids; do
    item_json=$(curl -s "https://api.hfs.purdue.edu/menus/v2/items/$id")
    name=$(echo "$item_json" | jq -r '.Name')
    protein=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Protein") | .Value')
    calories=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Calories") | .Value')
    fat=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Total fat") | .Value')
    carbs=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Total Carbohydrate") | .Value')

    # Cut off anything after the decimal point for easier use of -ge
    protein_int=${protein%.*}

    if [[ "$protein_int" != "" ]] && [[ "$protein_int" != "null" ]] && [[ "$protein_int" -ge "$min_protein" ]]; then
      echo "$name - Protein: ${protein}g | Calories: $calories | Fat: $fat | Carbs: $carbs"
    fi

  done

done