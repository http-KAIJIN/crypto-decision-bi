-- ============================================================
-- Script  : 03_vw_market_sentiment_impact.sql
-- Purpose : Correlation between Fear & Greed sentiment and BTC returns
-- Used by : Power BI Dashboard 3 (Market Sentiment)
--           Decision recommendations (Dashboard 4)
-- ============================================================

USE crypto_dw;

CREATE OR REPLACE VIEW vw_market_sentiment_impact AS
SELECT
    dsen.classification                             AS sentiment_class,
    dsen.score_min,
    dsen.score_max,
    dsen.signal_color,
    dsen.description,

    -- Observation count
    COUNT(fmo.overview_id)                          AS days_in_class,

    -- Average Fear & Greed score within the class
    ROUND(AVG(fmo.fear_greed_score), 1)             AS avg_fg_score,

    -- BTC return metrics when this sentiment was active
    ROUND(AVG(fv.daily_return_pct), 4)              AS btc_avg_daily_return_pct,
    ROUND(MAX(fv.daily_return_pct), 4)              AS btc_max_daily_return_pct,
    ROUND(MIN(fv.daily_return_pct), 4)              AS btc_min_daily_return_pct,

    -- BTC volatility when this sentiment was active
    ROUND(AVG(fv.volatility_7d), 4)                 AS btc_avg_volatility_7d,

    -- BTC market dominance during this sentiment
    ROUND(AVG(fmo.btc_dominance_pct), 2)            AS avg_btc_dominance_pct,

    -- Bullish rate during this sentiment
    ROUND(
        SUM(CASE WHEN fv.is_bullish THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(fv.vol_id), 0)
    , 2)                                            AS btc_bullish_rate_pct

FROM
    fact_market_overview    fmo
    INNER JOIN dim_sentiment    dsen ON fmo.sentiment_id = dsen.sentiment_id
    INNER JOIN dim_date         dd   ON fmo.date_id      = dd.date_id
    -- Join BTC specifically (symbol_id=1)
    LEFT JOIN fact_volatility   fv   ON fmo.date_id      = fv.date_id
                                     AND fv.symbol_id    = 1
WHERE
    fmo.sentiment_id IS NOT NULL
GROUP BY
    dsen.sentiment_id,
    dsen.classification,
    dsen.score_min,
    dsen.score_max,
    dsen.signal_color,
    dsen.description
ORDER BY
    dsen.sentiment_id ASC;
