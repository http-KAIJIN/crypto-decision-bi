-- ============================================================
-- Script  : 02_vw_volatility_ranking.sql
-- Purpose : Rank cryptocurrencies by risk and return metrics
-- Used by : Power BI Dashboard 2 (Volatility Analysis)
--           Decision matrix (Dashboard 4)
-- ============================================================

USE crypto_dw;

CREATE OR REPLACE VIEW vw_volatility_ranking AS
SELECT
    ds.symbol,
    ds.asset_name,
    ds.asset_category,

    -- Return metrics
    ROUND(AVG(fv.daily_return_pct), 4)              AS avg_daily_return_pct,
    ROUND(MAX(fv.daily_return_pct), 4)              AS max_daily_return_pct,
    ROUND(MIN(fv.daily_return_pct), 4)              AS min_daily_return_pct,

    -- Risk metrics
    ROUND(AVG(fv.volatility_30d), 4)                AS avg_volatility_30d,
    ROUND(AVG(fv.daily_range_pct), 4)               AS avg_daily_range_pct,
    ROUND(AVG(fv.atr_14), 8)                        AS avg_atr_14,

    -- Sharpe proxy: return / risk (higher = better risk-adjusted return)
    ROUND(
        CASE
            WHEN AVG(fv.volatility_30d) = 0 OR AVG(fv.volatility_30d) IS NULL THEN NULL
            ELSE AVG(fv.daily_return_pct) / AVG(fv.volatility_30d)
        END
    , 4)                                            AS sharpe_proxy,

    -- Bullish vs Bearish day count
    SUM(CASE WHEN fv.is_bullish THEN 1 ELSE 0 END)  AS bullish_days,
    SUM(CASE WHEN fv.is_bullish THEN 0 ELSE 1 END)  AS bearish_days,
    COUNT(fv.vol_id)                                AS total_days_analyzed,
    ROUND(
        SUM(CASE WHEN fv.is_bullish THEN 1 ELSE 0 END) * 100.0 / COUNT(fv.vol_id)
    , 2)                                            AS bullish_rate_pct,

    -- Ranking (1 = lowest risk)
    RANK() OVER (ORDER BY AVG(fv.volatility_30d) ASC)  AS risk_rank,
    -- Ranking (1 = best return)
    RANK() OVER (ORDER BY AVG(fv.daily_return_pct) DESC) AS return_rank

FROM
    fact_volatility fv
    INNER JOIN dim_symbol ds ON fv.symbol_id = ds.symbol_id
WHERE
    fv.daily_return_pct IS NOT NULL
    AND fv.volatility_30d IS NOT NULL
GROUP BY
    ds.symbol_id, ds.symbol, ds.asset_name, ds.asset_category
ORDER BY
    avg_volatility_30d ASC;
