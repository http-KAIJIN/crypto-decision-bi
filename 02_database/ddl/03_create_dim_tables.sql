-- ============================================================
-- Script  : 03_create_dim_tables.sql
-- Purpose : Create the dimension tables (Data Warehouse layer)
-- Layer   : DIM — descriptive, slowly changing, reference data
-- Pattern : Star Schema dimensions
-- Run     : After 02_create_staging_tables.sql
-- ============================================================

USE crypto_dw;

-- ------------------------------------------------------------
-- TABLE: dim_date
-- Role  : Date dimension — central calendar reference
-- Key   : date_id uses YYYYMMDD format (e.g. 20240115 = Jan 15 2024)
--         This is a Natural Key — human-readable, no AUTO_INCREMENT
-- Data  : Pre-generated from 2022-01-01 to 2027-12-31
--         via stored procedure in dml/03_generate_dim_date.sql
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_date (
    date_id         INT             NOT NULL,           -- YYYYMMDD natural key (e.g. 20240115)
    full_date       DATE            NOT NULL,
    year            SMALLINT        NOT NULL,
    quarter         TINYINT         NOT NULL,           -- 1 to 4
    month           TINYINT         NOT NULL,           -- 1 to 12
    month_name      VARCHAR(15)     NOT NULL,           -- 'January', 'February', ...
    week_of_year    TINYINT         NOT NULL,           -- ISO week number (1-53)
    day_of_month    TINYINT         NOT NULL,           -- 1 to 31
    day_of_week     TINYINT         NOT NULL,           -- 1=Monday ... 7=Sunday (ISO)
    day_name        VARCHAR(15)     NOT NULL,           -- 'Monday', 'Tuesday', ...
    is_weekend      BOOLEAN         NOT NULL DEFAULT FALSE,

    PRIMARY KEY (date_id),
    UNIQUE KEY uq_dim_date_full_date (full_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Dimension: Calendar dates from 2022-01-01 to 2027-12-31';


-- ------------------------------------------------------------
-- TABLE: dim_symbol
-- Role  : Cryptocurrency trading pair reference
-- Data  : 5 pairs — BTCUSDT, ETHUSDT, BNBUSDT, SOLUSDT, XRPUSDT
--         Seeded in dml/01_seed_dim_symbol.sql
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_symbol (
    symbol_id       INT             NOT NULL AUTO_INCREMENT,
    symbol          VARCHAR(20)     NOT NULL,           -- Trading pair (e.g. BTCUSDT)
    base_asset      VARCHAR(10)     NOT NULL,           -- Crypto being traded (e.g. BTC)
    quote_asset     VARCHAR(10)     NOT NULL,           -- Currency of price (e.g. USDT)
    asset_name      VARCHAR(50)     NOT NULL,           -- Full name (e.g. Bitcoin)
    asset_category  VARCHAR(30)     NOT NULL,           -- Layer1, Exchange Token, Payments, Smart Contract
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,

    PRIMARY KEY (symbol_id),
    UNIQUE KEY uq_dim_symbol_symbol (symbol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Dimension: Cryptocurrency trading pairs tracked in this project';


-- ------------------------------------------------------------
-- TABLE: dim_sentiment
-- Role  : Fear & Greed classification reference
-- Data  : 5 fixed categories (Extreme Fear → Extreme Greed)
--         Seeded in dml/02_seed_dim_sentiment.sql
-- Note  : sentiment_id is a manual key (1-5), not auto-increment
--         Maps directly to the classification returned by alternative.me API
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_sentiment (
    sentiment_id    TINYINT         NOT NULL,           -- 1=Extreme Fear, 2=Fear, 3=Neutral, 4=Greed, 5=Extreme Greed
    classification  VARCHAR(30)     NOT NULL,
    score_min       TINYINT         NOT NULL,           -- Lower bound of score range
    score_max       TINYINT         NOT NULL,           -- Upper bound of score range
    description     VARCHAR(200)    NOT NULL,           -- Business interpretation
    signal_color    VARCHAR(15)     NOT NULL,           -- For visualization: RED, ORANGE, YELLOW, GREEN, DARKGREEN

    PRIMARY KEY (sentiment_id),
    UNIQUE KEY uq_dim_sentiment_class (classification)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Dimension: Market sentiment classifications (Fear and Greed Index)';
