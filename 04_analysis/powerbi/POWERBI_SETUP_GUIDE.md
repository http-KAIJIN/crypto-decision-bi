# Power BI Setup Guide — crypto-decision-bi

## Step 1: Connect to MySQL

1. Open Power BI Desktop
2. Home → Get Data → MySQL Database
3. If prompt for MySQL connector: click "Download" and install `MySQL Connector/NET`
4. Enter connection details:
   - Server:   `localhost`
   - Database: `crypto_dw`
5. Advanced options → add to SQL Statement:
   ```
   SELECT 1
   ```
6. Credentials: Database → Username: `crypto_user` / Password: `CryptoDB2025!`
7. Click Connect

**Alternative (if MySQL connector unavailable): Import from CSV**
- Home → Get Data → Text/CSV
- Import each file from: `04_analysis/powerbi/datasets/`
- Files: dataset_daily_returns.csv, dataset_volatility_ranking.csv, etc.

---

## Step 2: Import Views (recommended)

In Power BI Navigator, select these views/tables:
- `vw_daily_returns`        → Dashboard 1 & 2
- `vw_volatility_ranking`   → Dashboard 2 & 4
- `vw_market_sentiment_impact` → Dashboard 3 & 4
- `fact_market_overview`    → Dashboard 3

Click "Load" (not Transform — data is already clean).

---

## Step 3: Create Relationships (if importing tables separately)

In Model view, create these relationships:
- `fact_price[date_id]`      → `dim_date[date_id]`
- `fact_price[symbol_id]`    → `dim_symbol[symbol_id]`
- `fact_volatility[date_id]` → `dim_date[date_id]`
- `fact_volatility[symbol_id]` → `dim_symbol[symbol_id]`
- `fact_market_overview[date_id]` → `dim_date[date_id]`
- `fact_market_overview[sentiment_id]` → `dim_sentiment[sentiment_id]`

---

## Step 4: Build the 4 Dashboards

### Dashboard 1 — Vue Prix & Tendances
| Visual | Fields | Filter |
|--------|--------|--------|
| Line chart | X: trade_date, Y: close_price, Legend: symbol | None |
| Clustered bar | X: month_name, Y: volume_usdt, Legend: symbol | - |
| KPI Card | Value: last close_price for BTCUSDT | symbol=BTCUSDT |
| KPI Card | Value: avg daily_return_pct (30d) | - |
| Slicer | symbol | - |
| Slicer | Date range | - |

### Dashboard 2 — Analyse de Volatilité
| Visual | Fields | Filter |
|--------|--------|--------|
| Bar chart (sorted) | Y: symbol, X: avg_volatility_30d | vw_volatility_ranking |
| Scatter plot | X: avg_volatility_30d, Y: avg_daily_return_pct, Size: sharpe_proxy | - |
| Matrix/Table | symbol, sharpe_proxy, bullish_rate_pct, risk_rank | - |
| Line (dual axis) | X: trade_date, Y1: volatility_30d, Y2: close_price | BTCUSDT |

### Dashboard 3 — Sentiment de Marché
| Visual | Fields | Filter |
|--------|--------|--------|
| Line + line (dual) | X: trade_date, Y1: fear_greed_score, Y2: BTC close_price | - |
| Pie chart | Legend: sentiment_class, Value: days_in_class | - |
| Bar chart | Y: sentiment_class, X: btc_avg_daily_return_pct | - |
| Gauge | Value: latest fear_greed_score | today |

### Dashboard 4 — Matrice de Décision
| Visual | Fields | Filter |
|--------|--------|--------|
| Table (ranked) | asset_name, sharpe_proxy, avg_daily_return_pct, risk_rank, return_rank | sorted by sharpe_proxy |
| Bar chart | X: type_jour, Y: daily_return_pct (top5 best/worst) | BTCUSDT |
| Card | Value: best sharpe_proxy coin name | - |
| Text box | Strategic recommendations (written manually) | - |

---

## Step 5: Apply Crypto Theme Colors

Use file: `04_analysis/powerbi/themes/crypto_theme.json`

In Power BI: View → Themes → Browse for themes → select crypto_theme.json

| Asset | Color |
|-------|-------|
| BTC | `#F7931A` (Bitcoin orange) |
| ETH | `#627EEA` (Ethereum purple) |
| BNB | `#F3BA2F` (BNB yellow) |
| SOL | `#9945FF` (Solana purple) |
| XRP | `#346AA9` (XRP blue) |
| Bearish | `#FF4444` |
| Bullish | `#00C851` |

---

## Step 6: Export for Report

1. File → Export → Export to PDF → save to `05_reports/drafts/`
2. Screenshot each dashboard: `07_screenshots/powerbi_dashboards/`
   - `dashboard1_prix_tendances.png`
   - `dashboard2_volatilite.png`
   - `dashboard3_sentiment.png`
   - `dashboard4_decision.png`
