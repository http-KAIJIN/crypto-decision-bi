-- ============================================================
-- Script  : 01_vw_daily_returns.sql
-- Purpose : Human-readable daily price and return data
-- Used by : Power BI (Dashboard 1 & 2), analytical queries
-- Requires: fact_price, fact_volatility, dim_symbol, dim_date
--           — run AFTER Phase 4 (data loaded)
-- ============================================================

USE crypto_dw;

CREATE OR REPLACE VIEW vw_daily_returns AS
SELECT
    dd.full_date                            AS trade_date,
    dd.year,
    dd.month_name,
    dd.quarter,
    dd.day_name,
    dd.is_weekend,
    ds.symbol,
    ds.base_asset,
    ds.asset_name,
    ds.asset_category,
    fp.open_price,
    fp.high_price,
    fp.low_price,
    fp.close_price,
    fp.volume,
    fp.quote_volume                         AS volume_usdt,
    fp.num_trades,
    fv.daily_return_pct,
    fv.daily_range_pct,
    fv.volatility_7d,
    fv.volatility_30d,
    fv.atr_14,
    fv.is_bullish,
    CASE WHEN fv.is_bullish THEN 'Bullish' ELSE 'Bearish' END AS candle_direction
FROM
    fact_price      fp
    INNER JOIN dim_symbol       ds ON fp.symbol_id = ds.symbol_id
    INNER JOIN dim_date         dd ON fp.date_id   = dd.date_id
    LEFT  JOIN fact_volatility  fv ON fp.symbol_id = fv.symbol_id
                                   AND fp.date_id  = fv.date_id
ORDER BY
    dd.full_date DESC,
    ds.symbol    ASC;
