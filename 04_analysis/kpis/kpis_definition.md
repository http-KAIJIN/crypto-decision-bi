# KPI Definitions — Analyse Décisionnelle du Marché des Cryptomonnaies

## KPI 1 — Rendement Journalier Moyen (Average Daily Return)
- **Formule**: (Close_Price - Prev_Close) / Prev_Close × 100
- **Source**: fact_volatility.daily_return_pct
- **Interprétation**: Mesure la performance moyenne quotidienne d'un actif
- **Décision**: Classement des coins par performance — sélectionner les plus rentables

## KPI 2 — Volatilité sur 30 jours (30-Day Volatility)
- **Formule**: Écart-type des rendements journaliers sur 30 jours glissants
- **Source**: fact_volatility.volatility_30d
- **Interprétation**: Mesure du risque — plus la valeur est élevée, plus l'actif est risqué
- **Décision**: Identifier les actifs à faible risque pour un portefeuille défensif

## KPI 3 — Ratio Sharpe Proxy (Risk-Adjusted Return)
- **Formule**: avg(daily_return_pct) / avg(volatility_30d)
- **Source**: vw_volatility_ranking.sharpe_proxy
- **Interprétation**: Rendement par unité de risque — plus élevé = meilleure efficacité
- **Décision**: Meilleure métrique pour comparer les actifs sur base risque/rendement

## KPI 4 — Taux de Jours Haussiers (Bullish Rate)
- **Formule**: COUNT(close > open) / COUNT(*) × 100
- **Source**: vw_volatility_ranking.bullish_rate_pct
- **Interprétation**: Pourcentage de jours où le prix a clôturé en hausse
- **Décision**: Signal de tendance à moyen terme — >55% = tendance haussière

## KPI 5 — ATR 14 jours (Average True Range)
- **Formule**: Moyenne de (High - Low) sur 14 jours
- **Source**: fact_volatility.atr_14
- **Interprétation**: Amplitude de mouvement intraday — proxy du risque quotidien
- **Décision**: Aide à définir les niveaux de stop-loss dans une stratégie de trading

## KPI 6 — Dominance BTC en Volume (BTC Volume Dominance)
- **Formule**: BTC_quote_volume / Total_quote_volume × 100
- **Source**: fact_market_overview.btc_dominance_pct
- **Interprétation**: Part de marché de Bitcoin dans le volume total des 5 actifs suivis
- **Décision**: Dominance élevée = marché risk-off → favoriser BTC. Faible = altcoins en hausse

## KPI 7 — Impact du Sentiment Fear & Greed sur BTC
- **Formule**: avg(daily_return_pct) GROUP BY sentiment_classification
- **Source**: vw_market_sentiment_impact.btc_avg_daily_return_pct
- **Interprétation**: Rendement moyen de BTC selon l'état du marché (Fear → Greed)
- **Décision**: Signal contrarian — "Extreme Fear" historiquement favorable à l'achat

## KPI 8 — Volume Pondéré Quotidien (Daily Quote Volume)
- **Formule**: SUM(quote_volume) per symbol per day
- **Source**: fact_price.quote_volume
- **Interprétation**: Volume d'échanges en USDT — indicateur de liquidité et d'intérêt
- **Décision**: Augmentation du volume = confirmation de tendance; baisse = méfiance
