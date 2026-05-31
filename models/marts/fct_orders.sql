-- models/marts/fct_orders.sql
-- Central fact table. One row per order line item.
-- Contains all measurable facts and foreign keys to dimensions.

WITH int_data AS (
    SELECT * FROM {{ ref('int_orders_enriched') }}
)

SELECT
    -- primary key
    order_item_id,

    -- foreign keys to dimensions
    order_id,
    customer_id,
    product_id,
    region_id,
    order_date                          AS date_key,

    -- shipping & delivery facts
    shipping_mode,
    order_status,
    delivery_status,
    days_shipping_actual,
    days_shipping_scheduled,
    shipping_delay_days,

    -- boolean flags
    is_on_time,
    is_cancelled,
    CASE
        WHEN CAST(late_delivery_risk AS INT) = 1
        THEN TRUE ELSE FALSE
    END                                 AS is_late_delivery_risk,

    -- numeric measures
    quantity,
    unit_price,
    revenue,
    discount,
    discount_rate,
    profit,
    profit_ratio,
    order_item_total

FROM int_data