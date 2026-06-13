# Crypto Decision BI — End-to-End Business Intelligence Pipeline

> Turning raw Binance market data into executive dashboards: a complete ETL → data warehouse → Power BI pipeline.

---

## Business Problem

Raw market data is useless to decision-makers — it's high-volume, unstructured, and unqueryable. Businesses need it cleaned, modeled into a warehouse, and surfaced as dashboards that answer real questions.

## Solution

A full BI pipeline that **extracts** cryptocurrency market data, **transforms and loads** it into a MySQL star-schema data warehouse via Talend, and **visualizes** it through Power BI dashboards and KPIs — demonstrating end-to-end data-engineering and analytics capability.

## What This Demonstrates

Complete ownership of the BI lifecycle: **ETL (Talend) · dimensional data modeling (star schema) · SQL warehousing (MySQL) · dashboarding (Power BI).** This is exactly the pipeline a business needs to make data-driven decisions.

## Screenshots Checklist

- [ ] Power BI dashboard(s) with KPIs
- [ ] Star-schema / data-model diagram
- [ ] Talend job canvas (an ETL flow)
- [ ] Sample warehouse query result

## Demo Checklist

- [ ] Publish a Power BI dashboard to web (or export high-res images)
- [ ] Add the schema diagram to the README
- [ ] 60-sec narrated walkthrough: raw data → warehouse → dashboard

---

## Stack Technique

| Couche | Outil | Rôle |
|---|---|---|
| ETL | Talend Open Studio 8.x | Extraction, Transformation, Chargement |
| Base de données | MySQL 8.x | Entrepôt de données (Data Warehouse) |
| Analyse & Reporting | Power BI Desktop | Dashboards, KPIs, Visualisations |

> **Academic context:** Built for OFPPT — CMC Nouaceur (Filière IA, Module M105 — ETL, 2025/2026).

---

## Stack Technique

| Couche | Outil | Rôle |
|---|---|---|
| ETL | Talend Open Studio 8.x | Extraction, Transformation, Chargement |
| Base de données | MySQL 8.x | Entrepôt de données (Data Warehouse) |
| Analyse & Reporting | Power BI Desktop | Dashboards, KPIs, Visualisations |
| Documentation | Microsoft Word / LibreOffice | Rapport académique |

---

## Structure du Projet

```
crypto-decision-bi/
├── 00_docs/          → Documentation et architecture
├── 01_data/          → Données (raw → staging → processed)
├── 02_database/      → Scripts SQL (DDL, DML, vues, index)
├── 03_etl/           → Jobs Talend et configuration
├── 04_analysis/      → Fichiers Power BI et KPIs
├── 05_reports/       → Rapport académique (brouillons + final)
├── 06_presentation/  → Slides de soutenance
├── 07_screenshots/   → Captures d'écran pour le rapport
└── 08_deliverables/  → Livrables finaux compressés
```

---

## Phases du Projet

| Phase | Description | Durée |
|---|---|---|
| Phase 1 | Architecture & Planification | Jour 1 |
| Phase 2 | Modélisation BDD & SQL | Jours 2-3 |
| Phase 3 | Extraction & Staging (Talend) | Jours 4-6 |
| Phase 4 | Transformation & Chargement | Jours 7-9 |
| Phase 5 | Analyse & Dashboards Power BI | Jours 10-12 |
| Phase 6 | Rapport & Soutenance | Jours 13-15 |
