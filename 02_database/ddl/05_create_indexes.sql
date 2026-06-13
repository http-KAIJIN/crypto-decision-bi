-- ============================================================
-- Script  : 05_create_indexes.sql
-- Purpose : Add performance indexes on fact and staging tables
-- Run     : After 04_create_fact_tables.sql
--           AND after all data has been loaded (Phase 4)
-- Note    : UNIQUE KEYs on fact tables already act as indexes.
--           These are additional indexes for query performance.
-- ============================================================

USE crypto_dw;

-- ------------------------------------------------------------
-- Indexes on fact_price
-- ------------------------------------------------------------

-- Query: Filter by date range → used by Power BI time-series charts
CREATE INDEX idx_fact_price_date_id
    ON fact_price (date_id);

-- Query: Filter by symbol → used when analyzing a single coin
CREATE INDEX idx_fact_price_symbol_id
    ON fact_price (symbol_id);

-- Query: Sort/filter by close price → used in ranking queries
CREATE INDEX idx_fact_price_close
    ON fact_price (close_price);


-- ------------------------------------------------------------
-- Indexes on fact_volatility
-- ------------------------------------------------------------

-- Query: Rank coins by volatility for a date range
CREATE INDEX idx_fact_vol_date_id
    ON fact_volatility (date_id);

-- Query: Get all volatility records for one coin
CREATE INDEX idx_fact_vol_symbol_id
    ON fact_volatility (symbol_id);

-- Query: Filter bullish days
CREATE INDEX idx_fact_vol_is_bullish
    ON fact_volatility (is_bullish);


-- ------------------------------------------------------------
-- Indexes on fact_market_overview
-- ------------------------------------------------------------

-- Query: Join with dim_sentiment for sentiment analysis
CREATE INDEX idx_fact_overview_sentiment_id
    ON fact_market_overview (sentiment_id);

-- Query: Filter by fear/greed score range
CREATE INDEX idx_fact_overview_fg_score
    ON fact_market_overview (fear_greed_score);


-- ------------------------------------------------------------
-- Indexes on staging tables (for ETL performance)
-- ------------------------------------------------------------

-- Talend lookup: find existing staging rows during reload
CREATE INDEX idx_stg_ohlcv_symbol
    ON stg_ohlcv (symbol);

CREATE INDEX idx_stg_ohlcv_open_time_dt
    ON stg_ohlcv (open_time_dt);

CREATE INDEX idx_stg_fg_date
    ON stg_fear_greed (fg_date);

CREATE INDEX idx_stg_ticker_symbol
    ON stg_ticker_24h (symbol);
