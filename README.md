<h1 align="center">Enterprise Azure Data Platform</h1>

<p align="center">
  <em>Production-ready reference for a digital transformation technology company — Azure integration, lakehouse, Snowflake analytics, governance, and IaC.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Azure-0078D4?style=flat-square&logo=microsoftazure&logoColor=white"/>
  <img src="https://img.shields.io/badge/Logic%20Apps-0062AD?style=flat-square"/>
  <img src="https://img.shields.io/badge/Microsoft%20Fabric-8661C5?style=flat-square"/>
  <img src="https://img.shields.io/badge/Data%20Factory-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/API%20Management-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/Bicep-512BD4?style=flat-square"/>
  <img src="https://img.shields.io/badge/Purview-8661C5?style=flat-square"/>
  <img src="https://img.shields.io/badge/Power%20BI-F2C811?style=flat-square&logo=powerbi&logoColor=black"/>
  <img src="https://img.shields.io/badge/Snowflake-29B5E8?style=flat-square&logo=snowflake&logoColor=white"/>
</p>

---

| | |
|---|---|
| **Region** | Azure Southeast Asia |
| **Stack** | Logic Apps · Event Grid · APIM · ADF · ADLS Gen2 · Fabric · **Snowflake** · Purview · Azure ML · Azure OpenAI · AI Search · Power BI |
| **Patterns** | API · event-driven · scheduled batch · medallion Bronze / Silver / Gold · **Azure + Snowflake hybrid** |
| **Ops** | Bicep IaC · Azure DevOps · App Insights · Log Analytics |

Connects CRM, ERP, partner SFTP, and REST APIs into a **governed lakehouse** with GDPR controls, lineage, automated deployment, and an **AI-ready data layer** for ML and LLM applications.

---

## Platform architecture

```mermaid
flowchart TB
    classDef src fill:#FCE4EC,stroke:#C2185B,stroke-width:2px,color:#880E4F
    classDef edge fill:#FFF3E0,stroke:#EF6C00,stroke-width:2px,color:#E65100
    classDef lake fill:#E8F5E9,stroke:#2E7D32,stroke-width:2px,color:#1B5E20
    classDef fabric fill:#EDE7F6,stroke:#5E35B1,stroke-width:2px,color:#311B92
    classDef serve fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef gov fill:#E0F7FA,stroke:#00838F,stroke-width:2px,color:#006064

    subgraph IN["Sources"]
        CRM["CRM / SaaS"]:::src
        ERP["ERP / SQL"]:::src
        SFTP["Partner SFTP"]:::src
    end

    subgraph INT["Integration layer"]
        APIM["API Management"]:::edge
        LA["Logic Apps"]:::edge
        ADF["Data Factory"]:::edge
        EG["Event Grid"]:::edge
    end

    subgraph DL["ADLS Gen2 — medallion"]
        BRZ["Bronze"]:::lake
        SLV["Silver"]:::lake
        GLD["Gold"]:::lake
        DLQ["Quarantine"]:::lake
    end

    subgraph FB["Microsoft Fabric"]
        LH["Lakehouse"]:::fabric
        WH["Warehouse"]:::fabric
        PBI["Power BI"]:::serve
    end

    subgraph AI["AI / ML"]
        AML["Azure ML"]:::fabric
        AOAI["Azure OpenAI"]:::serve
        AIS["Azure AI Search"]:::serve
    end

    subgraph SF["Snowflake analytics"]
        PIPE["Snowpipe"]:::serve
        SFSLV["Silver / Gold"]:::serve
    end

    subgraph GOV["Governance"]
        PUR["Purview"]:::gov
        KV["Key Vault"]:::gov
        MON["Monitor + Alerts"]:::gov
    end

    CRM --> APIM --> LA
    ERP --> ADF
    SFTP --> ADF
    EG --> LA
    LA --> BRZ
    ADF --> BRZ
    BRZ --> LH --> SLV --> WH --> GLD --> PBI
    GLD --> PIPE --> SFSLV
    BRZ -.-> PIPE
    SLV --> AML
    GLD --> AML
    GLD --> AIS --> AOAI
    LA -.-> DLQ
    ADF -.-> DLQ
    PUR -.-> BRZ & SLV & GLD
    KV -.-> LA & ADF
    MON -.-> LA & ADF
```

→ Full design: [`docs/03-to-be-azure-architecture.md`](docs/03-to-be-azure-architecture.md)

---

## AI / ML / LLM integration

The same Azure platform can support **predictive ML**, **RAG**, and **LLM-powered APIs** without creating a second stack.

