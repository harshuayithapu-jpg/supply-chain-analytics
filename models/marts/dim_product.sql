-- models/marts/dim_product.sql
-- Product dimension. One row per unique product SKU.

WITH products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

-- join back to orders to get sales performance per product
orders AS (
    SELECT
        product_id,
        SUM(revenue)                    AS total_revenue,
        SUM(quantity)                   AS total_units_sold,
        COUNT(order_item_id)            AS total_orders
    FROM {{ ref('int_orders_enriched') }}
    WHERE is_cancelled = FALSE
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.department,
    p.product_price,
    p.product_status,

    -- sales context enrichment
    COALESCE(o.total_revenue, 0)        AS total_revenue,
    COALESCE(o.total_units_sold, 0)     AS total_units_sold,
    COALESCE(o.total_orders, 0)         AS total_orders,

    -- product performance tier
    CASE
        WHEN COALESCE(o.total_revenue, 0) >= 50000  THEN 'A - High Value'
        WHEN COALESCE(o.total_revenue, 0) >= 10000  THEN 'B - Mid Value'
        WHEN COALESCE(o.total_revenue, 0) > 0       THEN 'C - Low Value'
        ELSE 'D - No Sales'
    END                                 AS product_tier

FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id