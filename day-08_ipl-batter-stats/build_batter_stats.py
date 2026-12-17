"""Day 8 · Turn IPL ball-by-ball data into one row per batter.

Run:  python build_batter_stats.py <folder with the unzipped Cricsheet .json files>
Writes batters.csv here (already included, so you can skip this step and go to Day 9).
Needs only Python 3.
"""
import csv, glob, json, sys
from collections import defaultdict

src = sys.argv[1]

# Step 1: one running total per batter.
totals = defaultdict(lambda: {"runs": 0, "balls": 0, "fours_sixes": 0, "outs": 0})

# Step 2: walk through every ball of every match.
for path in glob.glob(f"{src}/*.json"):
    match = json.load(open(path))
    for innings in match.get("innings", []):
        for over in innings["overs"]:
            for ball in over["deliveries"]:
                b = totals[ball["batter"]]
                runs = ball["runs"]["batter"]
                b["runs"] += runs
                if "wides" not in ball.get("extras", {}):     # a wide is not a ball faced
                    b["balls"] += 1
                if runs in (4, 6):
                    b["fours_sixes"] += 1
                for w in ball.get("wickets", []):             # count the batter being out
                    if w["player_out"] == ball["batter"]:
                        totals[w["player_out"]]["outs"] += 1

# Step 3: keep batters with enough balls to be fair, and save.
rows = [{"batter": name, **t} for name, t in totals.items() if t["balls"] >= 300]
rows.sort(key=lambda r: -r["runs"])
with open("batters.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["batter", "runs", "balls", "fours_sixes", "outs"])
    w.writeheader(); w.writerows(rows)
print(len(rows), "batters written to batters.csv. Most runs:", rows[0]["batter"], rows[0]["runs"])
