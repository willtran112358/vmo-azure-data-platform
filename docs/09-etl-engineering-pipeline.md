# 09 — ETL engineering pipeline (Python · PySpark · SQL)

> End-to-end **medallion ETL** on Azure — the code patterns teams run daily in ADF, Fabric, and Synapse.

---

## 1. Pipeline overview

```mermaid
flowchart TB
    classDef extract fill:#FFECB3,stroke:#FF8F00,stroke-width:2px,color:#E65100
    classDef bronze fill:#FFE0B2,stroke:#F57C00,stroke-width:2px,color:#E65100
    classDef silver fill:#B0BEC5,stroke:#546E7A,stroke-width:2px,color:#263238
    classDef gold fill:#FFF176,stroke:#FBC02D,stroke-width:2px,color:#F57F17
    classDef dq fill:#F8BBD0,stroke:#C2185B,stroke-width:2px,color:#880E4F
    classDef orch fill:#C5E1A5,stroke:#689F38,stroke-width:2px,color:#33691E

    subgraph EX["Extract"]
        API["REST API"]:::extract
        SFTP["Partner SFTP"]:::extract
    end

    subgraph B["Bronze — raw"]
        PY["Python → ADLS JSON"]:::bronze
        ADF1["ADF Copy → Parquet"]:::bronze
    end

    subgraph S["Silver — conformed"]
        SP1["PySpark conform + MERGE"]:::silver
        SP2["PySpark SCD2 dim"]:::silver
    end

    subgraph G["Gold — marts"]
        SQL1["T-SQL MERGE mart"]:::gold
        SQL2["T-SQL dim_date"]:::gold
    end

    subgraph Q["Quality gate"]
        DQSQL["SQL checks"]:::dq
        DQPY["Python checks"]:::dq
    end

    ORCH["ADF master pipeline"]:::orch

    API --> PY --> SP1
    SFTP --> ADF1 --> SP1
    SP1 --> SP2 --> DQSQL --> DQPY --> SQL1
    SQL2 -.-> SQL1
    ORCH -.-> ADF1 & SP1 & SQL1
```

---

## 2. Step-by-step — language and runtime

```mermaid
sequenceDiagram
    autonumber
    participant ADF as Azure Data Factory
    participant PY as Python ingest
    participant SP as PySpark Fabric
    participant SQL as Fabric Warehouse
    participant DQ as DQ gate

    Note over PY,ADF: Night batch T+1
    PY->>ADF: Bronze files landed
    ADF->>SP: Trigger notebook conform
    SP->>SP: Delta MERGE silver_orders
    SP->>SP: SCD2 dim_customer
    SP->>DQ: Python duplicate/freshness
    DQ->>SQL: SQL gate PASS
    SQL->>SQL: MERGE mart.sales_daily
```

| # | Step | Language | Azure runtime | Sample |
|---|------|----------|---------------|--------|
| 1 | REST extract → Bronze | **Python** | Function / Fabric notebook | `samples/etl/01-ingest/python_rest_to_bronze.py` |
| 2 | SFTP copy → Bronze | **ADF JSON** | Data Factory Copy | `samples/data-factory/pipeline_bronze_ingest.json` |
| 3 | Conform orders | **PySpark** | Fabric / Synapse Spark | `samples/etl/02-bronze-to-silver/pyspark_conform_orders.py` |
| 4 | SCD2 customer | **PySpark** | Fabric / Synapse Spark | `samples/etl/02-bronze-to-silver/pyspark_scd2_customer.py` |
| 5 | Daily sales mart | **T-SQL** | Fabric Warehouse | `samples/etl/03-silver-to-gold/sql_mart_sales_daily.sql` |
| 6 | Date dimension | **T-SQL** | Warehouse DDL | `samples/etl/03-silver-to-gold/sql_dim_date_seed.sql` |
| 7 | Pre-gold DQ | **T-SQL** | Stored procedure | `samples/etl/04-data-quality/sql_dq_gate_checks.sql` |
| 8 | Post-transform DQ | **Python** | Notebook | `samples/etl/04-data-quality/python_dq_orders.py` |
| 9 | Orchestration | **ADF JSON** | Master pipeline | `samples/etl/05-orchestration/adf_master_medallion_pipeline.json` |

---

## 3. Where each language is used (industry norm)

```mermaid
pie showData
    title ETL workload split — Azure lakehouse teams
    "PySpark transforms" : 40
    "SQL marts and dims" : 35
    "Python ingest and DQ" : 15
    "ADF orchestration JSON" : 10
```

| Language | Typical use on Azure | Why |
|----------|---------------------|-----|
| **Python** | API extract, file validation, lightweight DQ, Purview hooks | Rich SDKs (`azure-storage`, `azure-identity`), easy HTTP |
| **PySpark** | Bronze→Silver typing, dedupe, SCD2, large joins | Distributed compute on Fabric / Synapse Spark |
| **T-SQL** | Silver→Gold aggregates, MERGE marts, star schema | Warehouse engine pushdown, BI-friendly |
| **ADF JSON** | Schedule, dependency, Copy activity, invoke notebooks | Native orchestration, no cluster for control plane |

---

## 4. Failure handling

```mermaid
flowchart LR
    classDef ok fill:#C8E6C9,stroke:#43A047,color:#2E7D32
    classDef bad fill:#FFCDD2,stroke:#E53935,color:#C62828

    RUN["Pipeline run"]:::ok
    FAIL["Activity failed"]:::bad
    DLQ["quarantine / etl.dq_failure"]:::bad
    ALERT["Log Analytics alert"]:::bad
    RETRY["ADF retry policy"]:::ok

    RUN -->|error| FAIL
    FAIL --> DLQ --> ALERT
    FAIL --> RETRY --> RUN
```

---

## 5. Folder layout

```
samples/etl/
├── 01-ingest/           Python REST → ADLS Bronze
├── 02-bronze-to-silver/ PySpark conform + SCD2
├── 03-silver-to-gold/   T-SQL marts + dimensions
├── 04-data-quality/     SQL gate + Python checks
└── 05-orchestration/    ADF master pipeline JSON
```

Index: [`samples/etl/README.md`](../samples/etl/README.md)
