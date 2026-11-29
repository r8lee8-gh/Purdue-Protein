#!/bin/bash

# Shows the highest-protein items at each dining hall for a day,
# ranked by total protein and by protein per calorie. Also shows whether a
# farther hall is worth the extra walk compared to Wiley, starting from the CoRec.

if ! command -v jq > /dev/null; then
  echo "Error: jq is not installed. Please install it and try again."
  exit 1
fi

if [[ "$#" -gt 2 ]]; then
  echo "Error: too many arguments. Correct usage: ./purdue-protein.sh [MM-DD-YYYY] [min_protein]"
  exit 1
fi

date_str=$(date +"%m-%d-%Y")



# Default is 0 so there is no minimum unless one is given
min_protein=0

# Without a minimum here, a very small item would win the protein-per-calorie list
ratio_min_protein=10

# If $1 has a dash, treat it as a date, otherwise treat it as min_protein
if [[ "$1" == *-* ]]; then
  date_str="$1"
  if [ "$2" != "" ]; then
    min_protein="$2"
  fi
elif [ "$1" != "" ]; then
  min_protein="$1"
fi

# This only checks the format, an extreme date like 99-99-2026 still passes. 
# =~ is a bash regex operator to check if the string matches the regex pattern.
if ! [[ "$date_str" =~ ^[0-9]{2}-[0-9]{2}-[0-9]{4}$ ]]; then
  echo "Error: '$date_str' is not a valid date. Use MM-DD-YYYY, like 11-30-2026."
  exit 1
fi

if ! [[ "$min_protein" =~ ^[0-9]+$ ]]; then
  echo "Error: minimum protein must be a whole number, like 25"
  exit 1
fi

# These are set before the loop so they are not reset each iteration
best_protein_value=0
best_protein_line=""
best_protein_hall=""
best_ratio_value=0
best_ratio_line=""
best_ratio_hall=""

# Wiley goes first because it is closest to the CoRec, helping the walk-worthiness calculation
locations="Wiley Ford Windsor Hillenbrand Earhart"

# Wiley's walking time from the CoRec
baseline_minutes=1

# base protein val for walk-worthiness comparison
wiley_protein=0

