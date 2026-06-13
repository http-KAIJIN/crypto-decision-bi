-- ============================================================
-- Script  : 01_seed_dim_symbol.sql
-- Purpose : Insert the 5 cryptocurrency symbols tracked in project
-- Run     : After 03_create_dim_tables.sql
-- Note    : These are static reference data — will not change
--           during the project lifecycle
-- ============================================================

USE crypto_dw;

INSERT INTO dim_symbol (symbol, base_asset, quote_asset, asset_name, asset_category, is_active)
VALUES
    -- symbol_id=1
    ('BTCUSDT',  'BTC', 'USDT', 'Bitcoin',  'Layer 1',       TRUE),
    -- symbol_id=2
    ('ETHUSDT',  'ETH', 'USDT', 'Ethereum', 'Smart Contract',TRUE),
    -- symbol_id=3
    ('BNBUSDT',  'BNB', 'USDT', 'BNB',      'Exchange Token',TRUE),
    -- symbol_id=4
    ('SOLUSDT',  'SOL', 'USDT', 'Solana',   'Layer 1',       TRUE),
    -- symbol_id=5
    ('XRPUSDT',  'XRP', 'USDT', 'XRP',      'Payments',      TRUE);

-- Verify
SELECT symbol_id, symbol, base_asset, asset_name, asset_category
FROM dim_symbol
ORDER BY symbol_id;
