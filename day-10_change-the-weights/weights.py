"""Day 10 · Same data, only the weights change. Watch one batter's rank move.

Run:  python weights.py        (python3 on Mac/Linux)
Needs only Python 3 and ../day-08_ipl-batter-stats/batters.csv
"""
import csv, statistics as st

PLAYER, MIN_BALLS = "V Kohli", 1000

with open("../day-08_ipl-batter-stats/batters.csv") as f:
    rows = [r for r in csv.DictReader(f) if int(r["balls"]) >= MIN_BALLS]
for r in rows:
    runs, balls, fs, outs = int(r["runs"]), int(r["balls"]), int(r["fours_sixes"]), int(r["outs"])
    r["speed"], r["power"], r["steady"] = runs / balls * 100, fs / balls * 100, runs / max(outs, 1)
for key in ("speed", "power", "steady"):                       # same z-scores as Day 9
    vals = [r[key] for r in rows]; mean, sd = st.mean(vals), st.pstdev(vals)
    for r in rows:
        r["z_" + key] = (r[key] - mean) / sd

def rank_of(player, w_speed, w_power, w_steady):
    """rank of `player` when the three numbers get these weights"""
    ordered = sorted(rows, key=lambda r: -(w_speed * r["z_speed"] + w_power * r["z_power"] + w_steady * r["z_steady"]))
    return [r["batter"] for r in ordered].index(player) + 1, ordered[0]["batter"]

settings = {
    "same weight for all three": (1, 1, 1),
    "only strike rate":          (1, 0, 0),
    "only fours and sixes":      (0, 1, 0),
    "only consistency":          (0, 0, 1),
}
print(f"{PLAYER}: rank out of {len(rows)} batters")
for name, w in settings.items():
    rank, top = rank_of(PLAYER, *w)
    print(f"  {name:<28} rank {rank:>2}   (number 1: {top})")
