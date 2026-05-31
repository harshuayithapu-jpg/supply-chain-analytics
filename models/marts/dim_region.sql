-- models/marts/dim_region.sql
-- Region dimension. One row per unique region-market combination.

WITH regions AS (
    SELECT * FROM {{ ref('stg_regions') }}
),

-- enrich with order volume per region
orders AS (
    SELECT
        region_id,
        COUNT(DISTINCT order_id)        AS total_orders,
        SUM(revenue)                    AS total_revenue,
        ROUND(AVG(days_shipping_actual), 2) AS avg_days_to_ship,
        SUM(CASE WHEN is_on_time THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)             AS on_time_delivery_pct
    FROM {{ ref('int_orders_enriched') }}
    WHERE is_cancelled = FALSE
    GROUP BY region_id
)

SELECT
    r.region_id,
    r.region_name,
    r.market,
    r.country,

    -- performance metrics
    COALESCE(o.total_orders, 0)         AS total_orders,
    COALESCE(o.total_revenue, 0)        AS total_revenue,
    COALESCE(o.avg_days_to_ship, 0)     AS avg_days_to_ship,
    COALESCE(o.on_time_delivery_pct, 0) AS on_time_delivery_pct,

    -- regional performance tier
    CASE
        WHEN COALESCE(o.on_time_delivery_pct, 0) >= 80 THEN 'High Performing'
        WHEN COALESCE(o.on_time_delivery_pct, 0) >= 60 THEN 'Average'
        ELSE 'Needs Improvement'
    END                                 AS region_performance_tier

FROM regions r
LEFT JOIN orders o ON r.region_id = o.region_id