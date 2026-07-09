-- External table — query ADLS bronze parquet without loading (Pattern C)
USE DATABASE DTX_DP;
USE SCHEMA BRONZE;

CREATE OR REPLACE EXTERNAL TABLE ext_orders_parquet (
    order_id        VARCHAR AS (VALUE:order_id::VARCHAR),
    customer_ref    VARCHAR AS (VALUE:customer_ref::VARCHAR),
    currency        VARCHAR AS (VALUE:currency::VARCHAR),
    amount          NUMBER(18,2) AS (VALUE:amount::NUMBER(18,2)),
    status          VARCHAR AS (VALUE:status::VARCHAR),
    order_ts        TIMESTAMP_NTZ AS (VALUE:order_ts::TIMESTAMP_NTZ),
    source_system   VARCHAR AS (VALUE:source_system::VARCHAR),
    ingested_at     TIMESTAMP_NTZ AS (VALUE:ingested_at::TIMESTAMP_NTZ)
)
  WITH LOCATION = @stg_adls_bronze_orders
  AUTO_REFRESH = TRUE
  FILE_FORMAT = (TYPE = PARQUET);

-- Probe: SELECT COUNT(*) FROM ext_orders_parquet;
