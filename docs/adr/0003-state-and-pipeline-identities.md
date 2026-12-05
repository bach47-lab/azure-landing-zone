# ADR 0003: State storage and pipeline identities

Status: accepted

## Decision
- Terraform state lives in an Azure storage account with shared keys disabled (Entra authentication only), versioning and 14-day soft delete.
- The pipeline logs in with OIDC (no stored secrets), using two identities: alz-github-plan (read-only, pull requests) and alz-github-apply (can change things, only through the protected "production" environment on main).
- The apply identity gets Owner at tenant root, because creating management groups and policies at that level requires it.

## Why
Separating plan and apply means a pull request can never change infrastructure. No secrets means nothing to leak or rotate.

## Consequences and risks
- Owner at tenant root is very powerful. Acceptable in a single-user training tenant. In a company it would be narrowed to the top management group once that group exists (follow-up issue).
- The storage account has a public endpoint protected by Entra authentication only, because GitHub-hosted runners cannot reach a private endpoint.
- The bootstrap script is the only manual step and is committed for repeatability.
