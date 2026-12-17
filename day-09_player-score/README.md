# 🏏 Day 9 · Build a player score

Reports say IPL teams use data companies to turn every player into **one score** (a "weighted composite", the idea behind the Most Valuable Player Index). The exact formula isn't public, so today you build your own simple one.

> This is my own demo formula. It is **not** the official MVPI or any team's real formula.

## What you'll learn
- Three numbers per batter: speed (strike rate), power (balls hit for 4 or 6) and steady (runs before getting out).
- Z-scores: putting different numbers on the same scale.
- Weights: adding the numbers up into one score.

## Steps
1. You need `../day-08_ipl-batter-stats/batters.csv`. It's already there.
2. From this folder run `python score.py` (use `python3` on Mac/Linux).
3. Read `score.py`. The five steps are numbered.

## What I found
With the same weight for all three numbers, 88 batters with 1,000+ balls: **1 Andre Russell, 2 Heinrich Klaasen, 3 Abhishek Sharma**. Virat Kohli, who has the most runs, is **27th**.

## Try it yourself
- Raise `MIN_BALLS` to 2,000. Who drops out? Does the top 3 change?
- Add a fourth number of your own.
