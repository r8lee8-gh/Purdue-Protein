# Purdue-Protein

A Bash-based command-line tool that parses the Purdue dining API to find high-protein meal options.

## The Problem

Purdue student that are into fitness and the gym face the daily issues of going through the Purdue dining app to find the items with the highest protein items and where they are located. Students have to open the app, search through each dining hall, find items with the highest protein and a low amount of calories, and decide where to go. Protein, calories, and other macronutrients are crucial measures to track if you are trying to build muscle, and as someone who goes to the gym consistently, I need an extremely quick and easy way to find the item with the most protein.

## How It Works

The software runs live via the terminal, making an HTTP request to fetch dining hall menu data from the Purdue HFS API. It then processes the returned JSON data to extract key nutritional data (such as protein, calories, and fat) and filters the results to display the highest-protein options.

## Tech Stack

- **Language:** Bash
- **Libraries:** None
- **External tools:** curl, jq, Purdue Housing & Food Services (HFS) Dining Menus API

## Setup & Usage
1. Ensure you are on an environment that can run Bash (Linux, macOS, Windows via WSL or Git Bash)
2. Install `curl` and `jq` based on your operating system. Curl often comes preinstalled, run curl --version to verify.
3. Clone the repository: `git clone https://github.com/r8lee8-gh/Purdue-Protein.git`
4. Navigate to the directory: `cd Purdue-Protein`
5. Make the script executable: `chmod +x purdue-protein.sh`
6. Run the script: `./purdue-protein.sh`

## Roadmap

- [ ] Calculate a "Walk-Worthiness" score based on walking distance vs. protein payoff
- [ ] Implement macronutrient efficiency ratios (protein-to-calorie and protein-to-fat ratios)
- [ ] Build a local taste-rating scoring system to balance preferences against nutritional value

## Author
Robert Lee, [GitHub](https://github.com/r8lee8-gh)
