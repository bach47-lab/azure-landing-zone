# Azure Landing Zone

Platform landing zone for a single Azure subscription, built with Terraform and deployed through GitHub Actions.

## Status
Stages 0 to 2 done: state storage, passwordless pipeline, management group tree, policies in audit mode. Stage 4 in progress: hub and spoke network and budget alert. No workload yet.

## Workflow
Issue, branch, pull request, review, merge. Only the pipeline deploys. See docs/adr.
