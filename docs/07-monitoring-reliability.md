# 07 — Monitoring, reliability and troubleshooting

---

## 1. Observability stack

```mermaid
flowchart TB
    classDef app fill:#FFE082,stroke:#FFA000,color:#FF6F00
    classDef obs fill:#80DEEA,stroke:#00838F,color:#006064
    classDef act fill:#EF9A9A,stroke:#C62828,color:#B71C1C

    LA["Logic Apps"]:::app
    ADF["Data Factory"]:::app
    APIM["API Management"]:::app
    FAB["Fabric pipelines"]:::app

    AI["Application Insights"]:::obs
    LA_WS["Log Analytics workspace"]:::obs
    AG["Azure Monitor alerts"]:::obs
    PD["PagerDuty / Teams"]:::act

    LA --> AI
    ADF --> LA_WS
    APIM --> LA_WS
    FAB --> LA_WS
    AI --> AG
    LA_WS --> AG
    AG --> PD
```

---

## 2. Golden signals for integrations

| Signal | Metric | Alert threshold |
|--------|--------|-----------------|
| **Latency** | Logic App run duration p95 | > 120s |
| **Traffic** | APIM requests/min | Anomaly drop 50% |
| **Errors** | ADF activity failures | > 3 in 1h |
| **Saturation** | ADLS throttling 503 | Any occurrence |

---

## 3. DLQ replay pattern

```mermaid
flowchart LR
    classDef bad fill:#FFCDD2,stroke:#E53935,color:#C62828
    classDef fix fill:#C8E6C9,stroke:#43A047,color:#2E7D32

    FAIL["Pipeline failure"]:::bad
    DLQ["quarantine container"]:::bad
    TICKET["ServiceNow ticket"]:::bad
    FIX["Engineer fixes schema"]:::fix
    REPLAY["Replay Logic App"]:::fix
    SILVER["silver layer"]:::fix

    FAIL --> DLQ --> TICKET --> FIX --> REPLAY --> SILVER
```

---

## 4. Sample KQL — failed Logic App runs (last 24h)

```kusto
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.LOGIC"
| where Category == "WorkflowRuntime"
| where status_s == "Failed"
| summarize count() by bin(TimeGenerated, 1h), workflowName_s
| render timechart
```
