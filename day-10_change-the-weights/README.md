# 🏏 Day 10 · Same data, different weights

Yesterday Kohli was 27th. Today you change **only the weights** and watch his rank move.

## What you'll learn
- Sensitivity: how much a result depends on a choice you made.
- Why "who's the best?" depends on who writes the formula.

## Steps
1. From this folder run `python weights.py` (use `python3` on Mac/Linux). It needs `../day-08_ipl-batter-stats/batters.csv`.
2. Read `weights.py`, then change the weights in `settings` and run it again.

## What I found
V Kohli, out of 88 batters with 1,000+ balls:

| Weights | Rank | Number 1 |
|---|---|---|
| same for all three | 27 | AD Russell |
| only strike rate | 47 | AD Russell |
| only fours and sixes | 56 | SP Narine |
| only consistency | 8 | B Sai Sudharsan |

## Try it yourself
- Try your own mix, like (0.2, 0.1, 0.7). Where does Kohli land?
- Pick another batter in `PLAYER`. Whose rank changes the most between settings?
