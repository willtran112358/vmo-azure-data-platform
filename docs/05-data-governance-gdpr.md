# 05 — Data governance and GDPR

---

## 1. Governance operating model

```mermaid
flowchart TB
    classDef people fill:#F8BBD0,stroke:#C2185B,color:#880E4F
    classDef tool fill:#B2DFDB,stroke:#00796B,color:#004D40
    classDef data fill:#C5CAE9,stroke:#303F9F,color:#1A237E

    DPO["Data Protection Officer"]:::people
    STEWARD["Data Steward client"]:::people
    ENG["VMO Data Engineer"]:::people

    PUR["Microsoft Purview"]:::tool
    PBI["Power BI workspace"]:::tool
    KV["Key Vault secrets"]:::tool

  PII["PII datasets classified"]:::data
    MART["Gold marts published"]:::data

    DPO --> PUR
    STEWARD --> PUR
    ENG --> PUR
    PUR --> PII
    PUR --> MART
    ENG --> KV
```

---

## 2. GDPR data lifecycle

```mermaid
stateDiagram-v2
    [*] --> Collected: Integration ingest
    Collected --> Classified: Purview scan
    Classified --> Processed: Silver Gold transform
    Processed --> Shared: Power BI API
    Processed --> ErasureRequested: Subject request
    ErasureRequested --> Redacted: SQL + ADLS purge
    Redacted --> [*]
    Shared --> RetentionExpired: Policy 7 years
    RetentionExpired --> Archived
    Archived --> Purged
    Purged --> [*]
```

---

## 3. Controls checklist

| Control | Implementation | Evidence |
|---------|----------------|----------|
| Encryption at rest | ADLS SSE, TDE on SQL | Azure Policy |
| Encryption in transit | TLS 1.2+, APIM HTTPS | APIM diagnostics |
| Access control | Entra ID RBAC, MI | Role assignments |
| PII classification | Purview sensitivity labels | Catalog assets |
| Right to erasure | `gdpr_subject_erasure.sql` | `privacy_erasure_log` |
| Audit logging | Diagnostic settings to Log Analytics | KQL workbooks |
| Data residency | Southeast Asia region deploy | Bicep `location` param |

---

## 4. Sample erasure flow

```mermaid
sequenceDiagram
    participant User as Data subject
    participant Portal as Client privacy portal
    participant LA as Logic App workflow
    participant SQL as Metadata SQL
    participant ADLS as ADLS Gen2

    User->>Portal: Erasure request
    Portal->>LA: Webhook approved ticket
    LA->>SQL: Execute redaction SP
    LA->>ADLS: Purge paths by subject tag
    LA->>Portal: Confirm completion
```

See [`samples/governance/gdpr_subject_erasure.sql`](../samples/governance/gdpr_subject_erasure.sql).