```mermaid
flowchart LR
    classDef data fill:#E8F5E9,stroke:#2E7D32,color:#1B5E20
    classDef ml fill:#EDE7F6,stroke:#5E35B1,color:#311B92
    classDef llm fill:#E3F2FD,stroke:#1565C0,color:#0D47A1

    SLV["Silver / Gold data"]:::data
    FEAT["Customer 360 / feature tables"]:::data
    CORPUS["Chunked knowledge corpus"]:::data
    AML2["Azure ML training + batch inference"]:::ml
    IDX["Azure AI Search vector index"]:::llm
    AOAI2["Azure OpenAI"]:::llm
    API["LLM / ML API via APIM"]:::llm

    SLV --> FEAT --> AML2 --> API
    SLV --> CORPUS --> IDX --> AOAI2 --> API
```

| Capability | Azure services | Sample |
|------------|----------------|--------|
| Feature engineering + batch scoring | Fabric, Azure ML, SQL | [`samples/ai/sql_gold_customer360_features.sql`](samples/ai/sql_gold_customer360_features.sql) |
| RAG ingestion and indexing | Python, Azure OpenAI, AI Search | [`samples/ai/python_rag_index_pipeline.py`](samples/ai/python_rag_index_pipeline.py) |
| LLM corpus prep | PySpark on Fabric | [`samples/ai/pyspark_prepare_llm_corpus.py`](samples/ai/pyspark_prepare_llm_corpus.py) |
| ML orchestration | Azure ML pipeline YAML | [`samples/ai/aml_batch_inference_pipeline.yml`](samples/ai/aml_batch_inference_pipeline.yml) |

→ Full guide: [`docs/10-ai-ml-llm-platform.md`](docs/10-ai-ml-llm-platform.md)

---

## Snowflake hybrid integration

Azure lands and orchestrates data; **Snowflake** serves elastic analytics — Snowpipe, external tables, MERGE, Dynamic Tables.

```mermaid
flowchart TB
    classDef az fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef lake fill:#E8F5E9,stroke:#2E7D32,stroke-width:2px,color:#1B5E20
    classDef sf fill:#B3E5FC,stroke:#0288D1,stroke-width:2px,color:#01579B

    ADF2["ADF / Logic Apps"]:::az
    ADLS2["ADLS Gen2 medallion"]:::lake
    EG2["Event Grid"]:::az
    SI2["Storage Integration"]:::sf
    SP2["Snowpipe"]:::sf
    SLV2["Silver MERGE"]:::sf
    GLD2["Gold Dynamic Table"]:::sf

    ADF2 --> ADLS2
    ADLS2 --> SI2 --> SP2
    EG2 --> SP2
    SP2 --> SLV2 --> GLD2
```

```mermaid
flowchart LR
    classDef a fill:#BBDEFB,stroke:#1976D2,color:#0D47A1
    classDef b fill:#81D4FA,stroke:#0288D1,color:#01579B
    classDef c fill:#4FC3F7,stroke:#0277BD,color:#01579B

    P1["Snowpipe<br/>near-real-time"]:::a
    P2["ADF Copy<br/>batch load"]:::a
    P3["External tables<br/>zero-copy"]:::b
    P4["MERGE + Dynamic Tables<br/>silver / gold"]:::c

    P1 --> P4
    P2 --> P4
    P3 --> P4
```

| Pattern | Sample |
|---------|--------|
| Storage Integration + stage | [`samples/snowflake/01-storage-integration/`](samples/snowflake/01-storage-integration/) |
| Snowpipe auto-ingest | [`samples/snowflake/03-snowpipe/snowpipe_orders_autoingest.sql`](samples/snowflake/03-snowpipe/snowpipe_orders_autoingest.sql) |
| Silver / Gold SQL | [`samples/snowflake/04-transform/`](samples/snowflake/04-transform/) |
| ADF Copy to Snowflake | [`samples/data-factory/pipeline_adf_copy_to_snowflake.json`](samples/data-factory/pipeline_adf_copy_to_snowflake.json) |

→ Full guide: [`docs/11-snowflake-integration.md`](docs/11-snowflake-integration.md) · [`samples/snowflake/README.md`](samples/snowflake/README.md)

---

## Data flow

```mermaid
flowchart LR
    classDef b fill:#FFECB3,stroke:#FF8F00,color:#E65100
    classDef s fill:#B0BEC5,stroke:#546E8A,color:#263238
    classDef g fill:#FFF176,stroke:#FBC02D,color:#F57F17

    ING["Ingest<br/>API · Event · Batch"]:::b
    BRZ["Bronze<br/>raw parquet"]:::b
    SLV["Silver<br/>Delta conformed"]:::s
    GLD["Gold<br/>warehouse marts"]:::g
    OUT["Serve<br/>Power BI · APIs"]:::g

    ING --> BRZ --> SLV --> GLD --> OUT
```

