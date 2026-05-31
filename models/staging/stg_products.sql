WITH source AS (
    SELECT * FROM SUPPLY_CHAIN_DB.RAW.raw_supply_chain
),

cleaned AS (
    SELECT DISTINCT
        PRODUCT_CARD_ID                                 AS product_id,
        TRIM(PRODUCT_NAME)                              AS product_name,
        TRIM(CATEGORY_NAME)                             AS category,
        CATEGORY_ID                                     AS category_id,
        TRIM(DEPARTMENT_NAME)                           AS department,
        DEPARTMENT_ID                                   AS department_id,
        TRY_TO_DECIMAL(PRODUCT_PRICE, 10, 2)            AS product_price,
        UPPER(TRIM(PRODUCT_STATUS))                     AS product_status
    FROM source
    WHERE PRODUCT_CARD_ID IS NOT NULL
)

SELECT * FROM cleaned