# 03 — To-be Azure architecture

> Target **event-driven + batch** integration platform on Azure, deployable per client via Bicep modules and Azure DevOps.

---

## 1. Design principles

| # | Principle | Implementation |
|---|-----------|----------------|
| 1 | **API-first** | APIM as single northbound gateway |
| 2 | **Event-driven where possible** | Event Grid + Logic Apps for near-real-time |
| 3 | **Medallion lakehouse** | Bronze, Silver, Gold on ADLS + Fabric |
| 4 | **Security by default** | MI, Key Vault, private endpoints, JWT |
| 5 | **Everything as code** | Bicep, ADF JSON, pipeline YAML |
| 6 | **Observable** | App Insights, Log Analytics, alerts |
| 7 | **GDPR-ready** | Classification, retention, erasure workflows |
| 8 | **AI-ready by design** | Gold marts, feature tables, vector indexes, ML/LLM serving |

---

## 2. Full platform architecture

```mermaid
flowchart TB
    classDef src fill:#FCE4EC,stroke:#AD1457,stroke-width:2px,color:#880E4F
    classDef ingest fill:#FFF3E0,stroke:#EF6C00,stroke-width:2px,color:#E65100
    classDef store fill:#E8F5E9,stroke:#388E3C,stroke-width:2px,color:#1B5E20
    classDef proc fill:#EDE7F6,stroke:#5E35B1,stroke-width:2px,color:#311B92
    classDef serve fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef sec fill:#E0F7FA,stroke:#00838F,stroke-width:2px,color:#006064
    classDef gov fill:#F3E5F5,stroke:#7B1FA2,stroke-width:2px,color:#4A148C

    subgraph SOURCES["Client source systems"]
        CRM["CRM SaaS APIs"]:::src
        ERP["ERP SQL"]:::src
        SFTP["Partner SFTP"]:::src
        EVT["Domain events"]:::src
    end

    subgraph EDGE["Integration edge"]
        APIM["API Management OAuth2"]:::sec
        LA_EVT["Logic Apps event-driven"]:::ingest
        LA_SCHED["Logic Apps scheduled"]:::ingest
        ADF["Azure Data Factory batch"]:::ingest
    end

    subgraph LAKE["Azure Data Lake Storage Gen2"]
        BRZ["Bronze raw"]:::store
        SLV["Silver conformed"]:::store
        GLD["Gold marts"]:::store
        DLQ["Quarantine DLQ"]:::store
    end

    subgraph FABRIC["Microsoft Fabric"]
        LH["Lakehouse"]:::proc
        WH["Warehouse"]:::proc
        NB["Notebooks Pipelines"]:::proc
        PBI["Power BI semantic model"]:::serve
    end

    subgraph AI["AI / ML serving"]
        AML["Azure ML training batch inference"]:::proc
        SEARCH["Azure AI Search vector index"]:::serve
        AOAI["Azure OpenAI"]:::serve
        APP["Copilot API app"]:::serve
    end

    subgraph GOV["Governance ops"]
        PUR["Microsoft Purview"]:::gov
        KV["Key Vault"]:::sec
        MON["App Insights Log Analytics"]:::gov
    end

    CRM --> APIM --> LA_EVT
    ERP --> ADF
    SFTP --> ADF
    EVT --> LA_EVT

    LA_EVT --> BRZ
    LA_SCHED --> BRZ
    ADF --> BRZ
    BRZ --> NB --> SLV
    SLV --> LH
    SLV --> WH --> GLD
    GLD --> PBI
    SLV --> AML
    GLD --> AML
    GLD --> SEARCH --> AOAI --> APP

    LA_EVT -.-> DLQ
    ADF -.-> DLQ

    PUR -.-> BRZ
    PUR -.-> SLV
    PUR -.-> GLD
    KV -.-> LA_EVT
    MON -.-> LA_EVT
```

---

## 3. AI / ML / LLM extension

```mermaid
flowchart TB
    classDef data fill:#E8F5E9,stroke:#388E3C,stroke-width:2px,color:#1B5E20
    classDef ml fill:#EDE7F6,stroke:#5E35B1,stroke-width:2px,color:#311B92
    classDef llm fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1

    GOLD["Gold marts"]:::data
    FEAT["Feature tables"]:::data
    CORPUS["RAG corpus<br/>chunked docs"]:::data
    AMLF["Azure ML feature / training"]:::ml
    BATCH["Batch inference"]:::ml
    INDEX["AI Search vector index"]:::llm
    GPT["Azure OpenAI"]:::llm
    APPS["Internal copilots / scoring APIs"]:::llm

    GOLD --> FEAT --> AMLF --> BATCH --> APPS
    GOLD --> CORPUS --> INDEX --> GPT --> APPS
```

| Workload | Recommended Azure pattern | Data dependency |
|----------|---------------------------|-----------------|
| Predictive ML | Fabric notebooks + Azure ML jobs | Gold feature tables |
| RAG / enterprise search | PySpark chunking + AI Search + Azure OpenAI | Curated documents in Silver / Gold |
| Agent / copilot API | APIM + Azure OpenAI + Search | Vector index + governed source docs |

---

## 4. Integration pattern matrix

| Pattern | When to use | Azure services | Sample in repo |
|---------|-------------|----------------|----------------|
| API-based | SaaS with REST | APIM, Logic Apps | `samples/api-management/` |
| Event-driven | File drops, events | Event Grid, Logic Apps | `samples/iac/modules/logicapp.bicep` |
| Scheduled batch | Large ERP extracts | ADF, Fabric | `samples/data-factory/` |

```mermaid
flowchart LR
    classDef api fill:#BBDEFB,stroke:#1976D2,color:#0D47A1
    classDef event fill:#C8E6C9,stroke:#388E3C,color:#1B5E20
    classDef batch fill:#FFE0B2,stroke:#F57C00,color:#E65100

    A1["APIM Logic App"]:::api
    E1["Event Grid blob"]:::event
    B1["ADF nightly SFTP"]:::batch
    LAKE[(ADLS Gen2)]

    A1 --> LAKE
    E1 --> LAKE
    B1 --> LAKE
```

---

## 5. CI/CD deployment flow

```mermaid
sequenceDiagram
    autonumber
    participant Dev as VMO Engineer
    participant GH as Git repo
    participant ADO as Azure DevOps
    participant AZ as Azure RG

    Dev->>GH: PR Bicep ADF Logic App
    GH->>ADO: Trigger pipeline
    ADO->>ADO: bicep build what-if
    ADO->>AZ: Deploy dev
    Dev->>ADO: Promote staging
    ADO->>AZ: Deploy prod
```

See [`06-cicd-iac-devops.md`](06-cicd-iac-devops.md).
