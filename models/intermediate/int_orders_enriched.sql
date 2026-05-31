WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

regions AS (
    SELECT * FROM {{ ref('stg_regions') }}
),

joined AS (
    SELECT
        -- order identifiers
        o.order_id,
        o.order_item_id,
        o.customer_id,
        o.product_id,
        o.warehouse_region,

        -- dates
        o.order_date,
        o.ship_date,

        -- order metrics
        o.quantity,
        o.unit_price,
        o.revenue,
        o.discount,
        o.discount_rate,
        o.profit,
        o.profit_ratio,
        o.order_item_total,

        -- shipping metrics
        o.days_shipping_actual,
        o.days_shipping_scheduled,
        o.late_delivery_risk,
        o.shipping_mode,

        -- statuses
        o.order_status,
        o.delivery_status,

        -- calculated fields
        o.days_shipping_actual - 
        o.days_shipping_scheduled                   AS shipping_delay_days,

        CASE
            WHEN o.late_delivery_risk = 0 
            THEN TRUE ELSE FALSE
        END                                         AS is_on_time,

        CASE
            WHEN o.delivery_status = 'SHIPPING CANCELED' 
            THEN TRUE ELSE FALSE
        END                                         AS is_cancelled,

        -- customer fields
        c.customer_name,
        c.customer_segment,
        c.customer_city,
        c.customer_state,
        c.customer_country,
        c.market,

        -- product fields
        p.product_name,
        p.category,
        p.department,
        p.product_price,
        p.product_status,

        -- region fields
        r.region_id,
        r.region_name,
        r.market                                    AS region_market

    FROM orders o
    LEFT JOIN customers c   ON o.customer_id = c.customer_id
    LEFT JOIN products p    ON o.product_id = p.product_id
    LEFT JOIN regions r     ON o.warehouse_region = r.region_name
)

SELECT * FROM joined