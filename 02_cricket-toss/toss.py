"""Does winning the toss win the match? Test it on real IPL data.

Run:  python toss.py            (python3 on Mac/Linux)
Needs only Python 3, no extra packages. Download the data first: see data/README.md
"""
import glob, json, sys
from collections import defaultdict

DATA = sys.argv[1] if len(sys.argv) > 1 else "data"

# Step 1: look at ONE match file so you know what the data looks like.
files = sorted(glob.glob(f"{DATA}/*.json"))
if not files:
    sys.exit("No match files found. Follow data/README.md first.")
first = json.load(open(files[0]))["info"]
print("Step 1. One match:", first["teams"], "| toss won by", first["toss"]["winner"],
      "| match won by", first["outcome"].get("winner"))

# Step 2: for every match, record who won the toss and who won the match.
# Ties and no-result matches have no winner, so we skip them.
played = toss_won_match = 0
by_season = defaultdict(lambda: [0, 0])          # season -> [matches, toss winner won]
for f in files:
    info = json.load(open(f))["info"]
    winner = info.get("outcome", {}).get("winner")
    toss_winner = info.get("toss", {}).get("winner")
    if not winner or not toss_winner:
        continue
    same = winner == toss_winner
    played += 1
    toss_won_match += same
    by_season[str(info["season"])][0] += 1
    by_season[str(info["season"])][1] += same

# Step 3: turn the counts into a percentage.
pct = 100 * toss_won_match / played
print(f"\nStep 3. {played} matches with a result. The toss winner won {toss_won_match} of them = {pct:.1f}%")
print("A fair coin would give 50%.")

# Step 4: does it change season to season?
print("\nStep 4. By season (matches, % won by the toss winner)")
for season in sorted(by_season):
    n, w = by_season[season]
    print(f"  {season:8} {n:3} matches   {100 * w / n:5.1f}%")

# Step 5: how much can luck alone move this number? With n matches and a fair coin,
# the typical wobble is about 50 +/- 100 * sqrt(0.25 / n) percentage points.
wobble = 100 * (0.25 / played) ** 0.5
print(f"\nStep 5. With {played} matches, luck alone moves a coin-flip result by about +/-{wobble:.1f} points.")
print(f"        Our result is {pct - 50:+.1f} points from 50. That is within about {abs(pct - 50) / wobble:.1f} wobbles of a coin flip.")
