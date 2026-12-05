# ADR 0006: Policy design and audit-first rollout

Status: accepted

## Decision
- Use Microsoft built-in policy definitions only. No custom definitions yet.
- Assign every policy in audit mode (enforcement mode DoNotEnforce), controlled by one variable, policy_enforce. After reviewing the compliance report, a separate pull request switches it to true.
- Allowed locations sits on the root group, so the whole tree is covered. Tag, public IP and NSG policies sit on Landing Zones, where workloads live.
- Required tags are environment and owner.

## Why
A rule that blocks is risky to introduce into a running environment. Audit mode shows what would be blocked and lets us fix existing resources first. Built-in definitions are maintained by Microsoft.

## Consequences
- The deny-public-IP policy conflicts with the hub firewall, which needs public IPs. The exemption cannot be created yet because the hub resource group does not exist. It is added in Stage 4, before enforcement is switched on.
- Existing resources (for example the Terraform state resource group) lack the required tags and will show as non-compliant until they are tagged.
- Allowed locations and the student subscription's own region rule overlap. Both allow francecentral.
