-- ============================================================
-- Script  : 04_create_fact_tables.sql
-- Purpose : Create the fact tables (measurable business events)
-- Layer   : FACT — numeric metrics, FK references to dimensions
-- Pattern : Star Schema facts
-- Run     : After 03_create_dim_tables.sql
-- ============================================================

USE crypto_dw;

-- ------------------------------------------------------------
-- TABLE: fact_price
-- Role  : One row per (symbol, day) — raw price measurements
-- Source: Loaded from stg_ohlcv after cleaning (Talend J06)
-- Grain : One trading day per cryptocurrency symbol
-- FK    : symbol_id → dim_symbol
--         date_id   → dim_date
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_price (
    price_id        INT             NOT NULL AUTO_INCREMENT,
    symbol_id       INT             NOT NULL,
    date_id         INT             NOT NULL,           -- YYYYMMDD format
    open_price      DECIMAL(18, 8)  NOT NULL,
    high_price      DECIMAL(18, 8)  NOT NULL,
    low_price       DECIMAL(18, 8)  NOT NULL,
    close_price     DECIMAL(18, 8)  NOT NULL,
    volume          DECIMAL(24, 8)  NOT NULL,           -- Base asset traded (e.g. BTC quantity)
    quote_volume    DECIMAL(24, 8)  NOT NULL,           -- USDT equivalent traded
    num_trades      INT             NOT NULL,

    PRIMARY KEY (price_id),
    -- Business uniqueness: one candle per symbol per day
    UNIQUE KEY uq_fact_price_symbol_date (symbol_id, date_id),

    CONSTRAINT fk_fact_price_symbol
        FOREIGN KEY (symbol_id) REFERENCES dim_symbol (symbol_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_fact_price_date
        FOREIGN KEY (date_id) REFERENCES dim_date (date_id)
        ON UPDATE CASCADE ON DELETE RESTRICT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Fact: Daily OHLCV price data per cryptocurrency symbol';


-- ------------------------------------------------------------
-- TABLE: fact_volatility
-- Role  : One row per (symbol, day) — computed risk metrics
-- Source: Calculated from fact_price data (Talend J07)
-- Grain : One trading day per cryptocurrency symbol
-- Note  : daily_return_pct requires previous day close (lag logic)
--         volatility_7d and volatility_30d require window calculations
--         Both computed in Talend using sorted sequential processing
-- FK    : symbol_id → dim_symbol
--         date_id   → dim_date
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_volatility (
    vol_id              INT             NOT NULL AUTO_INCREMENT,
    symbol_id           INT             NOT NULL,
    date_id             INT             NOT NULL,           -- YYYYMMDD format
    daily_return_pct    DECIMAL(10, 4)  NULL,               -- (close - prev_close) / prev_close * 100
    daily_range_pct     DECIMAL(10, 4)  NOT NULL,           -- (high - low) / low * 100  — intraday movement
    atr_14              DECIMAL(18, 8)  NULL,               -- 14-day Average True Range (simple: avg of high-low)
    volatility_7d       DECIMAL(10, 4)  NULL,               -- StdDev of last 7 daily returns
    volatility_30d      DECIMAL(10, 4)  NULL,               -- StdDev of last 30 daily returns
    is_bullish          BOOLEAN         NOT NULL,           -- TRUE if close_price > open_price

    PRIMARY KEY (vol_id),
    UNIQUE KEY uq_fact_vol_symbol_date (symbol_id, date_id),

    CONSTRAINT fk_fact_vol_symbol
        FOREIGN KEY (symbol_id) REFERENCES dim_symbol (symbol_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_fact_vol_date
        FOREIGN KEY (date_id) REFERENCES dim_date (date_id)
        ON UPDATE CASCADE ON DELETE RESTRICT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Fact: Computed daily volatility and return metrics per symbol';


-- ------------------------------------------------------------
-- TABLE: fact_market_overview
-- Role  : One row per day — market-wide aggregated metrics
-- Source: Aggregated from stg_ohlcv + stg_fear_greed (Talend J08)
-- Grain : One calendar day (all symbols combined)
-- Note  : btc_dominance_pct = btc_volume_usdt / total_volume_usdt * 100
-- FK    : date_id      → dim_date
--         sentiment_id → dim_sentiment (mapped from Fear & Greed score)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_market_overview (
    overview_id         INT             NOT NULL AUTO_INCREMENT,
    date_id             INT             NOT NULL,           -- YYYYMMDD format
    sentiment_id        TINYINT         NULL,               -- Linked from Fear & Greed classification
    fear_greed_score    TINYINT         NULL,               -- Raw score 0-100
    total_volume_usdt   DECIMAL(30, 8)  NULL,               -- Sum of quote_volume across all 5 symbols
    btc_volume_usdt     DECIMAL(24, 8)  NULL,               -- BTC quote_volume for that day
    btc_dominance_pct   DECIMAL(8, 4)   NULL,               -- BTC share of total tracked volume

    PRIMARY KEY (overview_id),
    UNIQUE KEY uq_fact_overview_date (date_id),

    CONSTRAINT fk_fact_overview_date
        FOREIGN KEY (date_id) REFERENCES dim_date (date_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_fact_overview_sentiment
        FOREIGN KEY (sentiment_id) REFERENCES dim_sentiment (sentiment_id)
        ON UPDATE CASCADE ON DELETE SET NULL

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Fact: Daily market-wide aggregated metrics and sentiment';
