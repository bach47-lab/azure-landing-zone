# Azure Landing Zone

Platform landing zone for a single Azure subscription, built with Terraform and deployed through GitHub Actions.

## Status
Stages 0 to 4 deployed: state storage, passwordless pipeline, management group tree, policies in audit mode, hub and spoke network, budget alert. Stage 5 in progress: Lakeside Mutual demo (not deployed yet).

## Workflow
Issue, branch, pull request, review, merge. Only the pipeline deploys. See docs/adr.
