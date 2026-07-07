-- Step 5b — Gold dimension: conformed date spine (standard warehouse pattern)
-- Run once or annual refresh; consumed by fact tables and Power BI

IF OBJECT_ID('mart.dim_date', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_date (
        date_key       INT          NOT NULL PRIMARY KEY,  -- YYYYMMDD
        full_date      DATE         NOT NULL,
        year           SMALLINT     NOT NULL,
        quarter        TINYINT      NOT NULL,
        month          TINYINT      NOT NULL,
        month_name     NVARCHAR(16) NOT NULL,
        week_of_year   TINYINT      NOT NULL,
        day_of_week    TINYINT      NOT NULL,
        day_name       NVARCHAR(16) NOT NULL,
        is_weekend     BIT          NOT NULL
    );
END;

;WITH d AS (
    SELECT CAST('2020-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt) FROM d WHERE dt < '2030-12-31'
)
INSERT INTO mart.dim_date (
    date_key, full_date, year, quarter, month, month_name,
    week_of_year, day_of_week, day_name, is_weekend
)
SELECT
    YEAR(dt) * 10000 + MONTH(dt) * 100 + DAY(dt),
    dt,
    YEAR(dt),
    DATEPART(QUARTER, dt),
    MONTH(dt),
    DATENAME(MONTH, dt),
    DATEPART(ISO_WEEK, dt),
    DATEPART(WEEKDAY, dt),
    DATENAME(WEEKDAY, dt),
    CASE WHEN DATEPART(WEEKDAY, dt) IN (1, 7) THEN 1 ELSE 0 END
FROM d
WHERE NOT EXISTS (SELECT 1 FROM mart.dim_date);
OPTION (MAXRECURSION 0);
