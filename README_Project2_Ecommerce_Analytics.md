# E-Commerce Executive Analytics Platform

## 1. Dataset

**Source:** Global Superstore (Orders sheet) — a widely-used public retail dataset, originally distributed as a Tableau/Power BI training dataset and mirrored on GitHub.
- Mirror used: https://github.com/akuchotrani/TableauGettingStarted (`Global Superstore Orders 2016.xlsx`)
- File used here: `superstore_raw.csv` (51,290 order lines, 24 columns)

Scope: **25,728 orders, 17,415 unique customers, 165 countries, 2012–2015.** This is a real order-level transactional dataset (not aggregated) with full customer, product, geography, shipping, and profitability detail — the right shape for an "executive analytics platform."

## 2. Tools & Tech Stack

| Layer | Tool | What it did |
|---|---|---|
| Data cleaning & feature engineering | **Python** (pandas, numpy) | Parsed dates, engineered KPI fields |
| Business-question analysis | **SQL** (SQLite) | 10 analyst queries covering sales, profit, customers, discounting, shipping |
| KPI visuals | **Python** (matplotlib) | Trend and margin-driver charts |
| Executive dashboard | **HTML/Chart.js** (Power BI–equivalent) | Interactive KPI dashboard with drill dimensions |

> Same note as Project 1: I can't output a native `.pbix` file here, so the dashboard is built as an HTML/Chart.js equivalent using identical KPIs and visual grammar. `superstore_clean.csv` drops directly into Power BI Desktop if you want to rebuild it there — see Section 5.

## 3. Methodology (step by step)

1. **Ingest** — loaded Orders sheet from the source workbook (51,290 rows × 24 cols).
2. **Clean** —
   - Dropped `Postal Code` (null for ~80% of rows because it's a US-only field in a 165-country dataset — not missing data, just a US-specific attribute not usable globally).
   - Checked for duplicate rows (0 found).
3. **Feature engineering** —
   - `Order Year`, `Order Month`, `Order Quarter` — for trend analysis
   - `Shipping Days` = Ship Date − Order Date — delivery performance
   - `Profit Margin %` = Profit / Sales × 100 — per-line profitability
   - `Is Loss` flag — marks any line item with negative profit
4. **SQL analysis** — loaded into SQLite (`superstore.db`), ran 10 business-question queries (full file: `ecommerce_analysis.sql`).
5. **KPI dashboard** — aggregated results into an interactive executive dashboard.
6. **Recommendations** — translated findings into pricing/ops actions (below).

## 4. Business Questions Answered

1. **What are our headline KPIs?** → $12.64M total sales, $1.47M profit, **11.6% margin**, 25,728 orders, $491 average order value.
2. **How is the business trending?** → Sales nearly doubled from 2012 ($2.26M) to 2015 ($4.30M), and margin held steady (~11–12%) — healthy, scalable growth, not growth bought with shrinking margins.
3. **Which products drive sales vs. actually drive profit?** → They're not the same. **Tables** (Furniture) generate $757K in sales but lose **-$64K** (-8.5% margin) — the single worst-performing sub-category in the business.
4. **Which regions are profitable vs. losing money?** → Central Asia (-37.7% margin), Western Africa (-29.0%), and Western Asia (-17.0%) are all net-negative. Canada is the most efficient market at 26.6% margin.
5. **Does discounting kill profit?** → Yes, dramatically. Full-price items: **25.3% margin**. Items discounted 40%+: **-74.1% margin**. This is the single strongest lever in the entire dataset.
6. **Who are our top customers?** → Top 10 by profit are led by Tamara Chand ($8,745 profit from just 2 orders) — a clear VIP-tier signal for account management.
7. **Which customer segment is most valuable?** → Consumer segment leads on total profit ($749K), but average order value and orders-per-customer are nearly identical across Consumer/Corporate/Home Office — the difference is volume of customers, not behavior.
8. **Does faster shipping hurt margin?** → No — margin is nearly flat across Same Day (11.4%), Standard (11.75%), First Class (11.37%). Shipping cost is being absorbed evenly and isn't a profitability lever worth touching.
9. **How much of the business is actually unprofitable?** → **24.5% of all line items lose money**, totaling a **-$921K profit drag** — even though total business profit is positive, a quarter of transactions are actively destroying value.
10. **What specific products are worst offenders?** → Led by the Cubify CubeX 3D Printer (-$9,240 total loss, sold at a 70% average discount) and several Technology phones sold at 34–54% average discounts.

## 5. Dashboard (delivered)

`ecommerce_dashboard.html` — open directly in a browser. Contains:
- 5 KPI cards (sales, profit, AOV, loss-making %, worst discount-tier margin)
- Sales & Profit trend (2012–2015, dual-axis)
- Discount level vs. profit margin (the headline chart)
- Customer segment profit, shipping mode margin, loss-vs-profitable donut
- Worst-margin sub-categories and loss-making regions tables

**To rebuild in Power BI Desktop:** import `superstore_clean.csv` → build measures:
- `Profit Margin % = DIVIDE(SUM(Profit), SUM(Sales))`
- `Loss Flag % = DIVIDE(CALCULATE(COUNTROWS(orders), orders[Is Loss]=TRUE), COUNTROWS(orders))`
Slice by `Order Year`, `Discount` (banded), `Category`/`Sub-Category`, `Region`/`Market`, `Segment`, `Ship Mode`.

## 6. Recommendations (interview-ready talking points)

1. **Cap discounts at 20%** — margin turns negative above that threshold. A hard discount ceiling or manager-approval gate above 20% would protect roughly $815K in currently-lost profit (21-40% and 40%+ bands combined).
2. **Re-price or discontinue Tables** — it's the only sub-category that's unprofitable even before discounting; the cost structure itself is broken, not just the pricing.
3. **Review Central/Western Asia and Western Africa operations** — these markets lose money on every dollar of sales; worth investigating whether it's shipping cost, local pricing, or product mix.
4. **Don't touch shipping mode as a cost lever** — data shows it's not moving the needle on margin, so operational focus should go elsewhere.
5. **Build a VIP program around top-profit customers** — a small number of customers (like the top 10 identified) generate outsized profit from very few orders; targeted retention here has high ROI.

## Files delivered
- `superstore_raw.csv` — original dataset (51,290 rows)
- `superstore_clean.csv` — cleaned + feature-engineered dataset
- `02_clean_data_ecommerce.py` — Python cleaning/feature engineering script
- `ecommerce_analysis.sql` — 10 SQL business-question queries
- `ecommerce_dashboard.html` — interactive executive dashboard
