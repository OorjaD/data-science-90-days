"""Optional: rebuild data/matches.csv from Cricsheet's raw files.

You do NOT need this to follow the tutorial: data/matches.csv is already here.
Use it only if you want to start from the raw files (see data/README.md).

Run:  python build_matches_csv.py <folder with the unzipped Cricsheet .json files>
"""
import csv, glob, json, os, sys

src = sys.argv[1]
rows = []
for f in sorted(glob.glob(f"{src}/*.json")):
    i = json.load(open(f))["info"]
    rows.append({
        "match_id": os.path.basename(f)[:-5],
        "season": i["season"],
        "date": i["dates"][0],
        "city": i.get("city", ""),
        "team1": i["teams"][0],
        "team2": i["teams"][1],
        "toss_winner": i["toss"]["winner"],
        "toss_decision": i["toss"]["decision"],
        "winner": i.get("outcome", {}).get("winner", ""),   # empty = tie or no result
    })
rows.sort(key=lambda r: (r["date"], r["match_id"]))
with open("data/matches.csv", "w", newline="") as out:
    w = csv.DictWriter(out, fieldnames=list(rows[0]))
    w.writeheader(); w.writerows(rows)
print(len(rows), "matches written to data/matches.csv")
