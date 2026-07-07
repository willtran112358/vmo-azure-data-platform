# 01 — Business context: VMO Azure integration and data platform

> **VMO** is a Vietnam-based IT outsourcing company delivering integration, data engineering, and cloud solutions to global enterprise clients. This document frames the **business case** for a reusable Azure data and integration platform that VMO engineers deploy across client engagements.

---

## 1. Why VMO needs a platform (not one-off scripts)

| Driver | Client expectation | Platform response |
|--------|-------------------|-------------------|
| **Faster time-to-market** | MVP integration in weeks | Standard landing zone + templates |
| **Multi-system connectivity** | CRM, ERP, SaaS, legacy DB | Logic Apps + APIM + ADF patterns |
| **Regulatory compliance** | GDPR, SOC2, audit trails | Purview, encryption, retention |
| **Operational excellence** | 99.9% SLA on data flows | Monitoring, retry, DLQ, IaC |
| **Cost predictability** | Fixed SOW, margin pressure | FinOps tags, right-sized PaaS |
| **Knowledge transfer** | Client handover after project | Docs, runbooks, CI/CD |

---

## 2. Typical client engagement model

```mermaid
flowchart LR
    classDef vmo fill:#E8F5E9,stroke:#2E7D32,stroke-width:2px,color:#1B5E20
    classDef client fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0D47A1
    classDef deliver fill:#FFF3E0,stroke:#EF6C00,stroke-width:2px,color:#E65100

    DISC["Discovery and assessment"]:::vmo
    DESIGN["Solution design ERD APIs"]:::vmo
    BUILD["Build pipelines Logic Apps ADF Fabric"]:::vmo
    GOV["Governance Purview GDPR"]:::vmo
    HAND["Handover runbooks training"]:::vmo

    CLIENT["Client stakeholders IT Business DPO"]:::client
    PROD["Production integration platform"]:::deliver

    CLIENT --> DISC --> DESIGN --> BUILD --> GOV --> HAND --> PROD
    CLIENT -.->|UAT sign-off| BUILD
    GOV -.->|compliance review| CLIENT
```

---

## 3. JD scope mapped to platform capabilities

| JD area | Platform capability | Repo reference |
|---------|---------------------|----------------|
| Logic Apps, Storage, APIM, Fabric | Integration edge + lakehouse | `docs/03-to-be-azure-architecture.md` |
| API, event-driven, scheduled flows | Pattern matrix | `samples/logic-apps/`, `samples/data-factory/` |
| GDPR compliance | Erasure workflow | `samples/governance/gdpr_subject_erasure.sql` |
| Azure DevOps, Bicep, Terraform | IaC + pipeline | `samples/iac/`, `samples/devops/` |
| Purview, Power BI | Lineage + gold marts | `samples/governance/`, `docs/04-database-design-erd.md` |

---

## 4. Certification alignment

| Certification | How this repo demonstrates it |
|---------------|------------------------------|
| **DP-203** Azure Data Engineer | Medallion lakehouse, ADF, ERD |
| **DP-600** Fabric Analytics Engineer | Fabric notebook, warehouse gold layer |
| **AZ-900 / DP-900** | Architecture diagrams, PaaS service map |
| **Integration specialist** | Logic Apps, APIM, event-driven flows |
