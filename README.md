# E-Commerce Customer Behaviour Analysis (SQL + Python)

End-to-end customer analytics project combining SQL queries and Python to analyse 15,000 sessions, 4,100+ orders, and 1,000 customers across a European e-commerce dataset. Covers revenue analysis, product performance, RFM customer segmentation, and conversion funnel breakdown.

---

## Project Structure

```
ecommerce-customer-analysis/
├── data/
│   ├── customers.csv          # 1,000 customers across 5 European countries
│   ├── products.csv           # 20 products across 7 categories with cost data
│   ├── sessions.csv           # 15,000 browsing sessions with source/device/conversion
│   ├── orders.csv             # 4,100+ orders with status and payment info
│   └── order_items.csv        # 6,900+ line items linking orders to products
├── sql/
│   ├── 01_schema.sql          # Database schema (MySQL)
│   ├── 02_revenue_analysis.sql
│   ├── 03_product_analysis.sql
│   ├── 04_rfm_segmentation.sql
│   └── 05_funnel_cohort.sql
├── scripts/
│   └── analyse_and_visualise.py   # Runs all analysis via SQLite + generates charts
├── notebooks/
│   └── ecommerce_analysis.ipynb   # Full EDA walkthrough
├── outputs/
│   ├── 01_monthly_revenue.png
│   ├── 02_category_performance.png
│   ├── 03_rfm_segments.png
│   ├── 04_conversion_by_source.png
│   ├── 05_top_products.png
│   ├── rfm_customer_segments.csv
│   └── rfm_summary.csv
└── README.md
```

---

## Key Findings

- **Electronics drives 32.8%** of total revenue — the single largest category
- **Home & Kitchen** has the highest gross margin at 70.2%
- **RFM segmentation** identified 93 Champions (high-frequency, recent buyers) generating EUR 57k — 18.6% of total revenue from ~10% of customers
- **117 At Risk customers** with historically high spend but declining recency — prime re-engagement targets
- **Referral traffic** converts at 29.9% — highest of all sources despite lowest volume
- **Mobile sessions** lag desktop conversion by ~3 percentage points — UX opportunity

---

## SQL Highlights

The SQL layer covers:
- Window functions (`NTILE`, `OVER PARTITION BY`, `PERCENT_RANK`)
- Multi-table JOINs across 5 related tables
- CTEs for RFM scoring and cohort analysis
- Subqueries for funnel metrics
- Aggregations with `GROUP BY`, `HAVING`, `ROLLUP`

---

## Tech Stack

| Tool | Purpose |
|------|---------|
| MySQL | Production SQL queries |
| SQLite (Python) | Portable local execution |
| Python / Pandas | Data wrangling and RFM scoring |
| Matplotlib / Seaborn | Chart generation |
| Jupyter Notebook | Interactive analysis |

---

## How to Run

```bash
# Install dependencies
pip install pandas numpy matplotlib seaborn jupyter

# Run full analysis + generate charts
cd scripts
python analyse_and_visualise.py

# Or open the notebook
jupyter notebook ../notebooks/ecommerce_analysis.ipynb
```

For MySQL:
```bash
mysql -u root -p < sql/01_schema.sql
# Update file paths in the LOAD DATA section, then run:
mysql -u root -p ecommerce_db < sql/02_revenue_analysis.sql
```

---

## Dataset

Synthetic European e-commerce dataset. 1,000 customers across Germany, Austria, Switzerland, Netherlands, and Belgium. 15,000 sessions tracked from Jan–Dec 2023 with source, device, and conversion flag. Orders linked to sessions and broken into line items for granular product-level analysis.
