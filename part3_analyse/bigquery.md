# Bonus · Same SQL, in the cloud: BigQuery  (roadmap Days 12–13)

Everything so far ran on your laptop (SQLite). Companies keep data in a **cloud data warehouse** like BigQuery. Good news: ~90% of what you wrote transfers.

## 1. Set up the free sandbox (no credit card)
1. Go to the BigQuery page in the Google Cloud console and follow the sandbox prompts to create a project.
2. Sandbox limits: 10 GB storage + 1 TB of queries per month, and **tables auto-delete after 60 days**.
3. The sandbox does **not** allow DML (`UPDATE`, `DELETE`, `INSERT`). That's why we clean with a read-only CTE below — the same style as the Part 2 challenge.

## 2. Warm up on a public dataset (Day 12)
BigQuery ships with public datasets in the `bigquery-public-data` project. Before you run anything, look at the **"This query will process X MB"** estimate in the top right — that's what counts against your 1 TB.

```sql
-- Most common baby names in the US (a classic first BigQuery query)
SELECT name, SUM(number) AS total
FROM `bigquery-public-data.usa_names.usa_1910_current`
GROUP BY name
ORDER BY total DESC
LIMIT 10;
```

## 3. Load your FIFA data (Day 13)
**Option A — upload the clean table**
1. Run `python setup/export_clean.py` → creates `data/players_clean.csv`.
2. In BigQuery: your project → **Create dataset** → name it `fifa`.
3. In the dataset → **Create table** → Source: *Upload* → pick the CSV → Table name: `players_final` → Schema: *Auto detect* → Create.

**Option B — upload the raw Kaggle file and clean it in BigQuery** (harder, better practice)
Upload `fifa21 raw data v2.csv` as `fifa.raw_players`. BigQuery may rename columns with symbols (e.g. `↓OVA`, `W/F`) — check the **Schema** tab and use the names it shows.

## 4. SQLite → GoogleSQL cheat sheet

| What | SQLite (this repo) | BigQuery (GoogleSQL) |
|---|---|---|
| Table name | `players_final` | `` `your-project.fifa.players_final` `` (backticks) |
| Safe convert | `CAST(x AS INTEGER)` | `SAFE_CAST(x AS INT64)` → NULL instead of an error |
| Position of text | `INSTR(s, 'x')` | `STRPOS(s, 'x')` |
| Substring | `SUBSTR(s, 1, 4)` | `SUBSTR(s, 1, 4)` (same!) |
| Pattern extract | lots of SUBSTR/INSTR | `REGEXP_EXTRACT(s, r'(\d+)')` |
| Parse a date | printf + month trick | `PARSE_DATE('%b %e, %Y', 'Jul 1, 2017')` |
| Number format | `printf('€%,d', x)` | `FORMAT('%\'d', x)` |
| Window functions | same | same |

## 5. Cleaning in one query (Option B)
```sql
CREATE OR REPLACE TABLE fifa.players_bq AS
WITH base AS (
  SELECT
    SAFE_CAST(ID AS INT64) AS id,
    LongName              AS full_name,
    Nationality           AS nationality,
    SAFE_CAST(Age AS INT64) AS age,
    TRIM(Club, '\n\r\t ') AS club,
    Height, Weight,
    REPLACE(Value, '€', '') AS v
  FROM fifa.raw_players
)
SELECT
  id, full_name, nationality, age, club,
  CASE
    WHEN ENDS_WITH(Height, 'cm') THEN SAFE_CAST(REPLACE(Height, 'cm', '') AS FLOAT64)
    ELSE ROUND(SAFE_CAST(REGEXP_EXTRACT(Height, r"^(\d+)'") AS FLOAT64) * 30.48
             + SAFE_CAST(REGEXP_EXTRACT(Height, r"'(\d+)") AS FLOAT64) * 2.54)
  END AS height_cm,
  CASE
    WHEN ENDS_WITH(v, 'M') THEN SAFE_CAST(REPLACE(v, 'M', '') AS FLOAT64) * 1e6
    WHEN ENDS_WITH(v, 'K') THEN SAFE_CAST(REPLACE(v, 'K', '') AS FLOAT64) * 1e3
    ELSE SAFE_CAST(v AS FLOAT64)
  END AS value_eur
FROM base;
```
Compare with Part 2: `REGEXP_EXTRACT` replaces a whole page of `SUBSTR`/`INSTR`. Your turn: add weight and wage.

## 6. Partitioning and clustering (concepts, Day 13)
On 18k rows you won't feel a difference — on billions of rows it decides your bill.

- **Partitioning** splits a table into chunks, usually by date. A query with `WHERE joined_date >= '2020-01-01'` only reads the matching chunks.
- **Clustering** sorts the data inside the table by up to 4 columns, so filters on them scan less.

```sql
CREATE OR REPLACE TABLE fifa.players_clustered
CLUSTER BY nationality, club AS
SELECT * FROM fifa.players_final;
```
Run the same `WHERE nationality = 'Brazil'` query on both tables and compare the "bytes processed".
