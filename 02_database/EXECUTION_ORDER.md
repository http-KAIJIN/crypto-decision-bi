# Database Execution Order — crypto_dw

Execute scripts in this exact sequence in MySQL Workbench.

## Step 1 — Reset (only if needed)
```
ddl/00_drop_all.sql
```
Warning: destroys all data. Only run to start from scratch.

## Step 2 — Create Database
```
ddl/01_create_database.sql
```

## Step 3 — Create Staging Tables
```
ddl/02_create_staging_tables.sql
```

## Step 4 — Create Dimension Tables
```
ddl/03_create_dim_tables.sql
```

## Step 5 — Create Fact Tables
```
ddl/04_create_fact_tables.sql
```

## Step 6 — Seed Static Dimensions
```
dml/01_seed_dim_symbol.sql
dml/02_seed_dim_sentiment.sql
dml/03_generate_dim_date.sql     ← calls PROCEDURE, takes ~2 seconds
```

## Step 7 — Add Indexes (after data load in Phase 4)
```
ddl/05_create_indexes.sql
```

## Step 8 — Create Views (after data load in Phase 4)
```
views/01_vw_daily_returns.sql
views/02_vw_volatility_ranking.sql
views/03_vw_market_sentiment_impact.sql
```

## Verification Query
Run after Step 6 to confirm dimensions are populated:
```sql
SELECT 'dim_date'      AS tbl, COUNT(*) AS rows FROM crypto_dw.dim_date
UNION ALL
SELECT 'dim_symbol',           COUNT(*)         FROM crypto_dw.dim_symbol
UNION ALL
SELECT 'dim_sentiment',        COUNT(*)         FROM crypto_dw.dim_sentiment;
```
Expected result:
| tbl           | rows |
|---------------|------|
| dim_date      | 2191 |
| dim_symbol    |    5 |
| dim_sentiment |    5 |
