-- ============================================================
-- Analytical Queries — crypto_dw
-- Used by Power BI and for report validation
-- Run after full ETL pipeline completes
-- ============================================================

USE crypto_dw;

-- ──────────────────────────────────────────────────────────────
-- Q1: Classement final des cryptomonnaies (Decision Matrix)
-- Used by: Dashboard 4
-- ──────────────────────────────────────────────────────────────
SELECT
    symbol,
    asset_name,
    asset_category,
    ROUND(avg_daily_return_pct, 4)  AS avg_daily_return_pct,
    ROUND(avg_volatility_30d, 4)    AS risk_volatility_30d,
    ROUND(sharpe_proxy, 4)          AS sharpe_proxy,
    bullish_rate_pct,
    total_days_analyzed,
    risk_rank,
    return_rank
FROM vw_volatility_ranking
ORDER BY sharpe_proxy DESC;


-- ──────────────────────────────────────────────────────────────
-- Q2: Impact Fear & Greed sur Bitcoin (Sentiment Analysis)
-- Used by: Dashboard 3
-- ──────────────────────────────────────────────────────────────
SELECT
    sentiment_class,
    score_min,
    score_max,
    signal_color,
    days_in_class,
    avg_fg_score,
    btc_avg_daily_return_pct,
    btc_avg_volatility_7d,
    btc_bullish_rate_pct
FROM vw_market_sentiment_impact
ORDER BY sentiment_id;


-- ──────────────────────────────────────────────────────────────
-- Q3: Evolution du prix BTC sur 365 jours
-- Used by: Dashboard 1
-- ──────────────────────────────────────────────────────────────
SELECT
    trade_date,
    close_price,
    volume_usdt,
    daily_return_pct,
    volatility_30d,
    candle_direction
FROM vw_daily_returns
WHERE symbol = 'BTCUSDT'
ORDER BY trade_date ASC;


-- ──────────────────────────────────────────────────────────────
-- Q4: Comparaison de volatilité entre les 5 cryptos
-- Used by: Dashboard 2
-- ──────────────────────────────────────────────────────────────
SELECT
    trade_date,
    symbol,
    asset_name,
    daily_return_pct,
    volatility_7d,
    volatility_30d,
    is_bullish
FROM vw_daily_returns
WHERE volatility_30d IS NOT NULL
ORDER BY trade_date ASC, symbol ASC;


-- ──────────────────────────────────────────────────────────────
-- Q5: Top 10 meilleurs et pires jours pour BTC
-- Used by: Dashboard 4
-- ──────────────────────────────────────────────────────────────
(SELECT trade_date, close_price, daily_return_pct, 'Meilleur' AS type_jour
 FROM vw_daily_returns
 WHERE symbol = 'BTCUSDT' AND daily_return_pct IS NOT NULL
 ORDER BY daily_return_pct DESC
 LIMIT 5)
UNION ALL
(SELECT trade_date, close_price, daily_return_pct, 'Pire' AS type_jour
 FROM vw_daily_returns
 WHERE symbol = 'BTCUSDT' AND daily_return_pct IS NOT NULL
 ORDER BY daily_return_pct ASC
 LIMIT 5)
ORDER BY daily_return_pct DESC;


-- ──────────────────────────────────────────────────────────────
-- Q6: Volume total mensuel par crypto
-- Used by: Dashboard 1
-- ──────────────────────────────────────────────────────────────
SELECT
    year,
    month,
    month_name,
    symbol,
    asset_name,
    ROUND(SUM(volume_usdt) / 1e9, 4) AS volume_milliards_usdt,
    SUM(num_trades)                   AS total_trades,
    COUNT(*)                          AS jours_trading
FROM vw_daily_returns
GROUP BY year, month, month_name, symbol, asset_name
ORDER BY year ASC, month ASC, symbol ASC;


-- ──────────────────────────────────────────────────────────────
-- Q7: Corrélation volume / rendement (scatter data)
-- Used by: Dashboard 2
-- ──────────────────────────────────────────────────────────────
SELECT
    symbol,
    asset_name,
    trade_date,
    daily_return_pct,
    LOG10(volume_usdt + 1) AS log_volume,
    candle_direction
FROM vw_daily_returns
WHERE daily_return_pct IS NOT NULL
  AND volume_usdt > 0
ORDER BY symbol, trade_date;


-- ──────────────────────────────────────────────────────────────
-- Q8: Validation counts (data quality check)
-- ──────────────────────────────────────────────────────────────
SELECT 'stg_ohlcv'            AS table_name, COUNT(*) AS rows FROM stg_ohlcv
UNION ALL
SELECT 'stg_fear_greed',                     COUNT(*) FROM stg_fear_greed
UNION ALL
SELECT 'stg_ticker_24h',                     COUNT(*) FROM stg_ticker_24h
UNION ALL
SELECT 'dim_date',                           COUNT(*) FROM dim_date
UNION ALL
SELECT 'dim_symbol',                         COUNT(*) FROM dim_symbol
UNION ALL
SELECT 'dim_sentiment',                      COUNT(*) FROM dim_sentiment
UNION ALL
SELECT 'fact_price',                         COUNT(*) FROM fact_price
UNION ALL
SELECT 'fact_volatility',                    COUNT(*) FROM fact_volatility
UNION ALL
SELECT 'fact_market_overview',               COUNT(*) FROM fact_market_overview;
