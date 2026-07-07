# AI / ML / LLM samples — Azure stack

Production-style examples for adding **ML** and **LLM** workloads on top of the governed Azure data platform.

```mermaid
flowchart LR
    classDef sql fill:#90CAF9,stroke:#1565C0,color:#0D47A1
    classDef spark fill:#FFCCBC,stroke:#E64A19,color:#BF360C
    classDef py fill:#FFE082,stroke:#FFA000,color:#E65100
    classDef aml fill:#C5E1A5,stroke:#689F38,color:#33691E

    F1["01-feature-engineering<br/>SQL customer360"]:::sql
    C1["02-rag-indexing<br/>PySpark corpus prep"]:::spark
    R1["02-rag-indexing<br/>Python vector upsert"]:::py
    M1["03-mlops<br/>Azure ML pipeline"]:::aml

    F1 --> M1
    C1 --> R1
```

| Folder | What it demonstrates |
|--------|----------------------|
| `01-feature-engineering/` | SQL feature tables for churn / CLV / recommendation models |
| `02-rag-indexing/` | PySpark chunking + Python embeddings + AI Search indexing |
| `03-mlops/` | Azure ML batch inference pipeline |

Guide: [`docs/10-ai-ml-llm-platform.md`](../../docs/10-ai-ml-llm-platform.md)
