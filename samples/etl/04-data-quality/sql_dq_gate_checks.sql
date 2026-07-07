-- Step 7 — Data quality gate (SQL): block gold refresh if checks fail
-- Called from ADF If Condition or Fabric pipeline stored procedure step

DECLARE @run_id UNIQUEIDENTIFIER = NEWID();
DECLARE @fail_count INT = 0;

-- Check 1: bronze freshness (last file < 26 hours)
IF NOT EXISTS (
    SELECT 1
    FROM etl.control_watermark
    WHERE pipeline_name = 'bronze_ingest'
      AND last_watermark > DATEADD(HOUR, -26, SYSUTCDATETIME())
)
BEGIN
    INSERT INTO etl.dq_failure (run_id, check_name, detail)
    VALUES (@run_id, 'bronze_freshness', 'Bronze watermark older than 26h');
    SET @fail_count += 1;
END;

-- Check 2: null rate on order_id in silver
DECLARE @null_rate DECIMAL(9, 4);
SELECT @null_rate = AVG(CASE WHEN order_id IS NULL THEN 1.0 ELSE 0.0 END)
FROM silver.silver_orders
WHERE processed_at > DATEADD(DAY, -1, SYSUTCDATETIME());

IF @null_rate > 0.001
BEGIN
    INSERT INTO etl.dq_failure (run_id, check_name, detail)
    VALUES (@run_id, 'silver_order_id_null_rate', CONCAT('rate=', @null_rate));
    SET @fail_count += 1;
END;

-- Check 3: referential integrity order_lines → orders
IF EXISTS (
    SELECT 1
    FROM silver.silver_order_line ol
    LEFT JOIN silver.silver_orders o ON o.order_id = ol.order_id
    WHERE o.order_id IS NULL
)
BEGIN
    INSERT INTO etl.dq_failure (run_id, check_name, detail)
    VALUES (@run_id, 'orphan_order_lines', 'FK violation silver_order_line');
    SET @fail_count += 1;
END;

IF @fail_count > 0
    THROW 51000, 'DQ gate failed — gold load aborted', 1;

SELECT @run_id AS run_id, 'PASS' AS dq_status;
