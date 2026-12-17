# Data: IPL matches

`matches.csv` is ready to use: one row per IPL match from 2007/08 to 2026 (1,243 matches).

| Column | Meaning |
|---|---|
| `match_id` | Cricsheet's id for the match |
| `season`, `date`, `city` | when and where |
| `team1`, `team2` | the two teams |
| `toss_winner`, `toss_decision` | who won the toss, and whether they chose to `bat` or `field` |
| `winner` | who won the match. **Empty = tie or no result** |

## Credit and licence
The data comes from [Cricsheet](https://cricsheet.org/), released under the Open Data Commons Attribution License (ODC-By). `matches.csv` is a summary built from their ball-by-ball files with `build_matches_csv.py`. Please credit Cricsheet if you reuse it.

## Rebuild it from the raw files (optional)
1. Download **`ipl_json.zip`** from https://cricsheet.org/downloads/ and unzip it into a new folder.
2. From the folder above, run `python build_matches_csv.py <that folder>`.
