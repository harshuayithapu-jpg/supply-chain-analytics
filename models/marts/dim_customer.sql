-- models/marts/dim_customer.sql
-- Customer dimension. One row per unique customer.

WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

-- calculate customer lifetime value from orders
orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id)        AS total_orders,
        SUM(revenue)                    AS lifetime_revenue,
        SUM(profit)                     AS lifetime_profit,
        MIN(order_date)                 AS first_order_date,
        MAX(order_date)                 AS last_order_date
    FROM {{ ref('int_orders_enriched') }}
    WHERE is_cancelled = FALSE
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.customer_city,
    c.customer_state,
    c.customer_country,
    c.customer_zipcode,
    c.market,

    -- lifetime value metrics
    COALESCE(o.total_orders, 0)         AS total_orders,
    COALESCE(o.lifetime_revenue, 0)     AS lifetime_revenue,
    COALESCE(o.lifetime_profit, 0)      AS lifetime_profit,
    o.first_order_date,
    o.last_order_date,

    -- customer value tier
    CASE
        WHEN COALESCE(o.lifetime_revenue, 0) >= 1000 THEN 'Platinum'
        WHEN COALESCE(o.lifetime_revenue, 0) >= 500  THEN 'Gold'
        WHEN COALESCE(o.lifetime_revenue, 0) >= 100  THEN 'Silver'
        ELSE 'Bronze'
    END                                 AS customer_tier

FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id