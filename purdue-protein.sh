#!/bin/bash

date_str=$(date +"%m-%d-%Y")

# Default is 0 so there is no minimum unless one is given
min_protein=0

# If $1 has a dash, treat it as a date; otherwise treat it as min_protein
if [[ "$1" == *-* ]]; then
  date_str="$1"
  if [ "$2" != "" ]; then
    min_protein="$2"
  fi
elif [ "$1" != "" ]; then
  min_protein="$1"
fi

locations="Ford Wiley Windsor Hillenbrand Earhart"

# Loop through each dining hall location and fetch the menu for the specified date
for location in $locations; do

  url="https://api.hfs.purdue.edu/menus/v2/locations/$location/$date_str"
  
  echo "----------------------------------------"
  echo "Checking $location for $date_str:"

  json=$(curl -s "$url")

  items=$(echo "$json" | jq '[.Meals[].Stations[].Items[]] | length')

  if (( "$items" == 0 )); then
    echo "No meals today for $location."
    continue
  fi

  # sort -u removes repeats, since the same item can be on more than one meal
  ids=$(echo "$json" | jq -r '.Meals[].Stations[].Items[] | select(.NutritionReady == true) | .ID' | sort -u)

  # Keep track of the top 3 for this location (reset for every location)
  first_protein=0
  first_line=""
  second_protein=0
  second_line=""
  third_protein=0
  third_line=""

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

      line="$name - Protein: ${protein}g | Calories: $calories | Fat: $fat | Carbs: $carbs"

      # Check if this item beats first, second, or third place
      if [[ "$protein_int" -gt "$first_protein" ]]; then
        third_protein=$second_protein
        third_line=$second_line
        second_protein=$first_protein
        second_line=$first_line
        first_protein=$protein_int
        first_line=$line
      elif [[ "$protein_int" -gt "$second_protein" ]]; then
        third_protein=$second_protein
        third_line=$second_line
        second_protein=$protein_int
        second_line=$line
      elif [[ "$protein_int" -gt "$third_protein" ]]; then
        third_protein=$protein_int
        third_line=$line
      fi

    fi

  done

  # Print whatever top items were found
  if [[ "$first_line" == "" ]]; then
    echo "No items found with at least $min_protein grams of protein at $location."
  else
    echo "$first_line"
    if [[ "$second_line" != "" ]]; then
      echo "$second_line"
    fi
    if [[ "$third_line" != "" ]]; then
      echo "$third_line"
    fi
  fi

done