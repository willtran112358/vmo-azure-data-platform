# 04 — Database design and entity-relationship model

> Canonical **integration metadata + retail domain** model for a composite enterprise client (multi-channel orders).

---

## 1. Schema zones

```mermaid
flowchart LR
    classDef meta fill:#E1BEE7,stroke:#7B1FA2,color:#4A148C
    classDef core fill:#BBDEFB,stroke:#1976D2,color:#0D47A1
    classDef mart fill:#C8E6C9,stroke:#388E3C,color:#1B5E20
    classDef gov fill:#FFE0B2,stroke:#F57C00,color:#E65100

    META["etl control lineage"]:::meta
    CORE["core dimensions facts"]:::core
    MART["mart gold analytics"]:::mart
    GOV["governance privacy"]:::gov

    META --> CORE --> MART
    GOV -.-> CORE
```

---

## 2. Full ERD

```mermaid
erDiagram
    CONTROL_WATERMARK {
        string pipeline_name PK
        datetime2 last_watermark
        string updated_by
        datetime2 updated_at
    }

    PIPELINE_RUN {
        uuid run_id PK
        string pipeline_name FK
        string status
        datetime2 started_at
        datetime2 ended_at
        int rows_read
        int rows_written
        string correlation_id
    }

    SOURCE_SYSTEM {
        string system_code PK
        string system_name
        string connection_type
        bit is_pii_source
    }

    INTEGRATION_ENDPOINT {
        uuid endpoint_id PK
        string system_code FK
        string direction
        string protocol
        string apim_path
    }

    CUSTOMER {
        uuid customer_id PK
        string external_ref
        string email
        string phone
        string full_name
        string country_code
        bit is_deleted
        datetime2 deleted_at
    }

    PRODUCT {
        uuid product_id PK
        string sku
        string product_name
        string category
        decimal unit_price
    }

    ORDER_HEADER {
        uuid order_id PK
        uuid customer_id FK
        string source_system FK
        string currency
        decimal order_total
        string status
        datetime2 order_ts
        datetime2 ingested_at
    }

    ORDER_LINE {
        uuid order_line_id PK
        uuid order_id FK
        uuid product_id FK
        int quantity
        decimal line_amount
    }

    DLQ_MESSAGE {
        uuid message_id PK
        string pipeline_name
        string payload_json
        string error_code
        datetime2 failed_at
        datetime2 replayed_at
    }

    PRIVACY_ERASURE_LOG {
        uuid log_id PK
        uuid subject_id
        string table_name
        string action
        datetime2 requested_at
    }

    DATA_ASSET {
        uuid asset_id PK
        string qualified_name
        string layer
        string purview_guid
    }

    LINEAGE_EDGE {
        uuid edge_id PK
        uuid source_asset_id FK
        uuid target_asset_id FK
        string process_name
    }

    SALES_DAILY {
        date report_date PK
        string region
        string category
        decimal gross_revenue
        int order_count
    }

    SOURCE_SYSTEM ||--o{ INTEGRATION_ENDPOINT : exposes
    SOURCE_SYSTEM ||--o{ ORDER_HEADER : originates
    CUSTOMER ||--o{ ORDER_HEADER : places
    ORDER_HEADER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : sold_as
    CONTROL_WATERMARK ||--o{ PIPELINE_RUN : tracks
    DATA_ASSET ||--o{ LINEAGE_EDGE : source
    DATA_ASSET ||--o{ LINEAGE_EDGE : target
    CUSTOMER ||--o{ PRIVACY_ERASURE_LOG : subject
```

---

## 3. Medallion physical mapping

```mermaid
flowchart TB
    classDef bronze fill:#FFECB3,stroke:#FFA000,color:#FF6F00
    classDef silver fill:#B0BEC5,stroke:#546E7A,color:#263238
    classDef gold fill:#FFF176,stroke:#FBC02D,color:#F57F17

    B1["adls bronze orders parquet"]:::bronze
    B2["adls bronze customers parquet"]:::bronze
    S1["fabric lakehouse silver_orders"]:::silver
    S2["fabric lakehouse silver_customers"]:::silver
    G1["fabric warehouse mart_sales_daily"]:::gold
    G2["powerbi SemanticModel Sales"]:::gold

    B1 --> S1 --> G1 --> G2
    B2 --> S2 --> G1
```

---

## 4. Power BI star schema

```mermaid
flowchart TB
    classDef dim fill:#81D4FA,stroke:#0288D1,color:#01579B
    classDef fact fill:#A5D6A7,stroke:#43A047,color:#1B5E20

    DC[dim_customer]:::dim
    DP[dim_product]:::dim
    DD[dim_date]:::dim
    DR[dim_region]:::dim
    FS[fact_sales]:::fact

    DC --> FS
    DP --> FS
    DD --> FS
    DR --> FS
```

---

## 5. DDL excerpt

```sql
CREATE SCHEMA etl;
CREATE SCHEMA core;
CREATE SCHEMA mart;
CREATE SCHEMA governance;

CREATE TABLE etl.control_watermark (
    pipeline_name   NVARCHAR(128) NOT NULL PRIMARY KEY,
    last_watermark  DATETIME2(3)  NOT NULL,
    updated_by      NVARCHAR(128) NOT NULL,
    updated_at      DATETIME2(3)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE core.dim_customer (
    customer_id     UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
    external_ref    NVARCHAR(64)     NOT NULL,
    email           NVARCHAR(256)    NULL,
    is_deleted      BIT              NOT NULL DEFAULT 0,
    deleted_at      DATETIME2(3)     NULL,
    CONSTRAINT UQ_dim_customer_ext UNIQUE (external_ref)
);
```
