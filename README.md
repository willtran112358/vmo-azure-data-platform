<h1 align="center">VMO — Azure Data & Integration Platform</h1>

<p align="center">
  <em>A reference solution for VMO (Vietnam IT outsourcing): scalable Azure integration pipelines, Microsoft Fabric lakehouse, governance, and engineering samples — aligned to the Azure Data Engineer / Integration JD.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Azure-Logic%20Apps-0078D4?style=flat-square&logo=microsoftazure"/>
  <img src="https://img.shields.io/badge/Microsoft-Fabric-8661C5?style=flat-square"/>
  <img src="https://img.shields.io/badge/Data-Factory-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/API-Management-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/IaC-Bicep-512BD4?style=flat-square"/>
  <img src="https://img.shields.io/badge/CI%2FCD-Azure%20DevOps-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/Governance-Purview-8661C5?style=flat-square"/>
  <img src="https://img.shields.io/badge/BI-Power%20BI-F2C811?style=flat-square&logo=powerbi"/>
</p>

---

> **What this repo is.** An educational, end-to-end **Azure data & integration platform blueprint** for engagements delivered by **VMO** — from business case and solution design (with rich Mermaid diagrams), through **database ERD**, to **runnable engineering samples** (Bicep, Logic Apps, ADF, Fabric, APIM, DevOps).
>
> **What this repo is not.** No confidential client data, production credentials, or proprietary VMO internals. All schemas, volumes, and client names are **composite and illustrative**.

| Meta | Value |
|------|-------|
| **Company** | VMO — Vietnam-based IT outsourcing & cloud delivery |
| **Engagement shape** | Multi-system integration (CRM, ERP, SFTP, APIs) → governed lakehouse |
| **Cloud** | **Microsoft Azure** — Southeast Asia region |
| **Core stack** | Logic Apps · Event Grid · APIM · ADF · ADLS Gen2 · Fabric · Purview · Power BI |
| **Patterns** | API-based · event-driven · scheduled batch · medallion Bronze/Silver/Gold |
| **Compliance** | GDPR-ready — classification, erasure, audit |
| **Certs aligned** | DP-203 · DP-600 · AZ-900 · DP-900 |

---

## Table of contents

