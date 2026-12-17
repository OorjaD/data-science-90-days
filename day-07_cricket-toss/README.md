# 🏏 Day 7 · Does winning the toss win the match? (IPL data)

Everyone says "win the toss, win the match". Let's test it on real data. About 20 minutes, no extra packages.

## What you'll learn
- Read many JSON files and pull out the two facts you need.
- Count and turn counts into a percentage.
- Break a result down by season.
- Ask "could luck alone explain this?" before you believe a number.

## Steps
1. The data is already here: [`data/matches.csv`](data/) (columns explained in [`data/README.md`](data/README.md)).
2. Run it from this folder: `python toss.py` (use `python3` on Mac/Linux).
3. Read [`toss.py`](toss.py) top to bottom. Each step is numbered and commented.

## What I found
In 1,218 IPL matches with a result, the toss winner won 628 (**51.6%**). That's barely better than a coin flip. By season it swings, from about 44% in 2024 to about 61% in 2025.

## Try it yourself
- Does choosing to bowl first win more often than choosing to bat first? (column `toss_decision`)
- Does it matter in finals only?
- Pick one team. Does that team do better when it wins the toss?

## Credit
Data: [Cricsheet](https://cricsheet.org/), ODC-By licence.
