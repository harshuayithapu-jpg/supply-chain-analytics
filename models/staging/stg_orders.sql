WITH source AS (
    SELECT * FROM SUPPLY_CHAIN_DB.RAW.raw_supply_chain
),

cleaned AS (
    SELECT
        -- order identifiers
        ORDER_ID                                                AS order_id,
        ORDER_ITEM_ID                                           AS order_item_id,
        ORDER_CUSTOMER_ID                                       AS customer_id,
        PRODUCT_CARD_ID                                         AS product_id,
        ORDER_REGION                                            AS warehouse_region,

        -- dates
        TRY_TO_TIMESTAMP(ORDER_DATE, 'MM/DD/YYYY HH24:MI')::DATE   AS order_date,
        TRY_TO_TIMESTAMP(SHIPPING_DATE, 'MM/DD/YYYY HH24:MI')::DATE AS ship_date,

        -- order metrics
        TRY_TO_NUMBER(ORDER_ITEM_QUANTITY)                      AS quantity,
        TRY_TO_DECIMAL(ORDER_ITEM_PRODUCT_PRICE, 10, 2)         AS unit_price,
        TRY_TO_DECIMAL(SALES, 10, 2)                            AS revenue,
        TRY_TO_DECIMAL(ORDER_ITEM_DISCOUNT, 10, 2)              AS discount,
        TRY_TO_DECIMAL(ORDER_ITEM_DISCOUNT_RATE, 10, 4)         AS discount_rate,
        TRY_TO_DECIMAL(ORDER_PROFIT_PER_ORDER, 10, 2)           AS profit,
        TRY_TO_DECIMAL(ORDER_ITEM_PROFIT_RATIO, 10, 4)          AS profit_ratio,
        TRY_TO_DECIMAL(ORDER_ITEM_TOTAL, 10, 2)                 AS order_item_total,

        -- shipping metrics
        TRY_TO_NUMBER(DAYS_FOR_SHIPPING_REAL)                   AS days_shipping_actual,
        TRY_TO_NUMBER(DAYS_FOR_SHIPMENT_SCHEDULED)              AS days_shipping_scheduled,
        TRY_TO_NUMBER(LATE_DELIVERY_RISK)                       AS late_delivery_risk,
        UPPER(TRIM(SHIPPING_MODE))                              AS shipping_mode,

        -- statuses
        UPPER(TRIM(ORDER_STATUS))                               AS order_status,
        UPPER(TRIM(DELIVERY_STATUS))                            AS delivery_status,

        -- location
        ORDER_CITY                                              AS order_city,
        ORDER_STATE                                             AS order_state,
        ORDER_COUNTRY                                           AS order_country,
        MARKET                                                  AS market

    FROM source
    WHERE ORDER_ID IS NOT NULL
      AND ORDER_ITEM_ID IS NOT NULL
      AND TRY_TO_TIMESTAMP(ORDER_DATE, 'MM/DD/YYYY HH24:MI') IS NOT NULL
)

SELECT * FROM cleaned