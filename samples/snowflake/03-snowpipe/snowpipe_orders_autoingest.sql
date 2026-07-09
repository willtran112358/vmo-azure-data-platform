-- Snowpipe — auto-ingest parquet from ADLS when Event Grid notifies Snowflake
USE DATABASE DTX_DP;
USE SCHEMA BRONZE;

CREATE TABLE IF NOT EXISTS orders_raw (
    order_id        VARCHAR,
    customer_ref    VARCHAR,
    currency        VARCHAR,
    amount          NUMBER(18,2),
    status          VARCHAR,
    order_ts        TIMESTAMP_NTZ,
    source_system   VARCHAR,
    ingested_at     TIMESTAMP_NTZ,
    file_name       VARCHAR,
    loaded_at       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE PIPE pipe_orders_bronze
  AUTO_INGEST = TRUE
  AS
  COPY INTO orders_raw (
    order_id, customer_ref, currency, amount, status,
    order_ts, source_system, ingested_at, file_name
  )
  FROM (
    SELECT
      $1:order_id::VARCHAR,
      $1:customer_ref::VARCHAR,
      $1:currency::VARCHAR,
      $1:amount::NUMBER(18,2),
      $1:status::VARCHAR,
      $1:order_ts::TIMESTAMP_NTZ,
      $1:source_system::VARCHAR,
      $1:ingested_at::TIMESTAMP_NTZ,
      METADATA$FILENAME
    FROM @stg_adls_bronze_orders
  )
  FILE_FORMAT = (TYPE = PARQUET)
  ON_ERROR = 'CONTINUE';

-- Azure: configure Event Grid subscription on ADLS blob created → Snowflake notification channel
-- SELECT SYSTEM$PIPE_STATUS('pipe_orders_bronze');
