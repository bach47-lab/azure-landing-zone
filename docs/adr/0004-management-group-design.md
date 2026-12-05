# ADR 0004: Management group design and subscription placement

Status: accepted

## Decision
- Use the Azure Landing Zones layout: root (mg-alz) with Platform (Identity, Management, Connectivity), Landing Zones (Corp, Online), Sandbox and Decommissioned.
- Move the single training subscription into Corp.
- Give the human administrator Reader on the root group so the tree is visible without elevated access.
- Only the pipeline changes infrastructure: pull requests run plan with a read-only identity, merges to main run apply behind a manual approval.

## Why
The layout is Microsoft's reference, so it is recognisable to any team. Corp is the place where private workloads live, and the policies we add next (no public IPs, required tags, allowed regions) belong there.

## Consequences
- Platform resources (hub network, logging) will share a subscription with the workloads. In a company they would live in their own subscriptions under Platform. Policy exemptions for the hub are therefore needed in Stage 2 and are documented there.
- Sandbox, Online, Identity and Decommissioned stay empty here. They exist to show the structure.
- The apply job re-plans before applying. The reviewer approves what they saw in the pull request plan. A stricter version would apply the exact saved plan (later improvement).