| Layer | SLA (target) | Tooling |
|-------|--------------|---------|
| Near-real-time | &lt; 5 min p95 | Logic Apps + Event Grid |
| Batch | T+1 06:00 | ADF watermarked copy |
| Analytics | On refresh | Fabric pipeline → Power BI |

---

## ETL engineering — Python · PySpark · SQL

Industry-standard medallion code on ADF + Fabric + Warehouse.

```mermaid
flowchart TB
    classDef py fill:#FFE082,stroke:#FFA000,color:#E65100
    classDef spark fill:#FFAB91,stroke:#E64A19,color:#BF360C
    classDef sql fill:#90CAF9,stroke:#1565C0,color:#0D47A1
    classDef adf fill:#C5E1A5,stroke:#689F38,color:#33691E

    subgraph E["① Extract → Bronze"]
        P1["Python REST → ADLS"]:::py
        A1["ADF SFTP Copy"]:::adf
    end

    subgraph T["② Bronze → Silver"]
        S1["PySpark conform MERGE"]:::spark
        S2["PySpark SCD2 dim"]:::spark
    end

    subgraph L["③ Silver → Gold"]
        Q1["SQL + Python DQ gate"]:::sql
        G1["T-SQL mart MERGE"]:::sql
    end

    P1 --> S1
    A1 --> S1
    S1 --> S2 --> Q1 --> G1
```

```mermaid
sequenceDiagram
    autonumber
    participant ADF as Data Factory
    participant PY as Python
    participant SP as PySpark
    participant WH as Warehouse SQL

    PY->>ADF: Bronze landed
    ADF->>SP: Notebook conform orders
    SP->>SP: Delta MERGE silver
    SP->>SP: SCD2 customer
    SP->>WH: DQ gate PASS
    WH->>WH: MERGE mart.sales_daily
```

| Step | Lang | Sample |
|------|------|--------|
| REST → Bronze | Python | [`samples/etl/01-ingest/python_rest_to_bronze.py`](samples/etl/01-ingest/python_rest_to_bronze.py) |
| SFTP → Bronze | ADF | [`samples/data-factory/pipeline_bronze_ingest.json`](samples/data-factory/pipeline_bronze_ingest.json) |
| Conform orders | PySpark | [`samples/etl/02-bronze-to-silver/pyspark_conform_orders.py`](samples/etl/02-bronze-to-silver/pyspark_conform_orders.py) |
| SCD2 customer | PySpark | [`samples/etl/02-bronze-to-silver/pyspark_scd2_customer.py`](samples/etl/02-bronze-to-silver/pyspark_scd2_customer.py) |
| Sales mart | T-SQL | [`samples/etl/03-silver-to-gold/sql_mart_sales_daily.sql`](samples/etl/03-silver-to-gold/sql_mart_sales_daily.sql) |
| DQ gate | SQL + Python | [`samples/etl/04-data-quality/`](samples/etl/04-data-quality/) |
| Orchestration | ADF | [`samples/etl/05-orchestration/adf_master_medallion_pipeline.json`](samples/etl/05-orchestration/adf_master_medallion_pipeline.json) |

→ Full guide: [`docs/09-etl-engineering-pipeline.md`](docs/09-etl-engineering-pipeline.md) · [`samples/etl/README.md`](samples/etl/README.md)

---

## Integration patterns

```mermaid
sequenceDiagram
    autonumber
    box rgba(255,243,224,0.5) Event-driven
        participant ADLS as ADLS Bronze
        participant EG as Event Grid
        participant LA as Logic App
    end
    box rgba(227,242,253,0.5) API sync
        participant APIM as APIM
        participant ERP as ERP
    end

    ADLS->>EG: Blob created
    EG->>LA: Trigger
    LA->>ADLS: Promote or quarantine

    Note over APIM,ERP: Scheduled — every 15 min
    LA->>APIM: POST canonical payload
    APIM->>ERP: Authenticated forward
```

| Pattern | Sample |
|---------|--------|
| Event-driven ingest | [`samples/iac/modules/logicapp.bicep`](samples/iac/modules/logicapp.bicep) |
| Scheduled API sync | [`samples/logic-apps/scheduled-crm-erp-sync.json`](samples/logic-apps/scheduled-crm-erp-sync.json) |
| Batch SFTP → Bronze | [`samples/etl/`](samples/etl/) |
| Bronze → Silver → Gold | [`samples/etl/02-bronze-to-silver/`](samples/etl/02-bronze-to-silver/) |

