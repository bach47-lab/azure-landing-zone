# ADR 0007: Policy exemptions and tags on bootstrap resources

Status: accepted

## Context
The first compliance report in audit mode showed three groups of findings: the Terraform state resources lacked the required tags, Network Watcher resources in several regions broke the region and tag rules, and an automatically created alert resource group broke the tag rules.

## Decision
- The state resource group and storage account get the tags environment=platform and owner=bach47-lab. They are managed by the bootstrap script, not by Terraform, so the script sets the tags.
- NetworkWatcherRG is exempt from the region and tag policies through five documented exemptions in Terraform. Azure creates and manages these resources itself.
- The automatically created alert resource group is not exempted. Its name contains a personal email address and this repository is public. The finding is accepted: it is audit-only and cannot cause harm.

## Consequences
- Exemptions are explicit, reviewed and removable, instead of weakening the policies for everyone.
- Before switching to enforcement, the compliance report must show no unexplained non-compliant resources.
