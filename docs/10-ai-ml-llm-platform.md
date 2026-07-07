# 10 — AI, ML and LLM platform on Azure

> Extend the same governed Azure data platform to support **predictive ML**, **RAG**, and **LLM-powered applications**.

---

## 1. Reference architecture

```mermaid
flowchart TB
    classDef data fill:#E8F5E9,stroke:#388E3C,stroke-width:2px,color:#1B5E20
    classDef ml fill:#EDE7F6,stroke:#5E35B1,stroke-width:2px,color:#311B92
    classDef llm fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef gov fill:#E0F7FA,stroke:#00838F,stroke-width:2px,color:#006064

    BRZ["Bronze / Silver / Gold"]:::data
    FEAT["Customer 360 feature tables"]:::data
    CORPUS["Chunked knowledge corpus"]:::data
    AML["Azure ML<br/>training + batch inference"]:::ml
    REG["ML model registry"]:::ml
    SEARCH["Azure AI Search<br/>vector index"]:::llm
    AOAI["Azure OpenAI"]:::llm
    APIM["APIM / application APIs"]:::llm
    PUR["Purview + Key Vault"]:::gov

    BRZ --> FEAT --> AML --> REG --> APIM
    BRZ --> CORPUS --> SEARCH --> AOAI --> APIM
    PUR -.-> FEAT
    PUR -.-> CORPUS
```

---

## 2. Workload split

| Workload | Azure services | Code pattern |
|----------|----------------|--------------|
| Predictive ML | Fabric, Azure ML, Warehouse | SQL features + batch inference |
| RAG | PySpark, Azure OpenAI, AI Search | Chunk, embed, upsert vector docs |
| LLM API | APIM, Azure OpenAI, AI Search | Retrieval + prompt + response guardrails |
| Governance | Purview, Key Vault, Log Analytics | Classification, lineage, secrets, audit |

---

## 3. AI data flow

```mermaid
sequenceDiagram
    autonumber
    participant ETL as ETL platform
    participant SQL as Gold feature SQL
    participant SP as PySpark corpus prep
    participant AML as Azure ML
    participant IDX as AI Search
    participant GPT as Azure OpenAI

    ETL->>SQL: Refresh gold marts
    SQL->>AML: Publish feature tables
    ETL->>SP: Export governed documents
    SP->>IDX: Upsert chunked text + metadata
    AML->>AML: Train / batch score
    IDX->>GPT: Retrieval context
```

---

## 4. Samples in repo

| Sample | Purpose |
|--------|---------|
| `samples/ai/01-feature-engineering/sql_gold_customer360_features.sql` | Build ML-ready customer features from gold marts |
| `samples/ai/02-rag-indexing/pyspark_prepare_llm_corpus.py` | Prepare governed document chunks in Fabric |
| `samples/ai/02-rag-indexing/python_rag_index_pipeline.py` | Generate embeddings and upsert vector documents |
| `samples/ai/03-mlops/aml_batch_inference_pipeline.yml` | Azure ML batch scoring pipeline |
| `samples/ai/README.md` | Visual index for all AI samples |

---

## 5. Design guardrails

| Concern | Recommendation |
|---------|----------------|
| Prompt safety | Put APIM in front of LLM apps, add auth, quotas, logging |
| Data leakage | Only index curated Silver / Gold content, never raw Bronze |
| PII | Mask before embedding, tag indexed content in Purview |
| Reproducibility | Version features, prompts, model deployments, and index schema |
| Cost | Batch embeddings, cache chunks, separate AML training from online inference |
