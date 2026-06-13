-- ============================================================
-- Script  : 02_seed_dim_sentiment.sql
-- Purpose : Insert the 5 Fear & Greed Index classifications
-- Source  : alternative.me API classification definitions
-- Run     : After 03_create_dim_tables.sql
-- ============================================================

USE crypto_dw;

INSERT INTO dim_sentiment (sentiment_id, classification, score_min, score_max, description, signal_color)
VALUES
    (1, 'Extreme Fear',  0,  24,
     'Investors are extremely worried. Historically a potential buying opportunity (contrarian signal).',
     'RED'),

    (2, 'Fear',          25, 44,
     'Market participants are fearful. Selling pressure dominates. Caution advised.',
     'ORANGE'),

    (3, 'Neutral',       45, 55,
     'Market is balanced between fear and greed. No strong directional signal.',
     'YELLOW'),

    (4, 'Greed',         56, 74,
     'Investors are greedy. Market is gaining momentum but overextension risk increases.',
     'LIGHTGREEN'),

    (5, 'Extreme Greed', 75, 100,
     'Market is extremely overheated. High risk of correction. Historically a caution signal.',
     'DARKGREEN');

-- Verify
SELECT sentiment_id, classification, score_min, score_max, signal_color
FROM dim_sentiment
ORDER BY sentiment_id;
