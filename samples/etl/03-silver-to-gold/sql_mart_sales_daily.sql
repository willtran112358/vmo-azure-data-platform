-- Step 5 — Load: Silver → Gold daily sales mart
-- Runtime: Microsoft Fabric Warehouse / Azure Synapse dedicated SQL pool
-- Pattern: idempotent MERGE from silver Delta external tables or lakehouse shortcuts

MERGE mart.sales_daily AS tgt
USING (
    SELECT
        CAST(o.order_ts AS DATE)          AS report_date,
        c.country_code                    AS region,
        p.category,
        SUM(ol.line_amount)               AS gross_revenue,
        COUNT(DISTINCT o.order_id)        AS order_count
    FROM silver.fact_order_line      AS ol
    INNER JOIN silver.fact_order     AS o  ON o.order_id = ol.order_id
    INNER JOIN silver.dim_customer   AS c  ON c.customer_id = o.customer_id AND c.is_deleted = 0
    INNER JOIN silver.dim_product    AS p  ON p.product_id = ol.product_id
    WHERE o.order_ts >= DATEADD(DAY, -1, CAST(SYSUTCDATETIME() AS DATE))
      AND o.order_ts <  CAST(SYSUTCDATETIME() AS DATE)
    GROUP BY
        CAST(o.order_ts AS DATE),
        c.country_code,
        p.category
) AS src
ON  tgt.report_date = src.report_date
AND tgt.region      = src.region
AND tgt.category    = src.category
WHEN MATCHED THEN
    UPDATE SET
        gross_revenue = src.gross_revenue,
        order_count   = src.order_count,
        refreshed_at  = SYSUTCDATETIME()
WHEN NOT MATCHED THEN
    INSERT (report_date, region, category, gross_revenue, order_count, refreshed_at)
    VALUES (src.report_date, src.region, src.category, src.gross_revenue, src.order_count, SYSUTCDATETIME());
