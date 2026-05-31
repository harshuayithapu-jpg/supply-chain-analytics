-- models/marts/dim_date.sql
-- Date dimension spine from 2015 to 2026.
-- One row per calendar date with useful time attributes.

WITH date_spine AS (
    SELECT
        DATEADD(DAY, SEQ4(), '2015-01-01'::DATE) AS date_day
        FROM TABLE(GENERATOR(ROWCOUNT => 1461))
)

SELECT
    date_day                                        AS date_key,
    YEAR(date_day)                                  AS year,
    QUARTER(date_day)                               AS quarter,
    'Q' || QUARTER(date_day)                        AS quarter_name,
    MONTH(date_day)                                 AS month_number,
    MONTHNAME(date_day)                             AS month_name,
    YEAR(date_day) || '-' || 
    LPAD(MONTH(date_day), 2, '0')                   AS year_month,
    WEEK(date_day)                                  AS week_of_year,
    DAYOFWEEK(date_day)                             AS day_of_week_number,
    DAYNAME(date_day)                               AS day_name,
    DAY(date_day)                                   AS day_of_month,
    DAYOFYEAR(date_day)                             AS day_of_year,

    -- useful flags
    CASE WHEN DAYOFWEEK(date_day) IN (0,6) 
         THEN TRUE ELSE FALSE END                   AS is_weekend,
    CASE WHEN DAYOFWEEK(date_day) NOT IN (0,6) 
         THEN TRUE ELSE FALSE END                   AS is_weekday,

    -- season
    CASE
        WHEN MONTH(date_day) IN (12, 1, 2)  THEN 'Winter'
        WHEN MONTH(date_day) IN (3, 4, 5)   THEN 'Spring'
        WHEN MONTH(date_day) IN (6, 7, 8)   THEN 'Summer'
        ELSE 'Fall'
    END                                             AS season,

    -- retail calendar helpers
    CASE
        WHEN MONTH(date_day) = 11 
         AND DAY(date_day) >= 25  THEN TRUE
        WHEN MONTH(date_day) = 12 THEN TRUE
        ELSE FALSE
    END                                             AS is_holiday_season

FROM date_spine