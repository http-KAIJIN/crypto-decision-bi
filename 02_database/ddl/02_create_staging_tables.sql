-- ============================================================
-- Script  : 02_create_staging_tables.sql
-- Purpose : Create the staging layer (raw ingested data)
-- Layer   : STG — no business rules, no FK constraints
-- Note    : Talend loads data here first before transformation
-- Run     : After 01_create_database.sql
-- ============================================================

USE crypto_dw;

-- ------------------------------------------------------------
-- TABLE: stg_ohlcv
-- Source : Binance REST API — /api/v3/klines
-- Content: One row per symbol per day (Open/High/Low/Close/Volume)
-- Note   : open_time stored as Unix ms (Binance format) AND as DATETIME
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS stg_ohlcv (
    id              INT             NOT NULL AUTO_INCREMENT,
    symbol          VARCHAR(20)     NOT NULL,           -- e.g. BTCUSDT
    open_time_ms    BIGINT          NOT NULL,           -- Unix timestamp in milliseconds (Binance native)
    open_time_dt    DATETIME        NOT NULL,           -- Converted to human-readable datetime
    open_price      DECIMAL(18, 8)  NOT NULL,
    high_price      DECIMAL(18, 8)  NOT NULL,
    low_price       DECIMAL(18, 8)  NOT NULL,
    close_price     DECIMAL(18, 8)  NOT NULL,
    volume          DECIMAL(24, 8)  NOT NULL,           -- Base asset volume (e.g. BTC)
    close_time_ms   BIGINT          NOT NULL,           -- End of candle (Unix ms)
    quote_volume    DECIMAL(24, 8)  NOT NULL,           -- Quote asset volume (e.g. USDT)
    num_trades      INT             NOT NULL,           -- Number of trades in period
    loaded_at       TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    -- Prevent duplicate loads for same symbol+day
    UNIQUE KEY uq_stg_ohlcv_symbol_time (symbol, open_time_ms)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Staging: Raw daily candlestick data from Binance klines API';


-- ------------------------------------------------------------
-- TABLE: stg_fear_greed
-- Source : alternative.me Fear & Greed Index API
-- Content: One row per day — market sentiment score (0-100)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS stg_fear_greed (
    id                  INT             NOT NULL AUTO_INCREMENT,
    fg_date             DATE            NOT NULL,
    fg_value            TINYINT         NOT NULL,       -- Score from 0 (Extreme Fear) to 100 (Extreme Greed)
    fg_classification   VARCHAR(50)     NOT NULL,       -- "Extreme Fear", "Fear", "Neutral", "Greed", "Extreme Greed"
    loaded_at           TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_stg_fg_date (fg_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Staging: Raw Fear & Greed Index data from alternative.me';


-- ------------------------------------------------------------
-- TABLE: stg_ticker_24h
-- Source : Binance REST API — /api/v3/ticker/24hr
-- Content: One row per symbol snapshot (current market stats)
-- Note   : Snapshot taken at extraction time, not end-of-day
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS stg_ticker_24h (
    id                  INT             NOT NULL AUTO_INCREMENT,
    symbol              VARCHAR(20)     NOT NULL,
    price_change        DECIMAL(18, 8)  NOT NULL,       -- Absolute price change over 24h
    price_change_pct    DECIMAL(10, 4)  NOT NULL,       -- Percentage price change over 24h
    weighted_avg_price  DECIMAL(18, 8)  NOT NULL,       -- Volume-weighted average price
    last_price          DECIMAL(18, 8)  NOT NULL,       -- Current price at snapshot time
    volume              DECIMAL(24, 8)  NOT NULL,       -- Base asset volume (24h)
    quote_volume        DECIMAL(24, 8)  NOT NULL,       -- Quote asset volume in USDT (24h)
    open_price          DECIMAL(18, 8)  NOT NULL,
    high_price          DECIMAL(18, 8)  NOT NULL,
    low_price           DECIMAL(18, 8)  NOT NULL,
    num_trades          INT             NOT NULL,
    snapshot_dt         DATETIME        NOT NULL,       -- When the snapshot was taken
    loaded_at           TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_stg_ticker_symbol_snapshot (symbol, snapshot_dt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Staging: Raw 24h ticker statistics from Binance ticker API';
