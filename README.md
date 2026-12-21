# Azure Landing Zone

The platform foundation that exists before any application is deployed: management groups, policy guardrails, networking and cost control. Built with Terraform for a single Azure for Students subscription and deployed only through GitHub Actions with OIDC, so no cloud secrets are stored.

## Status

| Part | State |
|---|---|
| Remote state, plan and apply identities | Deployed |
| Management group tree (10 groups) | Deployed |
| Azure Policy assignments | Deployed, audit mode |
| Hub and spoke network, NSGs, peering | Deployed |
| Monthly budget with email alerts | Deployed |
| Workload demo (branch `stage-5-lakeside-demo`) | Written, not deployed |

## Management groups and policies

```mermaid
flowchart TB
    T["Tenant root"] --> ALZ["mg-alz"]
    ALZ --> PLAT["Platform"]
    ALZ --> LZ["Landing Zones"]
    ALZ --> SBX["Sandbox"]
    ALZ --> DEC["Decommissioned"]
    PLAT --> ID["Identity"]
    PLAT --> MGT["Management"]
    PLAT --> CON["Connectivity"]
    LZ --> CORP["Corp"]
    LZ --> ONL["Online"]
    CORP --> SUB["Subscription"]
    ALZ -. "allowed locations" .-> SUB
    LZ -. "required tags, deny public IP, NSG audit" .-> SUB
```

## Network

```mermaid
flowchart LR
    subgraph HUB["Hub 10.0.0.0/22"]
        HS["snet-shared + NSG"]
    end
    subgraph SPOKE["Spoke lakeside 10.1.0.0/22"]
        SA["snet-app + NSG"]
    end
    HUB <-->|peering| SPOKE
```

## Pipeline

```mermaid
flowchart LR
    PR["Pull request"] --> PLAN["plan: fmt, validate, plan (read-only identity)"]
    PR --> SCAN["scan: Checkov, Gitleaks"]
    PLAN --> MERGE["Review and merge"]
    SCAN --> MERGE
    MERGE --> APPLY["apply: manual approval"]
    APPLY --> AZ["Azure"]
```

## Design choices

- **Audit first.** Policies report before they block. `policy_enforce` switches them on.
- **Two pipeline identities.** A pull request can read and plan, but cannot change infrastructure.
- **No firewall.** It would exceed the student credit (ADR 0008). The [Bicep variant](https://github.com/bach47-lab/azure-landing-zone-mini) shows that design.

All decisions are recorded in [docs/adr](docs/adr).

## Repository layout

| Path | Content |
|---|---|
| `infra/bootstrap` | One-time script for state storage and pipeline identities |
| `infra/platform` | Management groups, policies, network, budget |
| `docs/adr` | Architecture decision records |
| `.github/workflows` | Plan, apply and security scan |

## Workflow

Issue, branch, pull request, review, merge. Only the pipeline deploys.
