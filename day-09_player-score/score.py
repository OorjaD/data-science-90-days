"""Day 9 · Build a player score: three numbers, the same weight each, added up.

Run:  python score.py        (python3 on Mac/Linux)
Needs only Python 3 and ../day-08_ipl-batter-stats/batters.csv
This is my own simple demo formula. It is NOT the official MVPI or any team's real formula.
"""
import csv, statistics as st

MIN_BALLS = 1000                        # only batters with enough balls to be fair

# Step 1: read the table from Day 8.
with open("../day-08_ipl-batter-stats/batters.csv") as f:
    rows = [r for r in csv.DictReader(f) if int(r["balls"]) >= MIN_BALLS]
print(len(rows), "batters with at least", MIN_BALLS, "balls")

# Step 2: three numbers for each batter.
for r in rows:
    runs, balls, fs, outs = int(r["runs"]), int(r["balls"]), int(r["fours_sixes"]), int(r["outs"])
    r["speed"] = runs / balls * 100          # strike rate: runs per 100 balls
    r["power"] = fs / balls * 100            # how often a ball goes for 4 or 6
    r["steady"] = runs / max(outs, 1)        # runs made before getting out

# Step 3: put the three on the same scale (z-score: how far above or below the average).
def zscores(key):
    vals = [r[key] for r in rows]
    mean, sd = st.mean(vals), st.pstdev(vals)
    return [(v - mean) / sd for v in vals]
for key in ("speed", "power", "steady"):
    for r, z in zip(rows, zscores(key)):
        r["z_" + key] = z

# Step 4: the same weight for each number, added up = the score.
for r in rows:
    r["score"] = (r["z_speed"] + r["z_power"] + r["z_steady"]) / 3

# Step 5: the leaderboard.
rows.sort(key=lambda r: -r["score"])
print("\nTop 5")
for rank, r in enumerate(rows[:5], 1):
    print(f"  {rank}. {r['batter']:<18} score {r['score']:.2f}")
for rank, r in enumerate(rows, 1):
    if r["batter"] == "V Kohli":
        print(f"\nV Kohli: {r['runs']} runs (the most in this data), but rank {rank} of {len(rows)} with this formula")
