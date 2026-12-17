"""Does winning the toss win the match? Test it on real IPL data.

Run:  python toss.py            (python3 on Mac/Linux)
Needs only Python 3, no extra packages. The data is already here: data/matches.csv
"""
import csv
from collections import defaultdict

# Step 1: look at the data. One row per match.
with open("data/matches.csv", newline="") as f:
    matches = list(csv.DictReader(f))
m = matches[0]
print("Step 1.", len(matches), "matches. The first one:", m["team1"], "vs", m["team2"],
      "| toss won by", m["toss_winner"], "| match won by", m["winner"])

# Step 2: for every match, did the toss winner also win the match?
# Ties and no-result matches have an empty winner, so we skip them.
played = toss_won_match = 0
by_season = defaultdict(lambda: [0, 0])          # season -> [matches, toss winner won]
for m in matches:
    if not m["winner"]:
        continue
    same = m["winner"] == m["toss_winner"]
    played += 1
    toss_won_match += same
    by_season[m["season"]][0] += 1
    by_season[m["season"]][1] += same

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
# the typical wobble is about 100 * sqrt(0.25 / n) percentage points.
wobble = 100 * (0.25 / played) ** 0.5
print(f"\nStep 5. With {played} matches, luck alone moves a coin-flip result by about +/-{wobble:.1f} points.")
print(f"        Our result is {pct - 50:+.1f} points from 50. That is within about {abs(pct - 50) / wobble:.1f} wobbles of a coin flip.")
