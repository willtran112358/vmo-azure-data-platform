-- Customer 360 feature table for predictive ML workloads
-- Runtime: Microsoft Fabric Warehouse / Azure Synapse SQL

CREATE OR ALTER VIEW mart.customer360_features AS
WITH order_features AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS orders_90d,
        SUM(o.order_total) AS revenue_90d,
        AVG(o.order_total) AS avg_order_value_90d,
        MAX(o.order_ts) AS last_order_ts
    FROM silver.fact_order o
    WHERE o.order_ts >= DATEADD(DAY, -90, SYSUTCDATETIME())
    GROUP BY o.customer_id
),
support_features AS (
    SELECT
        t.customer_id,
        COUNT(*) AS support_tickets_90d,
        SUM(CASE WHEN t.priority = 'high' THEN 1 ELSE 0 END) AS high_priority_tickets_90d
    FROM silver.fact_support_ticket t
    WHERE t.created_at >= DATEADD(DAY, -90, SYSUTCDATETIME())
    GROUP BY t.customer_id
)
SELECT
    c.customer_id,
    c.country_code,
    ISNULL(o.orders_90d, 0) AS orders_90d,
    ISNULL(o.revenue_90d, 0) AS revenue_90d,
    ISNULL(o.avg_order_value_90d, 0) AS avg_order_value_90d,
    DATEDIFF(DAY, o.last_order_ts, SYSUTCDATETIME()) AS days_since_last_order,
    ISNULL(s.support_tickets_90d, 0) AS support_tickets_90d,
    ISNULL(s.high_priority_tickets_90d, 0) AS high_priority_tickets_90d,
    CAST(CASE WHEN ISNULL(o.orders_90d, 0) = 0 THEN 1 ELSE 0 END AS BIT) AS is_dormant_90d
FROM silver.dim_customer c
LEFT JOIN order_features o ON o.customer_id = c.customer_id
LEFT JOIN support_features s ON s.customer_id = c.customer_id
WHERE c.is_deleted = 0;
