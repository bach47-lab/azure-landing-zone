# ADR 0001: Terraform and pull-request workflow

Status: accepted

## Decision
Use Terraform with remote state in Azure. All changes go through pull requests. Only the pipeline deploys.

## Why
Changes are reviewed, repeatable and traceable, which is how platform teams work.

## Consequences
Slower than clicking in the portal, but every change has a history and can be reverted.
