# ETL engineering samples — Azure medallion pipeline

Industry-standard **extract → bronze → silver → gold → quality gate** code for the Azure data stack.

```mermaid
flowchart LR
    classDef py fill:#FFE082,stroke:#FFA000,color:#E65100
    classDef spark fill:#FFCCBC,stroke:#E64A19,color:#BF360C
    classDef sql fill:#90CAF9,stroke:#1565C0,color:#0D47A1
    classDef adf fill:#C5E1A5,stroke:#689F38,color:#33691E

    E1["01-ingest<br/>Python REST"]:::py
    E2["ADF Copy SFTP"]:::adf
    T1["02-bronze-to-silver<br/>PySpark conform"]:::spark
    T2["PySpark SCD2"]:::spark
    G1["03-silver-to-gold<br/>T-SQL mart"]:::sql
    Q1["04-data-quality<br/>SQL + Python"]:::py
    O1["05-orchestration<br/>ADF master"]:::adf

    E1 --> T1
    E2 --> T1
    T1 --> T2 --> G1 --> Q1
    O1 -.-> E2 & T1 & G1
```

| Step | Layer | Language | Runtime | File |
|------|-------|----------|---------|------|
| 1 | Extract → Bronze | **Python** | Azure Function / Fabric notebook | [`01-ingest/python_rest_to_bronze.py`](01-ingest/python_rest_to_bronze.py) |
| 2 | Extract → Bronze | **ADF JSON** | Azure Data Factory | [`../data-factory/pipeline_bronze_ingest.json`](../data-factory/pipeline_bronze_ingest.json) |
| 3 | Bronze → Silver | **PySpark** | Microsoft Fabric / Synapse | [`02-bronze-to-silver/pyspark_conform_orders.py`](02-bronze-to-silver/pyspark_conform_orders.py) |
| 4 | Bronze → Silver | **PySpark** | Fabric notebook | [`02-bronze-to-silver/pyspark_scd2_customer.py`](02-bronze-to-silver/pyspark_scd2_customer.py) |
| 5 | Silver → Gold | **T-SQL** | Fabric Warehouse / Synapse SQL | [`03-silver-to-gold/sql_mart_sales_daily.sql`](03-silver-to-gold/sql_mart_sales_daily.sql) |
| 6 | Silver → Gold | **T-SQL** | Warehouse DDL | [`03-silver-to-gold/sql_dim_date_seed.sql`](03-silver-to-gold/sql_dim_date_seed.sql) |
| 7 | Quality gate | **T-SQL** | Pre-gold check | [`04-data-quality/sql_dq_gate_checks.sql`](04-data-quality/sql_dq_gate_checks.sql) |
| 8 | Quality gate | **Python** | Post-transform validation | [`04-data-quality/python_dq_orders.py`](04-data-quality/python_dq_orders.py) |
| 9 | Orchestration | **ADF JSON** | Chained activities | [`05-orchestration/adf_master_medallion_pipeline.json`](05-orchestration/adf_master_medallion_pipeline.json) |

Full visual walkthrough: [`docs/09-etl-engineering-pipeline.md`](../docs/09-etl-engineering-pipeline.md)
