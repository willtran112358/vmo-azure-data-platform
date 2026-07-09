-- Silver layer — MERGE conformed orders from bronze (industry standard Snowflake SQL)
USE DATABASE VMO_DP;
USE SCHEMA SILVER;

CREATE TABLE IF NOT EXISTS orders (
    order_id        VARCHAR NOT NULL,
    source_system   VARCHAR NOT NULL,
    customer_ref    VARCHAR,
    currency        CHAR(3),
    amount          NUMBER(18,2),
    status          VARCHAR,
    order_ts        TIMESTAMP_NTZ,
    record_hash     VARCHAR,
    processed_at    TIMESTAMP_NTZ,
    PRIMARY KEY (order_id, source_system)
);

MERGE INTO orders AS tgt
USING (
    SELECT
        TRIM(order_id) AS order_id,
        COALESCE(source_system, 'unknown') AS source_system,
        customer_ref,
        UPPER(TRIM(currency)) AS currency,
        amount,
        status,
        order_ts,
        SHA2(CONCAT_WS('|', order_id, amount, currency, status), 256) AS record_hash,
        CURRENT_TIMESTAMP() AS processed_at
    FROM bronze.orders_raw
    WHERE order_id IS NOT NULL
      AND loaded_at >= DATEADD('hour', -2, CURRENT_TIMESTAMP())
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id, COALESCE(source_system, 'unknown')
        ORDER BY loaded_at DESC
    ) = 1
) AS src
ON tgt.order_id = src.order_id AND tgt.source_system = src.source_system
WHEN MATCHED AND tgt.record_hash <> src.record_hash THEN
    UPDATE SET
        customer_ref = src.customer_ref,
        currency     = src.currency,
        amount       = src.amount,
        status       = src.status,
        order_ts     = src.order_ts,
        record_hash  = src.record_hash,
        processed_at = src.processed_at
WHEN NOT MATCHED THEN
    INSERT (order_id, source_system, customer_ref, currency, amount, status, order_ts, record_hash, processed_at)
    VALUES (src.order_id, src.source_system, src.customer_ref, src.currency, src.amount, src.status, src.order_ts, src.record_hash, src.processed_at);