---

## Database & ERD

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER_HEADER : places
    ORDER_HEADER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : includes
    SOURCE_SYSTEM ||--o{ ORDER_HEADER : sources
    CONTROL_WATERMARK ||--o{ PIPELINE_RUN : tracks

    CUSTOMER {
        uuid customer_id PK
        string external_ref
        bit is_deleted
    }
    ORDER_HEADER {
        uuid order_id PK
        decimal order_total
        datetime2 order_ts
    }
    ORDER_LINE {
        uuid order_line_id PK
        int quantity
        decimal line_amount
    }
    PIPELINE_RUN {
        uuid run_id PK
        string status
        string correlation_id
    }
```

```mermaid
flowchart TB
    classDef dim fill:#81D4FA,stroke:#0288D1,color:#01579B
    classDef fact fill:#A5D6A7,stroke:#43A047,color:#1B5E20

    DC[dim_customer]:::dim
    DP[dim_product]:::dim
    DD[dim_date]:::dim
    FS[fact_sales]:::fact

    DC & DP & DD --> FS
```

→ Full ERD + DDL: [`docs/04-database-design-erd.md`](docs/04-database-design-erd.md)

---

## Security & governance

```mermaid
stateDiagram-v2
    [*] --> Ingested
    Ingested --> Classified: Purview scan
    Classified --> Published: Gold mart
    Classified --> Erased: GDPR request
    Erased --> [*]
```

| Control | Implementation |
|---------|------------------|
| AuthN / AuthZ | Entra ID · APIM JWT · managed identity |
| Secrets | Key Vault — no plaintext in pipelines |
| PII | Purview labels · erasure stored procedure |
| Audit | Diagnostic logs → Log Analytics |

→ [`docs/05-data-governance-gdpr.md`](docs/05-data-governance-gdpr.md) · [`samples/governance/`](samples/governance/)

---

## Deploy & operate

```mermaid
flowchart LR
    classDef c fill:#ECEFF1,stroke:#455A64,color:#263238
    classDef p fill:#C8E6C9,stroke:#388E3C,color:#1B5E20
    classDef a fill:#BBDEFB,stroke:#1976D2,color:#0D47A1

    GIT["Git PR"]:::c --> CI["Bicep validate"]:::p
    CI --> DEV["dev"]:::a --> STG["staging"]:::a --> PRD["prod"]:::a
```

```mermaid
xychart-beta
    title "Pipeline success rate % (prod)"
    x-axis ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    y-axis "Success" 95 --> 100
    bar [99.2, 99.8, 99.5, 100, 99.9, 99.7, 99.4]
```

| Artifact | Path |
|----------|------|
| Bicep landing zone | [`samples/iac/main.bicep`](samples/iac/main.bicep) |
| Azure Pipelines | [`samples/devops/azure-pipelines.yml`](samples/devops/azure-pipelines.yml) |
| APIM policy | [`samples/api-management/integration-api-policy.xml`](samples/api-management/integration-api-policy.xml) |
| All samples | [`samples/README.md`](samples/README.md) |

---

## Documentation

| Doc | Topic |
|-----|-------|
| [`docs/01-business-context.md`](docs/01-business-context.md) | Business drivers |
| [`docs/02-as-is-integration-landscape.md`](docs/02-as-is-integration-landscape.md) | Legacy state |
| [`docs/03-to-be-azure-architecture.md`](docs/03-to-be-azure-architecture.md) | Target architecture |
| [`docs/04-database-design-erd.md`](docs/04-database-design-erd.md) | Full ERD |
| [`docs/05-data-governance-gdpr.md`](docs/05-data-governance-gdpr.md) | Governance |
| [`docs/06-cicd-iac-devops.md`](docs/06-cicd-iac-devops.md) | CI/CD |
| [`docs/07-monitoring-reliability.md`](docs/07-monitoring-reliability.md) | Observability |
| [`docs/09-etl-engineering-pipeline.md`](docs/09-etl-engineering-pipeline.md) | **ETL code — Python / PySpark / SQL** |
| [`docs/10-ai-ml-llm-platform.md`](docs/10-ai-ml-llm-platform.md) | **AI / ML / LLM architecture and code** |
| [`docs/11-snowflake-integration.md`](docs/11-snowflake-integration.md) | **Snowflake hybrid — Snowpipe, ADF, medallion** |

---

<p align="center">
  <sub>Digital Transform Tech · Azure Data Platform · MIT License</sub>
</p>
