# Purdue-Protein

A Bash-based command-line tool that parses the Purdue dining API to find high-protein meal options.

## The Problem

Purdue students that are into fitness and the gym face the daily issue of going through the Purdue dining app to find the items with the highest protein and where they are located. Students have to open the app, search through each dining hall, find items with the highest protein and a low amount of calories, and then decide where to go. Protein, calories, and other macronutrients are crucial measures to track if you are trying to build muscle, and as someone who goes to the gym consistently, I need an extremely quick and easy way to find the item with the most protein and optionally a low amount of calories. The best option is also often at a hall that is farther away, so I also wanted to know whether the extra walk is worth it.

## How It Works

The program is a Bash script that runs live in the terminal and uses `curl` and `jq`. For a given day (today by default), it requests each dining hall's menu from the Purdue HFS API. The script then makes a second request for every item to get its nutrition data, and uses `jq` to pull out protein, calories, fat, and carbs from the returned JSON. The script then ranks and filters the items, outputting the top options in protein and protein-per-calorie for each dining hall, along with a score of if it is worth it to walk to the hall from the corec based on Wiley's walk and options. The best item of each kind across all halls is shown at the end.

![System Diagram](docs/System_Diagram.drawio.png)

## Tech Stack

- **Language:** Bash
- **Libraries:** None
- **External tools:** curl, jq, Purdue Housing & Food Services (HFS) Dining Menus API

## Setup & Usage

### Requirements
- A Bash environment: Linux, macOS, or Windows using WSL or Git Bash
- `curl` and `jq`
- An internet connection, since the script reads live data from the Purdue dining API

### Installation

1. Install `curl` and `jq`. Check whether you already have them:
   ```bash
   curl --version
   jq --version
   ```
   If either command is not found, install it:
   - macOS: `brew install jq` (curl is preinstalled)
   - Ubuntu/Debian/WSL: `sudo apt update && sudo apt install curl jq`
   - Windows (Git Bash): `winget install jqlang.jq`. WSL users can use the Ubuntu command above instead.

2. Clone the repository:
    `git clone https://github.com/r8lee8-gh/Purdue-Protein.git`

3. Go into the project folder:
   `cd Purdue-Protein`

4. Make the script executable:
   `chmod +x purdue-protein.sh`

### Running the script

Follow this format:
```bash
./purdue-protein.sh [MM-DD-YYYY] [min_protein]
```

Both arguments are optional. If you give both, the date must come first.

| Command | Output |
| :--- | :--- |
| `./purdue-protein.sh` | Today's results, no minimum protein |
| `./purdue-protein.sh 11-30-2026` | Results for a specific date |
| `./purdue-protein.sh 30` | Today's results, but only items with at least 30g of protein |
| `./purdue-protein.sh 11-30-2026 30` | Results for a specific date and a minimum protein of 30g |

Note: Expect each command to take about a minute. 

### Example

Input:
```bash
./purdue-protein.sh 11-23-2026 15
```

Output (shortened to one hall and final rankings):
```
Checking Windsor for 11-23-2026:
Most protein:
  Halal Hoisin Chicken Thigh - Protein: 23.3822g | Calories: 230.2685 | Fat: 8.6663 | Carbs: 16.0695 | Protein per 100 cal: 10.0
  Halal Kashmir Chicken - Protein: 22.0763g | Calories: 140.1465 | Fat: 3.7531 | Carbs: 3.0894 | Protein per 100 cal: 15.7
  Battered Dill Pickles - Protein: 17.1431g | Calories: 800.0002 | Fat: 25.7141 | Carbs: 125.7144 | Protein per 100 cal: 2.1

Leanest protein (most protein per 100 calories, at least 10g protein):
  Halal Kashmir Chicken - Protein: 22.0763g | Calories: 140.1465 | Fat: 3.7531 | Carbs: 3.0894 | Protein per 100 cal: 15.7
  Halal Hoisin Chicken Thigh - Protein: 23.3822g | Calories: 230.2685 | Fat: 8.6663 | Carbs: 16.0695 | Protein per 100 cal: 10.0
  Meat Spaghetti Sauce - Protein: 15.3430g | Calories: 270.4169 | Fat: 16.0324 | Carbs: 20.0851 | Protein per 100 cal: 5.5
Walk-worthiness: +2 min vs Wiley, no extra protein - Not worth it

[Other halls]

-----Best items on campus for 11-23-2026-----
Highest protein: Wiley - Chorichicken - Protein: 37.0687g | Calories: 328.4320 | Fat: 17.9330 | Carbs: 2.0607 | Protein per 100 cal: 11.2
Leanest protein: Hillenbrand - Braised Chicken Breast - Protein: 26.3246g | Calories: 131.6226 | Fat: 3.0375 | Carbs: 0.0000 | Protein per 100 cal: 19.8
```

### Reading the output

For each hall, the script prints the top three items by total protein, the top three by protein per 100 calories, and a walk-worthiness line comparing that hall to Wiley (starting from the CoRec). It ends with the best items across all halls.

## Demo
Video Walkthrough: [Youtube](https://www.youtube.com/watch?v=dcKPo1_erLM)

## Roadmap

- [x] Implement macronutrient efficiency ratios (protein-to-calorie ratio)
- [x] Calculate a "Walk-Worthiness" score based on walking distance vs. protein payoff
- [ ] Build a local taste-rating scoring system to balance preferences against nutritional value


## Author
Robert Lee, [GitHub](https://github.com/r8lee8-gh)
