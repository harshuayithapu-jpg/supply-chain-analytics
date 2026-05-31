WITH source AS (
    SELECT * FROM SUPPLY_CHAIN_DB.RAW.raw_supply_chain
),

cleaned AS (
    SELECT DISTINCT
        -- create a surrogate key by hashing region+market combination
        -- this avoids encoding issues with special characters
        MD5(UPPER(TRIM(ORDER_REGION)) || '|' || 
            UPPER(TRIM(MARKET)))                            AS region_id,
        TRIM(ORDER_REGION)                                  AS region_name,
        UPPER(TRIM(MARKET))                                 AS market,
        TRIM(ORDER_COUNTRY)                                 AS country
    FROM source
    WHERE ORDER_REGION IS NOT NULL
),

-- deduplicate on region_id in case encoding variants survive
deduplicated AS (
    SELECT
        region_id,
        region_name,
        market,
        country,
        ROW_NUMBER() OVER (
            PARTITION BY region_id 
            ORDER BY region_name
        )                                                   AS rn
    FROM cleaned
)

SELECT
    region_id,
    region_name,
    market,
    country
FROM deduplicated
WHERE rn = 1