1. [JD scope at a glance](#1-jd-scope-at-a-glance)
2. [Business context](#2-business-context)
3. [As-is vs to-be](#3-as-is-vs-to-be)
4. [Solution design — Azure platform](#4-solution-design--azure-platform)
5. [Database design & ERD](#5-database-design--erd)
6. [Integration patterns](#6-integration-patterns)
7. [Governance & GDPR](#7-governance--gdpr)
8. [Engineering code samples](#8-engineering-code-samples)
9. [CI/CD & IaC](#9-cicd--iac)
10. [Monitoring & reliability](#10-monitoring--reliability)
11. [Repo map](#11-repo-map)

---

## 1. JD scope at a glance

```mermaid
mindmap
  root((VMO Azure JD))
    Integration Pipelines
      Logic Apps
      Azure Storage
      API Management
      Microsoft Fabric
    Workflow Types
      REST APIs
      Event-driven
      Scheduled
    Non-Functional
      Secure
      Scalable
      Highly available
      GDPR
    DevOps
      Azure DevOps
      Bicep ARM Terraform
    Plus
      Purview
      Power BI
      DP-203 DP-600
```

| JD requirement | How this repo addresses it |
|----------------|---------------------------|
| Scalable integration pipelines | Medallion ADLS + ADF + Logic Apps + Fabric |
| API / event / scheduled workflows | Three pattern samples with diagrams |
| Secure, compliant (GDPR) | APIM JWT, Key Vault, erasure SQL, Purview |
| CI/CD + IaC | Bicep modules + Azure Pipelines YAML |
| Data modelling & governance | Full ERD + star schema for Power BI |
| Mentoring & documentation | 8 design docs + visual architecture |

---

## 2. Business context

VMO delivers integration and data platforms for **global enterprise clients**. Each engagement shares the same needs: connect disparate systems, land data reliably, govern PII, and hand over operable CI/CD.

```mermaid
flowchart TB
    classDef pain fill:#FFCDD2,stroke:#E53935,color:#C62828
    classDef gain fill:#C8E6C9,stroke:#43A047,color:#2E7D32

    P1["Point-to-point scripts"]:::pain
    P2["No lineage or DQ"]:::pain
    P3["Secret sprawl on VMs"]:::pain

    G1["Reusable landing zone"]:::gain
    G2["Purview catalog + ERD"]:::gain
    G3["Managed identity + KV"]:::gain

    P1 --> G1
    P2 --> G2
    P3 --> G3
```

Full narrative: [`docs/01-business-context.md`](docs/01-business-context.md)

---

## 3. As-is vs to-be

```mermaid
flowchart LR
    classDef bad fill:#FFEBEE,stroke:#C62828,color:#B71C1C
    classDef good fill:#E8F5E9,stroke:#388E3C,color:#1B5E20

    subgraph ASIS["As-is typical client"]
        A1["SFTP cron VM"]:::bad
        A2["Email CSV to Excel"]:::bad
        A3["Custom point-to-point"]:::bad
    end

    subgraph TOBE["To-be VMO Azure platform"]
        T1["APIM + Logic Apps"]:::good
        T2["ADF + Fabric medallion"]:::good
        T3["Purview + Power BI"]:::good
    end

    ASIS -->|"VMO migration"| TOBE
```

| Dimension | As-is | To-be |
|-----------|-------|-------|
| Sync latency | 4–8 hours (nightly FTP) | Minutes (event) / T+1 (batch) |
| Failure handling | Log file on VM | DLQ + alert + replay |
| Security | Flat credentials | MI, Key Vault, private endpoints |
| Deploy | Manual copy | Bicep + Azure DevOps |

Details: [`docs/02-as-is-integration-landscape.md`](docs/02-as-is-integration-landscape.md)

---

## 4. Solution design — Azure platform

### 4.1 High-level architecture

```mermaid
flowchart TB
    classDef src fill:#F8BBD0,stroke:#C2185B,stroke-width:2px,color:#880E4F
    classDef edge fill:#FFE0B2,stroke:#F57C00,stroke-width:2px,color:#E65100
    classDef lake fill:#C8E6C9,stroke:#388E3C,stroke-width:2px,color:#1B5E20
    classDef fabric fill:#D1C4E9,stroke:#5E35B1,stroke-width:2px,color:#311B92
    classDef consume fill:#BBDEFB,stroke:#1976D2,stroke-width:2px,color:#0D47A1

    CRM["CRM API"]:::src
    ERP["ERP SQL"]:::src
    SFTP["Partner SFTP"]:::src

    APIM["API Management"]:::edge
    LA["Logic Apps"]:::edge
    ADF["Data Factory"]:::edge
    EG["Event Grid"]:::edge

    BRZ["Bronze ADLS"]:::lake
    SLV["Silver ADLS"]:::lake
    GLD["Gold ADLS"]:::lake

    LH["Fabric Lakehouse"]:::fabric
    WH["Fabric Warehouse"]:::fabric
    PBI["Power BI"]:::consume

    CRM --> APIM --> LA
    SFTP --> ADF
    ERP --> ADF
    EG --> LA
    LA --> BRZ
    ADF --> BRZ
    BRZ --> LH --> SLV
    SLV --> WH --> GLD
    GLD --> PBI
```

### 4.2 Azure service map

```mermaid
flowchart LR
    classDef int fill:#FFF9C4,stroke:#FBC02D,color:#F57F17
    classDef data fill:#B2DFDB,stroke:#00897B,color:#004D40
    classDef gov fill:#E1BEE7,stroke:#8E24AA,color:#4A148C

    LA2["Logic Apps"]:::int
    APIM2["APIM"]:::int
    ADF2["ADF"]:::int
    ADLS["ADLS Gen2"]:::data
    FAB2["Fabric"]:::data
    SYN["Synapse optional"]:::data
    PUR2["Purview"]:::gov
    KV2["Key Vault"]:::gov

    LA2 --> ADLS
    ADF2 --> ADLS
    ADLS --> FAB2
    FAB2 --> SYN
    PUR2 -.-> ADLS
    KV2 -.-> LA2
```

Full design: [`docs/03-to-be-azure-architecture.md`](docs/03-to-be-azure-architecture.md)

---

## 5. Database design & ERD

Canonical model covering **ETL control**, **integration metadata**, **retail domain**, **DLQ**, **privacy**, and **gold marts**.

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER_HEADER : places
    ORDER_HEADER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : includes
    SOURCE_SYSTEM ||--o{ ORDER_HEADER : sources
    CONTROL_WATERMARK ||--o{ PIPELINE_RUN : tracks
    CUSTOMER ||--o{ PRIVACY_ERASURE_LOG : subject

    CUSTOMER {
        uuid customer_id PK
        string external_ref
        string email
        bit is_deleted
    }
    ORDER_HEADER {
        uuid order_id PK
        uuid customer_id FK
        decimal order_total
        datetime2 order_ts
    }
    ORDER_LINE {
        uuid order_line_id PK
        uuid order_id FK
        uuid product_id FK
        int quantity
    }
    PIPELINE_RUN {
        uuid run_id PK
        string status
        string correlation_id
    }
```

Medallion mapping:

```mermaid
flowchart LR
    classDef b fill:#FFECB3,stroke:#FF8F00,color:#E65100
    classDef s fill:#CFD8DC,stroke:#607D8B,color:#37474F
    classDef g fill:#FFF59D,stroke:#FBC02D,color:#F9A825

    bronze["Bronze parquet"]:::b
    silver["Silver Delta"]:::s
    gold["Gold warehouse"]:::g

    bronze -->|Fabric notebook| silver -->|pipeline| gold
```

Complete ERD + DDL: [`docs/04-database-design-erd.md`](docs/04-database-design-erd.md)

---

## 6. Integration patterns

### 6.1 Scheduled CRM → ERP (Logic App)

```mermaid
sequenceDiagram
    autonumber
    participant T as Recurrence trigger
    participant CRM as CRM OAuth API
    participant LA as Logic App
    participant APIM as API Management
    participant ERP as ERP backend

    T->>LA: Every 15 min
    LA->>CRM: GET token + orders
    loop Each order
        LA->>LA: Map canonical JSON
        LA->>APIM: POST with subscription key
        APIM->>ERP: Forward authenticated
    end
```

Sample: [`samples/logic-apps/scheduled-crm-erp-sync.json`](samples/logic-apps/scheduled-crm-erp-sync.json)

### 6.2 Event-driven blob ingest

```mermaid
sequenceDiagram
    participant Partner as Partner upload
    participant ADLS as ADLS Bronze
    participant EG as Event Grid
    participant LA as Logic App
    participant SLV as Silver container

    Partner->>ADLS: Put file
    ADLS->>EG: Blob created
    EG->>LA: Trigger
    alt Schema valid
        LA->>SLV: Copy file
    else Invalid
        LA->>ADLS: Move to quarantine
    end
```

Sample: [`samples/iac/modules/logicapp.bicep`](samples/iac/modules/logicapp.bicep)

### 6.3 Batch SFTP → Bronze (ADF)

```mermaid
flowchart LR
    classDef adf fill:#FFE082,stroke:#FFA000,color:#E65100
    classDef sql fill:#90CAF9,stroke:#1E88E5,color:#0D47A1

    W["Watermark lookup"]:::sql
    C["Copy SFTP to Parquet"]:::adf
    U["Update watermark"]:::sql

    W --> C --> U
```

Sample: [`samples/data-factory/pipeline_bronze_ingest.json`](samples/data-factory/pipeline_bronze_ingest.json)

---

## 7. Governance & GDPR

```mermaid
stateDiagram-v2
    [*] --> Ingested
    Ingested --> Classified: Purview scan
    Classified --> Consumed: Power BI
    Classified --> Erasure: Subject request
    Erasure --> Redacted: SQL + ADLS purge
    Redacted --> [*]
```

Details: [`docs/05-data-governance-gdpr.md`](docs/05-data-governance-gdpr.md) · [`samples/governance/`](samples/governance/)

---

## 8. Engineering code samples

| Sample | Path | JD skill |
|--------|------|----------|
| Bicep landing zone | [`samples/iac/main.bicep`](samples/iac/main.bicep) | IaC, Storage, Logic App |
| Scheduled integration | [`samples/logic-apps/`](samples/logic-apps/) | Logic Apps, REST OAuth |
| ADF batch ingest | [`samples/data-factory/`](samples/data-factory/) | ADF, watermarks |
| Fabric transform | [`samples/fabric/bronze_to_silver_orders.py`](samples/fabric/bronze_to_silver_orders.py) | Fabric, PySpark |
| APIM policy | [`samples/api-management/`](samples/api-management/) | JWT, rate limit |
| GDPR erasure | [`samples/governance/gdpr_subject_erasure.sql`](samples/governance/gdpr_subject_erasure.sql) | Compliance |
| Purview lineage stub | [`samples/governance/purview_lineage_register.py`](samples/governance/purview_lineage_register.py) | Catalog |

Index: [`samples/README.md`](samples/README.md)

---

## 9. CI/CD & IaC

```mermaid
flowchart LR
    classDef git fill:#F0F0F0,stroke:#424242,color:#212121
    classDef ado fill:#C5E1A5,stroke:#689F38,color:#33691E
    classDef az fill:#BBDEFB,stroke:#1976D2,color:#0D47A1

    PR["Git PR"]:::git
    VAL["Validate Bicep what-if"]:::ado
    DEV["Deploy dev"]:::az
    STG["Deploy staging"]:::az
    PRD["Deploy prod"]:::az

    PR --> VAL --> DEV --> STG --> PRD
```

Pipeline: [`samples/devops/azure-pipelines.yml`](samples/devops/azure-pipelines.yml) · Doc: [`docs/06-cicd-iac-devops.md`](docs/06-cicd-iac-devops.md)

---

## 10. Monitoring & reliability

```mermaid
xychart-beta
    title "Illustrative pipeline success rate %"
    x-axis ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    y-axis "Success %" 95 --> 100
    bar [99.2, 99.8, 99.5, 100, 99.9, 99.7, 99.4]
```

Doc: [`docs/07-monitoring-reliability.md`](docs/07-monitoring-reliability.md)

---

## 11. Repo map

```
vmo-azure-data-platform/
├── README.md                          ← you are here
├── docs/
│   ├── 01-business-context.md
│   ├── 02-as-is-integration-landscape.md
│   ├── 03-to-be-azure-architecture.md
│   ├── 04-database-design-erd.md        ← full ERD
│   ├── 05-data-governance-gdpr.md
│   ├── 06-cicd-iac-devops.md
│   ├── 07-monitoring-reliability.md
│   └── 08-team-role-mapping.md
└── samples/
    ├── iac/          Bicep modules
    ├── logic-apps/   Workflow JSON
    ├── data-factory/ ADF pipelines
    ├── fabric/       Notebook
    ├── api-management/
    ├── governance/
    └── devops/       Azure Pipelines
```

---

## License

MIT — educational use only. VMO name used descriptively; not an official VMO repository.
