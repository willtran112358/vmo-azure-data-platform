# 11 — Snowflake integration on Azure

> **Hybrid lakehouse**: Azure handles integration and landing; **Snowflake** serves as the governed analytics warehouse — without duplicating ingest pipelines.

---

## 1. Why Snowflake alongside Azure

| Driver | Azure role | Snowflake role |
|--------|------------|----------------|
| Client already on Snowflake | Ingest, orchestration, IaC | Enterprise DW, BI, data sharing |
| Elastic analytics | ADLS medallion, ADF, Logic Apps | Separate compute warehouses per workload |
| Cross-cloud partners | APIM, Event Grid, Purview | Secure data sharing / marketplace |
| AI / ML features | Azure OpenAI, Azure ML | Snowflake Cortex, feature store (optional) |

---

## 2. Hybrid reference architecture

```mermaid
flowchart TB
    classDef azure fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef lake fill:#E8F5E9,stroke:#388E3C,stroke-width:2px,color:#1B5E20
    classDef snow fill:#E1F5FE,stroke:#0288D1,stroke-width:2px,color:#01579B
    classDef gov fill:#F3E5F5,stroke:#7B1FA2,stroke-width:2px,color:#4A148C

    subgraph AZ["Azure — integration plane"]
        ADF["Azure Data Factory"]:::azure
        LA["Logic Apps"]:::azure
        ADLS["ADLS Gen2 medallion"]:::lake
        EG["Event Grid"]:::azure
        PUR["Purview lineage"]:::gov
    end

    subgraph SF["Snowflake — analytics plane"]
        SI["Storage Integration ADLS"]:::snow
        STG["External Stage"]:::snow
        EXT["External Tables Bronze"]:::snow
        PIPE["Snowpipe auto-ingest"]:::snow
        SLV["Silver tables MERGE"]:::snow
        GLD["Gold marts Dynamic Tables"]:::snow
        WH["Virtual Warehouses"]:::snow
    end

    ADF --> ADLS
    LA --> ADLS
    ADLS --> SI --> STG --> EXT
    EG --> PIPE
    EXT --> PIPE --> SLV --> GLD --> WH
    PUR -.-> ADLS
    PUR -.-> SLV
```

---

## 3. Integration patterns

```mermaid
flowchart LR
    classDef p1 fill:#BBDEFB,stroke:#1976D2,color:#0D47A1
    classDef p2 fill:#C8E6C9,stroke:#388E3C,color:#1B5E20
    classDef p3 fill:#FFE0B2,stroke:#F57C00,color:#E65100

    subgraph PAT1["Pattern A — Snowpipe"]
        A1["ADLS file drop"]:::p1
        A2["Event Grid notify"]:::p1
        A3["Snowpipe ingest"]:::p2
    end

    subgraph PAT2["Pattern B — ADF Copy"]
        B1["ADF pipeline"]:::p1
        B2["Copy to Snowflake"]:::p3
    end

    subgraph PAT3["Pattern C — External tables"]
        C1["Query ADLS in place"]:::p2
        C2["CTAS silver"]:::p2
    end

    A1 --> A2 --> A3
    B1 --> B2
    C1 --> C2
```

| Pattern | Latency | Best for | Sample |
|---------|---------|----------|--------|
| **Snowpipe** | Near-real-time | Parquet/JSON landing on ADLS | `samples/snowflake/03-snowpipe/` |
| **ADF Copy** | Batch | Direct table load, legacy SQL sources | `samples/data-factory/pipeline_adf_copy_to_snowflake.json` |
| **External tables** | On query | Explore bronze, zero-copy probe | `samples/snowflake/02-external-tables/` |
| **MERGE / Dynamic Tables** | Scheduled | Silver and gold transforms | `samples/snowflake/04-transform/` |

---

## 4. End-to-end sequence — Snowpipe from ADLS

```mermaid
sequenceDiagram
    autonumber
    participant ADF as Azure Data Factory
    participant ADLS as ADLS Gen2 Bronze
    participant EG as Event Grid
    participant SF as Snowflake
    participant WH as Warehouse

    ADF->>ADLS: Write parquet orders
    ADLS->>EG: Blob created event
    EG->>SF: Snowpipe notification
    SF->>SF: COPY INTO bronze.orders_raw
    SF->>WH: MERGE silver.orders
    WH->>WH: Refresh gold mart
```

---

## 5. Medallion mapping — Azure ADLS to Snowflake

```mermaid
flowchart LR
    classDef b fill:#FFECB3,stroke:#FF8F00,color:#E65100
    classDef s fill:#B0BEC5,stroke:#546E8A,color:#263238
    classDef g fill:#FFF176,stroke:#FBC02D,color:#F57F17

    AB["adls/bronze/orders"]:::b
    AS["snowflake.bronze.orders_raw"]:::b
    SS["snowflake.silver.orders"]:::s
    SG["snowflake.gold.sales_daily"]:::g

    AB -->|Snowpipe| AS -->|MERGE| SS -->|Dynamic Table| SG
```

| Layer | ADLS path | Snowflake object |
|-------|-----------|------------------|
| Bronze | `abfss://bronze@stdtxdp/orders/` | `bronze.orders_raw` (Snowpipe target) |
| Silver | — (transform in Snowflake) | `silver.orders` (typed, deduped) |
| Gold | optional export back to ADLS | `gold.sales_daily` |

---

## 6. Security and governance

```mermaid
flowchart TB
    classDef sec fill:#FFCDD2,stroke:#E53935,color:#C62828
    classDef ok fill:#C8E6C9,stroke:#43A047,color:#2E7D32

    MI["Azure managed identity"]:::ok
    KV["Key Vault secrets"]:::ok
    SI["Snowflake Storage Integration"]:::ok
    SAS["SAS token rotation"]:::sec
    RBAC["Snowflake RBAC roles"]:::ok
    MASK["Dynamic masking PII"]:::ok

    MI --> SI
    KV --> SAS
    SI --> ADLS[(ADLS Gen2)]
    RBAC --> MASK
```

| Control | Implementation |
|---------|----------------|
| ADLS access | Storage Integration + scoped SAS in Key Vault |
| Network | Private Link (Azure) + Snowflake privatelink where required |
| Secrets | Snowflake external secrets integration with Azure Key Vault |
| Lineage | Purview registers ADLS paths; Snowflake ACCESS_HISTORY for queries |
| GDPR | Same erasure workflow — purge ADLS + `DELETE`/`MERGE` in Snowflake |

---

## 7. Code samples index

```
samples/snowflake/
├── 01-storage-integration/   CREATE STORAGE INTEGRATION + external stage
├── 02-external-tables/       External table on ADLS parquet
├── 03-snowpipe/              Pipe + notification integration
├── 04-transform/             MERGE silver, gold mart SQL
└── 05-python/                snowflake-connector-python load helper
```

Guide index: [`samples/snowflake/README.md`](../samples/snowflake/README.md)
