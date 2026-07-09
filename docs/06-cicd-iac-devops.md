# 06 — CI/CD, IaC and Azure DevOps

---

## 1. Repository layout for IaC

```mermaid
flowchart LR
    classDef code fill:#E8EAF6,stroke:#3F51B5,color:#1A237E
    classDef pipe fill:#DCEDC8,stroke:#689F38,color:#33691E

    BICEP["samples/iac/main.bicep"]:::code
    MOD["modules storage kv eventgrid logicapp"]:::code
    ADF["data-factory JSON"]:::code
    LA["logic-apps JSON"]:::code
    YML["devops/azure-pipelines.yml"]:::pipe

    BICEP --> MOD
    YML --> BICEP
    YML --> ADF
    YML --> LA
```

---

## 2. Environment promotion

```mermaid
gitGraph
    commit id: "feat: integration module"
    branch develop
    checkout develop
    commit id: "deploy dev"
    branch release/1.0
    checkout release/1.0
    commit id: "staging smoke tests"
    checkout main
    merge release/1.0 id: "prod v1.0" tag: "v1.0.0"
```

| Environment | Resource group | Approval | Automated tests |
|-------------|----------------|----------|-----------------|
| **dev** | `rg-dtx-dp-dev` | None | Bicep what-if |
| **staging** | `rg-dtx-dp-stg` | Tech lead | ADF trigger dry-run |
| **prod** | `rg-dtx-dp-prd` | Client CAB | Synthetic Logic App ping |

---

## 3. IaC tool choice

| Tool | Use in client engagements | Sample |
|------|------------------------|--------|
| **Bicep** | Default for Azure-native teams | `samples/iac/` |
| **ARM** | Legacy templates | Export from Bicep compile |
| **Terraform** | Multi-cloud or client standard | Module equivalent optional |

---

## 4. Pipeline stages

See [`samples/devops/azure-pipelines.yml`](../samples/devops/azure-pipelines.yml):

1. **Validate** — `az bicep build`, deployment what-if
2. **DeployDev** — resource group deployment with parameters
3. **DeployStg / DeployPrd** — gated environments (extend YAML)
