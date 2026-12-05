# Azure Landing Zone

Platform landing zone for a single Azure subscription, built with Terraform and deployed through GitHub Actions.

## Status
Stages 0 and 1 done: state storage, passwordless pipeline identities and the management group tree. Stage 2 in progress: policies in audit mode. No network yet.

## Workflow
Issue, branch, pull request, review, merge. Only the pipeline deploys. See docs/adr.
