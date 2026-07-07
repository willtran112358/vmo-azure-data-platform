# 08 — Team, org and JD role mapping

---

## 1. VMO delivery squad (typical engagement)

```mermaid
flowchart TB
    classDef lead fill:#FFF9C4,stroke:#F9A825,color:#F57F17
    classDef eng fill:#C8E6C9,stroke:#388E3C,color:#1B5E20
    classDef client fill:#BBDEFB,stroke:#1976D2,color:#0D47A1

    EM["Engagement Manager"]:::lead
    SA["Solution Architect Azure"]:::lead
    DE["Senior Data Engineer JD role"]:::eng
    IE["Integration Engineer Logic Apps"]:::eng
    QA["QA Automation"]:::eng
    DEVOPS["DevOps Engineer"]:::eng

    CIT["Client IT Lead"]:::client
    CBIZ["Client Business Analyst"]:::client

    EM --> SA
    SA --> DE
    SA --> IE
    DE --> DEVOPS
    IE --> DEVOPS
    QA --> DE
    CIT --> SA
    CBIZ --> DE
```

---

## 2. JD responsibilities to repo artifacts

| JD responsibility | Deliverable in repo |
|-------------------|---------------------|
| Design integration pipelines | `docs/03-to-be-azure-architecture.md` |
| API event scheduled workflows | `samples/logic-apps/`, `samples/data-factory/` |
| Secure scalable compliant | `docs/05-data-governance-gdpr.md`, APIM policy |
| CI/CD IaC | `samples/iac/`, `samples/devops/` |
| Technical leadership | `docs/08-team-org-roles.md`, README |
| Document workflows | All `docs/` + Mermaid diagrams |

---

## 3. Skills radar (JD vs demonstrated)

```mermaid
---
title: Skills coverage — Azure Data Integration JD
---
radar
    title VMO Azure Platform JD fit
    Logic Apps: 95
    Microsoft Fabric: 85
    Azure Data Factory: 90
    API Management: 88
    Azure DevOps: 92
    Bicep IaC: 90
    Purview: 80
    Power BI: 82
    GDPR: 85
```

---

## 4. Certifications

| Exam | Focus | Repo section |
|------|-------|--------------|
| DP-203 | Data engineering on Azure | ERD, ADF, medallion |
| DP-600 | Fabric analytics | Fabric notebook, gold |
| AZ-900 | Cloud fundamentals | Architecture overview |
| DP-900 | Data fundamentals | Domain model, lakehouse |
