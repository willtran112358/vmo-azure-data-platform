# Snowflake integration samples — Azure hybrid

Snowflake as the **analytics warehouse** on top of Azure ADLS medallion landing zones.

```mermaid
flowchart LR
    classDef az fill:#BBDEFB,stroke:#1976D2,color:#0D47A1
    classDef sf fill:#81D4FA,stroke:#0288D1,color:#01579B

    ADLS["ADLS Gen2"]:::az
    SI["Storage Integration"]:::sf
    STG["External Stage"]:::sf
    PIPE["Snowpipe"]:::sf
    SLV["Silver MERGE"]:::sf
    GLD["Gold mart"]:::sf

    ADLS --> SI --> STG --> PIPE --> SLV --> GLD
```

| Step | File | Purpose |
|------|------|---------|
| 1 | [`01-storage-integration/setup_adls_storage_integration.sql`](01-storage-integration/setup_adls_storage_integration.sql) | Link Snowflake to ADLS Gen2 |
| 2 | [`02-external-tables/external_table_orders_parquet.sql`](02-external-tables/external_table_orders_parquet.sql) | Zero-copy bronze probe |
| 3 | [`03-snowpipe/snowpipe_orders_autoingest.sql`](03-snowpipe/snowpipe_orders_autoingest.sql) | Auto-ingest from ADLS events |
| 4 | [`04-transform/merge_silver_orders.sql`](04-transform/merge_silver_orders.sql) | Silver conform + dedupe |
| 5 | [`04-transform/gold_sales_daily_dynamic_table.sql`](04-transform/gold_sales_daily_dynamic_table.sql) | Gold mart (Dynamic Table) |
| 6 | [`05-python/python_adf_to_snowflake_load.py`](05-python/python_adf_to_snowflake_load.py) | Python batch load via connector |
| 7 | [`../data-factory/pipeline_adf_copy_to_snowflake.json`](../data-factory/pipeline_adf_copy_to_snowflake.json) | ADF Copy activity pattern |

Full guide: [`docs/11-snowflake-integration.md`](../../docs/11-snowflake-integration.md)