# Loop through each dining hall location and fetch the menu for the specified date
for location in $locations; do

  url="https://api.hfs.purdue.edu/menus/v2/locations/$location/$date_str"

  echo "Checking $location for $date_str:"

  json=$(curl -s "$url")

  items=$(echo "$json" | jq '[.Meals[].Stations[].Items[]] | length')

  if (( "$items" == 0 )); then
    echo "No meals today for $location."
    continue
  fi

  # sort -u removes repeats, since the same item can be on more than one meal
  ids=$(echo "$json" | jq -r '.Meals[].Stations[].Items[] | select(.NutritionReady == true) | .ID' | sort -u)

  # Top 3 by total protein for this location (reset for every location)
  first_protein=0
  first_line=""
  second_protein=0
  second_line=""
  third_protein=0
  third_line=""

  # Top 3 by protein per 100 calories for this location (also reset)
  ratio_first=0
  ratio_first_line=""
  ratio_second=0
  ratio_second_line=""
  ratio_third=0
  ratio_third_line=""

  for id in $ids; do
    item_json=$(curl -s "https://api.hfs.purdue.edu/menus/v2/items/$id")
    name=$(echo "$item_json" | jq -r '.Name')
    protein=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Protein") | .Value')
    calories=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Calories") | .Value')
    fat=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Total fat") | .Value')
    carbs=$(echo "$item_json" | jq -r '.Nutrition[] | select(.Name == "Total Carbohydrate") | .Value')

    # The API returns decimals like 28.0376, but bash can only compare whole
    # numbers, so these drop everything after the decimal point. Consequence:
    # numbers like 28.04g and 28.84g tie, and the one seen first keeps the higher spot.
    protein_int=${protein%.*}
    calories_int=${calories%.*}


    # The 75g and 1500 calorie limits ignore bad API data, some items report a
    # whole batch (for example 150g protein and 3800 calories) instead of one serving
    if [[ "$protein_int" != "" ]] && [[ "$protein_int" != "null" ]] && [[ "$protein_int" -ge "$min_protein" ]] && [[ "$protein_int" -le 75 ]] && [[ "$calories_int" -le 1500 ]]; then

      # Bash has no decimals, so the ratio is multiplied by 10 to keep a decimal place. 
      ratio=0
      ratio_text="n/a"
      if [[ "$calories_int" != "" ]] && [[ "$calories_int" != "null" ]] && [[ "$calories_int" -gt 0 ]]; then
        ratio=$(( protein_int * 1000 / calories_int )) 
        ratio_text="$(( ratio / 10 )).$(( ratio % 10 ))"
      fi

      line="$name - Protein: ${protein}g | Calories: $calories | Fat: $fat | Carbs: $carbs | Protein per 100 cal: $ratio_text"

      # Check if this item beats first, second, or third place for total protein
      # A new best pushes the old first and second place down one spot.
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

      # Same idea for the ratio list, but only for items with enough protein
      if [[ "$ratio" -gt 0 ]] && [[ "$protein_int" -ge "$ratio_min_protein" ]]; then
        if [[ "$ratio" -gt "$ratio_first" ]]; then
          ratio_third=$ratio_second
          ratio_third_line=$ratio_second_line
          ratio_second=$ratio_first
          ratio_second_line=$ratio_first_line
          ratio_first=$ratio
          ratio_first_line=$line
        elif [[ "$ratio" -gt "$ratio_second" ]]; then
          ratio_third=$ratio_second
          ratio_third_line=$ratio_second_line
          ratio_second=$ratio
          ratio_second_line=$line
        elif [[ "$ratio" -gt "$ratio_third" ]]; then
          ratio_third=$ratio
          ratio_third_line=$line
        fi
      fi

    fi

  done

  if [[ "$first_line" == "" ]]; then
    echo "No items found with at least $min_protein grams of protein at $location."
  else
    echo "Most protein:"
    echo "  $first_line"
    if [[ "$second_line" != "" ]]; then
      echo "  $second_line"
    fi
    if [[ "$third_line" != "" ]]; then
      echo "  $third_line"
    fi
    echo ""
    echo "Leanest protein (most protein per 100 calories, at least ${ratio_min_protein}g protein):"
    if [[ "$ratio_first_line" == "" ]]; then
      echo "  No items qualified."
    else
      echo "  $ratio_first_line"
      if [[ "$ratio_second_line" != "" ]]; then
        echo "  $ratio_second_line"
      fi
      if [[ "$ratio_third_line" != "" ]]; then
        echo "  $ratio_third_line"
      fi
    fi
  fi

  # The best item on campus must be a hall's first place, so only each hall's first place is compared
  if [[ "$first_protein" -gt "$best_protein_value" ]]; then
    best_protein_value=$first_protein
    best_protein_line=$first_line
    best_protein_hall=$location
  fi
  if [[ "$ratio_first" -gt "$best_ratio_value" ]]; then
    best_ratio_value=$ratio_first
    best_ratio_line=$ratio_first_line
    best_ratio_hall=$location
  fi

  if [[ "$first_protein" -gt 0 ]]; then

    # Hardcoded from Google Maps because the dining API has no distance data
    case "$location" in
      Wiley)       walk_minutes=1 ;;
      Ford)        walk_minutes=7 ;;
      Windsor)     walk_minutes=3 ;;
      Hillenbrand) walk_minutes=7 ;;
      Earhart)     walk_minutes=15 ;;
    esac
  
    if [[ "$location" == "Wiley" ]]; then
      wiley_protein=$first_protein
      echo "Walk-worthiness: Wiley is closest to the CoRec ($walk_minutes min), so it is the baseline."
    elif [[ "$wiley_protein" == 0 ]]; then
      echo "Walk-worthiness: not available"
    else
      extra_minutes=$(( walk_minutes - baseline_minutes ))
      extra_protein=$(( first_protein - wiley_protein ))

      if [[ "$extra_protein" -le 0 ]]; then
        echo "Walk-worthiness: +${extra_minutes} min vs Wiley, no extra protein - Not worth it"
      else
        # Multiplied by 10 for one decimal place, same trick as the ratio above
        score10=$(( extra_protein * 10 / extra_minutes ))
        score_text="$(( score10 / 10 )).$(( score10 % 10 ))"

        # Thresholds are in tenths: 20 means 2.0g of extra protein per extra
        # minute. The verdicts are arbitrary, but they are meant to be a simple guide for whether
        # the extra walk is worth it.
        if [[ "$score10" -ge 20 ]]; then
          verdict="Worth the walk"
        elif [[ "$score10" -ge 10 ]]; then
          verdict="Maybe"
        else
          verdict="Not worth it"
        fi

        echo "Walk-worthiness: +${extra_protein}g protein for +${extra_minutes} min (${score_text}g per extra min) - $verdict"
      fi
    fi
  fi

  echo ""

done
echo ""
echo "-----Best items on campus for $date_str-----"
if [[ "$best_protein_line" == "" ]]; then
  echo "No items found on any menu."
else
  echo "Highest protein: $best_protein_hall - $best_protein_line"
  if [[ "$best_ratio_line" != "" ]]; then
    echo "Leanest protein: $best_ratio_hall - $best_ratio_line"
  else
    echo "Leanest protein: no items qualified."
  fi
fi