WITH source AS (
    SELECT * FROM SUPPLY_CHAIN_DB.RAW.raw_supply_chain
),

cleaned AS (
    SELECT DISTINCT
        ORDER_CUSTOMER_ID                                   AS customer_id,
        -- handle null first or last name gracefully
        COALESCE(TRIM(CUSTOMER_FNAME), '') || 
        CASE 
            WHEN CUSTOMER_FNAME IS NOT NULL 
             AND CUSTOMER_LNAME IS NOT NULL 
            THEN ' ' ELSE '' 
        END ||
        COALESCE(TRIM(CUSTOMER_LNAME), '')                  AS customer_name,
        UPPER(TRIM(CUSTOMER_SEGMENT))                       AS customer_segment,
        TRIM(CUSTOMER_CITY)                                 AS customer_city,
        TRIM(CUSTOMER_STATE)                                AS customer_state,
        TRIM(CUSTOMER_COUNTRY)                              AS customer_country,
        TRIM(CUSTOMER_ZIPCODE)                              AS customer_zipcode,
        UPPER(TRIM(MARKET))                                 AS market,
        -- row number to pick one record per customer
        ROW_NUMBER() OVER (
            PARTITION BY ORDER_CUSTOMER_ID 
            ORDER BY TRY_TO_TIMESTAMP(ORDER_DATE, 'MM/DD/YYYY HH24:MI') DESC
        )                                                   AS rn
    FROM source
    WHERE ORDER_CUSTOMER_ID IS NOT NULL
),

-- keep only the most recent record per customer
deduplicated AS (
    SELECT * FROM cleaned WHERE rn = 1
)

SELECT
    customer_id,
    customer_name,
    customer_segment,
    customer_city,
    customer_state,
    customer_country,
    customer_zipcode,
    market
FROM deduplicated