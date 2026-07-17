# Motorcycle Parts Sales Analysis

**SQL portfolio project** — analyzed $289K in motorcycle parts sales across 3 warehouses to identify a declining warehouse, an under-tapped high-value customer segment, and a fee-reduction opportunity worth ~$3.3K/quarter.

`MySQL` `SQL (CTEs, Window Functions)` · 1,000 orders · June–Aug 2021

---

## 📌 Project Overview

An end-to-end analytics project that takes raw transactional data through data-quality validation and business analysis — using aggregations, CTEs, and window functions — to answer 27 executive, product, customer, time-series, payment, and operational questions, then translates the results into ranked business recommendations.

## 🎯 Business Problem

Management needs a clear read on where the business is winning and where it's losing ground: which warehouses and product lines drive revenue, which customer segment is most valuable, whether performance is trending up or down over time, and how much revenue is being lost to payment processing fees. This project answers those questions directly from the sales data and turns the results into concrete recommendations.

## 📊 Business Questions

Organized into seven themes — see `sql/03_executive_report.sql` for the full numbered query set:

- **Executive Performance** — overall KPIs, top warehouse by revenue/orders, revenue share, average order value by warehouse
- **Product Performance** — top revenue/quantity product lines, best product per warehouse, high-volume/low-revenue outliers
- **Customer Analysis** — revenue and AOV by client type, best warehouse per client type
- **Time Series Analysis** — monthly trend, highest/lowest months, warehouse month-over-month growth, overall growth trend
- **Payment Analysis** — payment method frequency, revenue, fees, and % of revenue lost to fees
- **Operational Analysis** — order volume, average quantity per order, and revenue-per-order efficiency by warehouse
- **Advanced Business Insights** — inventory investment priorities, underperforming warehouses, top warehouse×product combinations, and the biggest growth opportunity

## 📈 Key Insights

- **West is the only warehouse in decline** — revenue fell 9.6% in July and a further 20.2% in August, and it's the only warehouse below the company-wide average order value (-$28, ~10% lower).
- **Wholesale drives revenue concentration**: only 22.5% of orders (225/1,000) but 55% of revenue ($159.6K), with an average order value of $709.52 vs. $167.06 for retail.
- **Wholesale Engine is under-penetrated**: the highest average order value in the entire dataset ($1,633.54) but only 13 orders — the fewest of any client-type/product-line pair.
- **Credit card fees dominate fee spend** ($3,308 vs. $1,596 for Transfer) despite Transfer processing more dollar volume, because the 3% card rate outweighs the 1% transfer rate. Total fees equal 1.7% of gross revenue.
- **Central dominates**, generating 49% of total revenue ($142K) and 48% of orders (480/1,000), with North at 35% and West at just 16%.
- **Payment method is fully determined by client type**: every wholesale order pays by Transfer; every retail order pays by Credit card (85%) or Cash (15%). No overlap.
- **Breaking system is a volume/margin mismatch**: 2nd-highest units sold (2,130) but the lowest revenue per unit ($18.00, vs. $60.52 for Engine).
- **Revenue was flat month over month** overall ($95.3K → $93.5K → $100.2K), meaning the West decline is masked at the company level and only visible warehouse-by-warehouse.

## 💡 Business Recommendations

1. **Investigate and address West's decline** — the only warehouse losing revenue month over month and below average on every metric measured.
2. **Expand wholesale Engine sales** — highest average order value in the business, currently the least-penetrated segment.
3. **Review Breaking system pricing/bundling** — highest volume-to-revenue mismatch, lowest revenue per unit.
4. **Reduce credit card dependency where feasible** — its 3% fee rate drives most of the 1.7% of revenue lost to payment processing.
5. **Protect and grow Central's wholesale relationships** — the single largest concentration of revenue in the business.

## 🛠️ Tools & Technologies

- **MySQL** — analysis queries against the imported sales data
- **SQL** — aggregate functions, `GROUP BY`, CTEs, window functions (`RANK()`, `DENSE_RANK()`, `LAG()`, `SUM() OVER`, rolling averages)
- **CSV → MySQL** — `data/sales.csv` imported into a `sales` table (e.g. via MySQL Workbench's Table Data Import Wizard)
- **PowerBI Dashboard* — executive dashboard summarizing query results for a non-technical audience


## 📂 Dataset Information

`data/sales.csv` — 1,000 orders, 10 columns, no missing values:

| Column | Description |
|---|---|
| `order_number` | Unique order ID (e.g. `N1`, `C42`, `W180`) |
| `date` | Order date |
| `warehouse` | Fulfilling warehouse: North, Central, West |
| `client_type` | Retail or Wholesale |
| `product_line` | One of 6 part categories |
| `quantity` | Units sold |
| `unit_price` | Price per unit ($) |
| `total` | Order total ($) |
| `payment` | Cash, Credit card, or Transfer |
| `payment_fee` | Processing fee rate applied to the order |

**Coverage:** June 1, 2021 – August 28, 2021 · 3 warehouses · 2 client types · 6 product lines · 3 payment methods.

## 🗄️ SQL Analysis

```
sql/
  01_data_quality_checks.sql  -- validation queries (all return 0 rows on clean data)
  02_business_analysis.sql    -- exploratory KPI/warehouse/product/client analysis
  03_executive_report.sql     -- one query per business question, organized by theme
data/
  sales.csv                   -- source data
```

**How to run:**

1. Import `data/sales.csv` into a MySQL database (e.g. `motorcycle_parts_sales`) as a `sales` table — the MySQL Workbench Table Data Import Wizard handles column typing and headers automatically.
2. Run the analysis scripts against that table:

```bash
mysql -u <user> -p < sql/01_data_quality_checks.sql
mysql -u <user> -p < sql/02_business_analysis.sql
mysql -u <user> -p < sql/03_executive_report.sql
```

**Data quality:** all 1,000 rows are clean — no nulls, no duplicate order numbers, `total` reconciles with `quantity * unit_price` in every row, and `payment_fee` is a fixed rate per payment method (Cash 0%, Transfer 1%, Credit card 3%) rather than a free-form value. `01_data_quality_checks.sql` codifies these checks so they can be re-run if the source data changes.

## 📋 Executive Dashboard

<a id="executive-dashboard"></a>

<p align="center">
  <img src="./dashboard/P1.png" alt="Executive Dashboard 1" width="900">
</p>

<p align="center">
  <img src="./dashboard/P2.png" alt="Executive Dashboard 2" width="900">

</p>

<p align="center">
  <img src="./dashboard/P3.png" alt="Executive Dashboard 3" width="900">
</p>
## ⚠️ Limitations

- **Short time window**: only three months of data (June–August 2021), which is enough to spot a trend (e.g. West's decline) but not enough to confirm seasonality or long-term direction.
- **No cost/margin data**: `unit_price` and `total` are known, but true product cost isn't in the dataset, so "revenue per unit" is used as a profitability proxy rather than actual margin.
- **No customer-level identifiers**: orders are tagged Retail/Wholesale but not tied to individual accounts, so customer retention/lifetime-value analysis isn't possible with this data.
- **Small samples in some cuts**: e.g. wholesale Engine has only 13 orders, so its high average order value should be treated as an early signal, not a statistically robust conclusion.


## License

This project is licensed under the [MIT License](./LICENSE).