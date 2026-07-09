# 02 — As-is integration landscape (typical client before modernization)

> Composite view from multiple retail and logistics client assessments.

---

## 1. Fragmented point-to-point integrations

```mermaid
flowchart TB
    classDef legacy fill:#FFEBEE,stroke:#C62828,stroke-width:2px,color:#B71C1C
    classDef pain fill:#FFF9C4,stroke:#F9A825,stroke-width:2px,color:#F57F17
    classDef saas fill:#E1F5FE,stroke:#0277BD,stroke-width:2px,color:#01579B

    CRM["CRM Salesforce"]:::saas
    ERP["ERP SAP Dynamics"]:::legacy
    WMS["WMS"]:::legacy
    BI["Excel manual exports"]:::pain
    FTP["SFTP drops nightly CSV"]:::pain
    SCRIPT["Cron scripts on VM"]:::pain

    CRM -->|custom .NET| ERP
    ERP -->|email CSV| BI
    WMS --> FTP --> SCRIPT --> ERP
    CRM --> SCRIPT
```

---

## 2. As-is data flow (sequence)

```mermaid
sequenceDiagram
    autonumber
    participant P as Partner SFTP
    participant VM as On-prem VM script
    participant ERP as ERP DB
    participant U as Business user

    Note over P,U: Nightly batch — no idempotency, no DLQ

    P->>VM: Drop orders CSV
    VM->>VM: Parse fragile schema
    alt Schema OK
        VM->>ERP: INSERT duplicates possible
    else Schema fail
        VM->>VM: Log to text file
    end
    U->>ERP: Manual SQL for dashboard
```

---

## 3. Pain summary

| Symptom | Root cause | Business impact |
|---------|------------|-----------------|
| Duplicate customer records | No canonical model | Wrong revenue reporting |
| 4-8 hour order sync delay | Batch FTP only | Stock-outs |
| No audit trail | Ad-hoc scripts | Failed compliance audits |
| Secret sprawl | Config files on VMs | Security incidents |
