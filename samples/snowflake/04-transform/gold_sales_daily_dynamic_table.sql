-- Gold mart — Dynamic Table (Snowflake native incremental refresh)
USE DATABASE DTX_DP;
USE SCHEMA GOLD;

CREATE OR REPLACE DYNAMIC TABLE sales_daily
  TARGET_LAG = '1 hour'
  WAREHOUSE = WH_TRANSFORM
  AS
  SELECT
      DATE_TRUNC('day', o.order_ts)::DATE AS report_date,
      c.country_code AS region,
      p.category,
      SUM(ol.line_amount) AS gross_revenue,
      COUNT(DISTINCT o.order_id) AS order_count
  FROM silver.orders o
  INNER JOIN silver.order_lines ol ON ol.order_id = o.order_id
  INNER JOIN silver.dim_customer c ON c.customer_id = o.customer_ref
  INNER JOIN silver.dim_product p ON p.product_id = ol.product_id
  WHERE o.order_ts >= DATEADD('day', -90, CURRENT_DATE())
  GROUP BY 1, 2, 3;
