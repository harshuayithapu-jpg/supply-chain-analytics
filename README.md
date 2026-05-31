# Supply Chain Analytics Pipeline
### Snowflake · dbt · Tableau

End-to-end supply chain analytics pipeline analyzing 180,519 order records 
across global markets, products, and customers.

---

## Business Questions Answered
- What is our on-time delivery rate by carrier and region?
- Which shipping modes perform best?
- Which product categories and departments drive the most revenue?
- How do customer segments differ in value and order volume?
- What are the seasonal demand patterns across markets?

---

## Tech Stack

| Layer | Tool |
|-------|------|
| Cloud Data Warehouse | Snowflake |
| Data Transformation | dbt Core |
| Visualization | Tableau Public |
| Language | SQL, Python |
| Version Control | Git / GitHub |
| Data Source | DataCo Global Supply Chain Dataset (Kaggle) |

---

## Data Architecture
Raw CSV (180,519 rows)
↓
Snowflake RAW schema        — loaded via COPY INTO
↓
dbt Staging (4 views)       — cleaned, typed, deduplicated
↓
dbt Intermediate (1 view)   — joined, enriched, business logic
↓
dbt Marts (4 tables)        — star schema, ready for BI
↓
Tableau Dashboard           — 4 dashboard pages
---

## Star Schema

**Fact Table:**
- `fct_orders` — one row per order line item (180,519 rows)

**Dimension Tables:**
- `dim_product` — SKU, category, department, product tier
- `dim_customer` — segment, location, customer tier, lifetime value
- `dim_region` — market, country, performance tier
- `dim_date` — full date spine with week, month, quarter, season flags

---

## dbt Pipeline

stg_orders ──────────────────────────────┐
stg_customers ───────────────────────────┤
stg_products ────────────────────────────┤──→ int_orders_enriched ──→ fct_orders
stg_regions ─────────────────────────────┘                            dim_product
dim_customer
dim_region
dim_date

- **9 models** across 3 layers
- **56 data quality tests** — all passing
- Staging materialized as **views** (cost efficient, always fresh)
- Marts materialized as **tables** (fast for BI queries)

---

## Key Metrics Built

| Metric | Definition |
|--------|-----------|
| On Time Delivery Rate | % orders where late_delivery_risk = 0 |
| Fill Rate | % orders not cancelled |
| Cancellation Rate | % orders with cancelled status |
| Avg Days to Ship | Average actual shipping days |
| Avg Shipping Delay | Actual minus scheduled shipping days |
| Profit Margin % | Total profit / Total revenue |
| Customer Tier | Platinum / Gold / Silver / Bronze by lifetime revenue |
| Product Tier | A/B/C/D by total revenue generated |
| Region Performance Tier | High/Average/Needs Improvement by on-time % |

---

## Dashboard Screenshots

### Executive Summary
![Executive Summary](screenshots/dashboard_1_executive.png)

### Delivery Performance
![Delivery Performance](screenshots/dashboard_2_delivery.png)

### Product Performance
![Product Performance](screenshots/dashboard_3_product.png)

### Customer Analytics
![Customer Analytics](screenshots/dashboard_4_customer.png)

---

## Key Findings

- **45% on-time delivery rate** — majority of orders experience delays
- **Standard Class** shipping outperforms First Class on delivery reliability
- **Fan Shop** and **Apparel** are the top revenue-generating departments
- **Europe** and **LATAM** are the highest revenue markets
- **Consumer** segment drives the most revenue across all markets
- **95.7% fill rate** — very low cancellation rate overall

---

## How to Run This Project

### Prerequisites
- Snowflake account (free trial at snowflake.com/try)
- Python 3.8+
- dbt Core with Snowflake adapter: `pip install dbt-snowflake`

### Setup

**1. Clone this repo**
```bash
git clone https://github.com/harshuayithapu-jpg/supply-chain-analytics.git
cd supply-chain-analytics
```

**2. Set up Snowflake**
- Create a free Snowflake trial account
- Run the setup SQL in `snowflake_setup/01_setup.sql`
- Load the DataCo dataset CSV into RAW.raw_supply_chain

**3. Configure dbt**
```bash
# Create ~/.dbt/profiles.yml with your Snowflake credentials
# See profiles_template.yml for the required format
```

**4. Run the pipeline**
```bash
dbt run      # builds all 9 models
dbt test     # runs all 56 data quality tests
dbt docs generate && dbt docs serve  # view lineage documentation
```

---

## Project Structure
supply_chain_dbt/
├── README.md
├── dbt_project.yml
├── models/
│   ├── staging/
│   │   ├── stg_orders.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   ├── stg_regions.sql
│   │   └── schema.yml
│   ├── intermediate/
│   │   ├── int_orders_enriched.sql
│   │   └── schema.yml
│   └── marts/
│       ├── fct_orders.sql
│       ├── dim_product.sql
│       ├── dim_customer.sql
│       ├── dim_region.sql
│       ├── dim_date.sql
│       └── schema.yml
├── macros/
│   └── generate_schema_name.sql
└── screenshots/
├── dashboard_1_executive.png
├── dashboard_2_delivery.png
├── dashboard_3_product.png
└── dashboard_4_customer.png

---

## Author
Praharshitha Ayithapu
[LinkedIn](https://www.linkedin.com/in/praharshitha-ayithapu/)
